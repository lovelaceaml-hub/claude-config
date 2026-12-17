#!/usr/bin/env python3
"""Distribute the two published design skills. No access tokens or browser state writes."""
import argparse
import datetime
import fcntl
import hashlib
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

import yaml

Path = pathlib.Path
SOURCES = {
    "design-pass": (".claude/skills", "claude-skills", "design-pass"),
    "build-polished-apps": ("Projects/app-design-system", "app-design-system", "skill/build-polished-apps"),
}
# Only these two exact package trees were already distributed before the watcher.
SEED = {
    "design-pass": "7986163f3472da4448189872ab69a9bc4bbe32fe",
    "build-polished-apps": "4fd1fcb1309cc4a83b5fdb44ecd252098f5171cc",
}
EXTENSIONS = {".md", ".yaml", ".yml", ".html", ".json", ".js", ".mjs", ".css", ".txt", ".svg"}
PRIVATE = re.compile(rb"(?i)-----BEGIN [A-Z ]*PRIVATE KEY-----|AIza[\w-]{33,}|gh[pousr]_[\w]{32,}|github_pat_[\w]{25,}|sk-(?:proj-|ant-)?[A-Za-z0-9_-]{36,}|/Users/[^/]+/|[\w.+-]+@(?:gmail|icloud)\.com\b")


class Hold(Exception):
    """A non-destructive stop for one package."""


def git(repo, *args, stdin=None):
    run = subprocess.run(["/usr/bin/git", "-C", str(repo), *args], input=stdin, stdout=subprocess.PIPE,
                         stderr=subprocess.DEVNULL, timeout=45, env=dict(os.environ, GIT_TERMINAL_PROMPT="0"))
    if run.returncode:
        raise Hold("Git operation failed: "+args[0])
    return run.stdout


def rev(repo, ref):
    return git(repo, "rev-parse", "--verify", ref).decode().strip()


def raw_hash(files):
    digest = hashlib.sha256()
    for path, value in sorted(files.items()):
        digest.update(path.encode()+b"\0"+hashlib.sha256(value).digest())
    return digest.hexdigest()


def frontmatter(content):
    lines = content.decode().splitlines(keepends=True)
    if not lines or lines[0].strip() != "---":
        raise Hold("Missing skill metadata")
    end = next((i for i,v in enumerate(lines[1:],1) if v.strip()=="---"),None)
    if end is None:
        raise Hold("Unclosed skill metadata")
    data = yaml.safe_load("".join(lines[1:end]))
    if not isinstance(data, dict):
        raise Hold("Malformed skill metadata")
    return data, "".join(lines[end+1:])


def validate(name, files):
    if not files or len(files)>250 or sum(map(len,files.values()))>5_000_000:
        raise Hold("Check package size")
    for rel, content in files.items():
        p = Path(rel)
        if (p.is_absolute() or any(c.startswith(".") for c in p.parts) or "\\" in rel
                or p.suffix.lower() not in EXTENSIONS or re.search(r"[\x00-\x1f]",rel)
                or re.search(r"(?i)(?:^|/)(?:secrets?|credentials?|auth-tokens?|service[-_]account)(?:[./_-]|$)",rel)):
            raise Hold("Unexpected file in published skill")
        if b"\0" in content or PRIVATE.search(content):
            raise Hold("Private or binary content requires review")
        content.decode()
    meta,body=frontmatter(files.get("SKILL.md",b""))
    if meta.get("name")!=name or not body.strip() or not meta.get("description"):
        raise Hold("Skill identity or content incomplete")
    if set(meta)-{"name","description","metadata","compatibility","license","allowed-tools"}:
        raise Hold("Unsupported skill metadata")
    if name=="build-polished-apps" and "assets/first-draft/FIRST-DRAFT.md" not in files:
        raise Hold("Missing first draft profile")
    if name=="design-pass" and not {"references/app-review.md","references/review-record.md"}<=files.keys():
        raise Hold("Missing review guides")


def snapshot(repo, tree, name):
    entries=[]
    for entry in git(repo,"ls-tree","-r","-z","-l",tree).split(b"\0"):
        if not entry:
            continue
        head,rel=entry.split(b"\t",1)
        mode,typ,oid,size=head.split()
        if mode not in (b"100644",b"100755") or typ!=b"blob":
            raise Hold("Refusing linked or nested source")
        entries.append((rel.decode(),oid,int(size)))
    if len(entries)>250 or sum(size for _,_,size in entries)>5_000_000:
        raise Hold("Check package size")
    batch=git(repo,"cat-file","--batch",stdin=b"".join(oid+b"\n" for _,oid,_ in entries))
    offset=0
    files={}
    for rel,oid,size in entries:
        header=oid+b" blob "+str(size).encode()+b"\n"
        if not batch.startswith(header,offset):
            raise Hold("Could not verify Git blob")
        offset+=len(header)
        files[rel]=batch[offset:offset+size]
        offset+=size+1
    validate(name,files)
    return files


def refresh_account(home):
    # This local, built-in context report starts sync without a model prompt.
    env={k:v for k,v in os.environ.items() if k not in ("ANTHROPIC_API_KEY","ANTHROPIC_AUTH_TOKEN")}
    env["CLAUDE_CODE_SYNC_SKILLS"]="1"
    with tempfile.TemporaryDirectory() as empty:
        proc=subprocess.run([str(home/".local/bin/claude"),"--print","--no-session-persistence",
            "--strict-mcp-config","--mcp-config",'{"mcpServers":{}}',"--tools","Skill,Read",
            "--permission-mode","dontAsk","--verbose","--output-format","stream-json","/context"],
            cwd=empty,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,timeout=90,env=env)
    if proc.returncode:
        raise Hold("Claude account refresh unavailable")
    events=[json.loads(line) for line in proc.stdout.splitlines() if line]
    names={n for event in events if event.get("subtype")=="init" for n in event.get("skills",[])}
    if not all(n+":"+n in names for n in SOURCES):
        raise Hold("Expected account plugins missing. Confirm the account before uploading.")


def installed(folder):
    if folder.is_symlink() or not folder.is_dir():
        raise Hold("Unexpected installation path")
    files={}
    for p in folder.rglob("*"):
        if p.is_symlink():
            raise Hold("Unexpected link in installed package")
        if p.is_file() and p.name!=".DS_Store":
            files[p.relative_to(folder).as_posix()]=p.read_bytes()
    return files


def equivalent(left,right):
    # The account uploader serializes inline YAML metadata as an expanded map.
    if left.keys()!=right.keys():
        return False
    return all(a==right[p] or (p=="SKILL.md" and frontmatter(a)==frontmatter(right[p])) for p,a in left.items())


def account(home,name):
    root=home/".claude/plugins/synced"
    package_dir = re.compile(rf"{re.escape(name)}(?:~g[1-9][0-9]*)?")
    folders = [
        folder for folder in root.glob(f"*/{name}*/skills/{name}")
        if package_dir.fullmatch(folder.parents[1].name)
    ]
    if len(folders)!=1:
        raise Hold("Confirm the signed-in Claude account and refresh its plugin cache")
    return installed(folders[0])


def write_state(path,data):
    tmp=path.with_suffix(".new")
    tmp.write_text(json.dumps(data,indent=2,sort_keys=True)+"\n")
    os.replace(tmp,path)


def deploy_native(folder,files,known):
    if folder.is_symlink():
        raise Hold("Antigravity path is a link")
    if folder.exists():
        current=raw_hash(installed(folder))
        if current==raw_hash(files):
            return "current"
        if current!=known:
            raise Hold("Antigravity has independent edits")
    folder.parent.mkdir(parents=True,exist_ok=True)
    stage=Path(tempfile.mkdtemp(prefix=".design-stage-",dir=folder.parent))
    previous=stage.parent/(stage.name+"-previous")
    try:
        for rel,content in files.items():
            p=stage/rel
            p.parent.mkdir(parents=True,exist_ok=True)
            p.write_bytes(content)
        if installed(stage)!=files:
            raise Hold("Staging mismatch")
        if folder.exists():
            if raw_hash(installed(folder))!=known:
                raise Hold("Antigravity changed during sync")
            os.rename(folder,previous)
        try:
            os.rename(stage,folder)
            if installed(folder)!=files:
                raise Hold("Installation mismatch")
        except BaseException:
            if folder.exists() and not stage.exists():
                os.rename(folder,stage)
            if previous.exists() and not folder.exists():
                os.rename(previous,folder)
            raise
        if previous.exists():
            shutil.rmtree(previous)
        return "updated"
    finally:
        if stage.exists():
            shutil.rmtree(stage)


def archive(folder,name,files):
    folder.mkdir(mode=0o700,parents=True,exist_ok=True)
    path=folder/(name+".zip")
    tmp=folder/(name+".pending")
    with zipfile.ZipFile(tmp,"w") as z:
        for rel,content in sorted(files.items()):
            item=zipfile.ZipInfo(name+"/"+rel)
            item.external_attr=0o100644<<16
            z.writestr(item,content,compress_type=zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(tmp) as z:
        if z.testzip() or {p[len(name)+1:]:z.read(p) for p in z.namelist()}!=files:
            raise Hold("Archive validation failed")
    os.replace(tmp,path)
    return str(path)


def run_one(home,base,name,refresh=False,stage=False,ack=None):
    directory,repository,sub=SOURCES[name]
    repo=home/directory
    origin=git(repo,"remote","get-url","origin").decode().strip().removesuffix(".git")
    if origin!="https://github.com/lovelaceaml-hub/"+repository:
        raise Hold("Unexpected repository owner or source")
    ref="refs/remotes/origin/main"
    if refresh:
        git(repo,"fetch","--no-tags","--no-recurse-submodules","--no-write-fetch-head","origin","refs/heads/main:"+ref)
    commit=rev(repo,ref+"^{commit}")
    tree=rev(repo,commit+":"+sub)
    file=base/(name+".json")
    state=json.loads(file.read_text()) if file.exists() else {}
    old_tree=state.get("tree",SEED[name])
    old_files=snapshot(repo,old_tree,name)
    files=old_files if old_tree==tree else snapshot(repo,tree,name)
    digest=raw_hash(files)
    if state.get("commit") and state["commit"]!=commit:
        git(repo,"merge-base","--is-ancestor",state["commit"],commit)
    if git(repo,"branch","--show-current").strip()!=b"main":
        raise Hold("Preserved a non-main checkout")
    head=rev(repo,"HEAD")
    dirty=bool(git(repo,"status","--porcelain","--untracked-files=all","--",sub))
    if head!=commit and rev(repo,"HEAD:"+sub)!=tree:
        if dirty or git(repo,"status","--porcelain"):
            raise Hold("Preserved local work while main changed")
        git(repo,"merge-base","--is-ancestor",head,commit)
        if not refresh:
            raise Hold("Waiting for the online fast-forward check")
        git(repo,"merge","--ff-only","--no-edit",commit)
    for entry in (home/".claude/skills"/name,home/".agents/skills"/name):
        if entry.resolve()!=(repo/sub).resolve():
            raise Hold("Shared client link missing or redirected")
        if not dirty and not equivalent(files,installed(repo/sub)):
            raise Hold("Working copy mismatch")
    native=home/".gemini/config/skills"/name
    agy=deploy_native(native,files,raw_hash(old_files))
    # Installer changes are acknowledged independently from the hosted step.
    state.update(tree=tree,commit=commit,digest=digest)
    write_state(file,state)
    result={"name":name,"commit":commit[:12],"digest":digest,"native":agy,"localDraft":dirty}
    try:
        cloud=account(home,name)
        if equivalent(files,cloud):
            result["claude"]="matches"
        elif state.get("hosted") and equivalent(snapshot(repo,state["hosted"],name),cloud):
            result["claude"]="upload"
        else:
            result["claude"]="inspect"
    except Hold:
        result["claude"]="inspect"
    if ack is not None:
        if ack!=digest or result["claude"]!="matches" or rev(repo,ref)!=commit:
            raise Hold("Receipt refused: refresh and check installed version")
        state.update(hosted=tree,drive=digest)
        write_state(file,state)
    result["backup"]="matches" if state.get("drive")==digest else "verify"
    result["pending"]=result["claude"]!="matches" or result["backup"]!="matches" or state.get("hosted")!=tree
    if result["pending"] and stage:
        result["zip"]=archive(base/"outbox"/digest,name,files)
    if not result["pending"]:
        for path in (base/"outbox").glob("*/"+name+".zip"):
            path.unlink()
            if not any(path.parent.iterdir()):
                path.parent.rmdir()
    return result


def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--refresh",action="store_true",help="fetch published main and fast-forward a clean checkout if needed")
    parser.add_argument("--verify-account",action="store_true",help="refresh Claude's own read-only cache via /context")
    parser.add_argument("--stage",action="store_true",help="prepare verified archives for pending account updates")
    parser.add_argument("--ack",nargs=2,metavar=("SKILL","DIGEST"),help="record after account and private Drive verification")
    args=parser.parse_args()
    if args.ack and args.ack[0] not in SOURCES:
        parser.error("Unknown skill")
    os.umask(0o077)
    home=Path.home()
    base=home/"Library/Application Support/DesignSkillSync"
    base.mkdir(parents=True,exist_ok=True)
    with (base/"sync.lock").open("a") as lock:
        fcntl.flock(lock,fcntl.LOCK_EX)
        if args.verify_account or args.ack:
            try:
                refresh_account(home)
            except (OSError,ValueError,Hold,subprocess.TimeoutExpired):
                print("Claude account verification failed. No receipt recorded.",file=sys.stderr)
                return 1
        result=[]
        for name in SOURCES:
            try:
                result.append(run_one(home,base,name,args.refresh,args.stage,
                                      args.ack[1] if args.ack and name==args.ack[0] else None))
            except (OSError,ValueError,Hold,yaml.YAMLError,subprocess.TimeoutExpired) as exc:
                reason=str(exc) if isinstance(exc,Hold) else type(exc).__name__
                result.append({"name":name,"hold":reason})
        write_state(base/"status.json",{"checked":datetime.datetime.now(datetime.timezone.utc).isoformat(),"skills":result})
        print(json.dumps(result))
        return int(any("hold" in row for row in result))


if __name__=="__main__":
    sys.exit(main())
