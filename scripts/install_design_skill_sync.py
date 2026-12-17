#!/usr/bin/env python3
"""Install the per-user, file-event-driven design skills mirror on macOS."""
from pathlib import Path
import os
import plistlib
import subprocess
import sys
import tempfile

label = "com.anthony.design-skill-sync"
home = Path.home()
script = Path(__file__).resolve().with_name("design_skill_sync.py")
agents = home / "Library/LaunchAgents"
plist = agents / (label + ".plist")
domain = "gui/" + str(os.getuid())


def main():
    if sys.platform != "darwin" or os.getuid() == 0:
        raise SystemExit("Run from the signed-in Mac user's session.")
    if sys.argv[1:] not in ([], ["--remove"]):
        raise SystemExit("Usage: install_design_skill_sync.py [--remove]")
    if plist.is_symlink() or (plist.exists() and
            str(script) not in plistlib.loads(plist.read_bytes()).get("ProgramArguments", [])):
        raise SystemExit("Existing launch item belongs to another installation.")
    active = subprocess.run(["launchctl","print",domain+"/"+label],capture_output=True).returncode==0
    if sys.argv[1:]:
        if active:
            subprocess.run(["launchctl","bootout",domain+"/"+label],check=True)
        plist.unlink(missing_ok=True)
        return
    watch=[]
    for repo in [home/".claude/skills", home/"Projects/app-design-system"]:
        common=Path(subprocess.check_output(["/usr/bin/git","-C",str(repo),"rev-parse",
                                             "--path-format=absolute","--git-common-dir"],text=True).strip())
        watch.extend([str(common/"refs/remotes/origin"), str(common/"packed-refs")])
    config={"Label":label,"ProgramArguments":[sys.executable,"-IB",str(script)],
            "RunAtLoad":True,"WatchPaths":watch,"ThrottleInterval":20,"Nice":10,
            "Umask":0o077,"EnvironmentVariables":{"PATH":"/usr/bin:/bin:/usr/sbin:/sbin"}}
    # Test before activating. The watcher never contacts the provider or edits a source checkout.
    subprocess.run(config["ProgramArguments"],check=True,stdout=subprocess.DEVNULL)
    agents.mkdir(parents=True,exist_ok=True)
    if active and plist.exists() and plistlib.loads(plist.read_bytes())==config:
        print(label,"already loaded")
        return
    previous=plist.read_bytes() if plist.exists() else None
    with tempfile.NamedTemporaryFile(dir=agents,delete=False) as fp:
        plistlib.dump(config,fp)
        source=Path(fp.name)
    try:
        subprocess.run(["plutil","-lint",str(source)],check=True,stdout=subprocess.DEVNULL)
        if active:
            subprocess.run(["launchctl","bootout",domain+"/"+label],check=True)
        os.replace(source,plist)
        try:
            subprocess.run(["launchctl","bootstrap",domain,str(plist)],check=True)
        except Exception:
            if previous:
                plist.write_bytes(previous)
                if active:
                    subprocess.run(["launchctl","bootstrap",domain,str(plist)],check=True)
            else:
                plist.unlink()
            raise
    finally:
        source.unlink(missing_ok=True)
    print(label,"installed")


if __name__=="__main__":
    main()
