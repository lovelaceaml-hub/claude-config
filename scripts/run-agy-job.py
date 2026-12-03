#!/usr/bin/env python3
"""Hand Antigravity (agy) one job: the one command Claude and Codex both use (Phase 3, 2026-12-01).

    run-agy-job.py --project DIR --title "Two stale VetRide tests" --brief-file brief.txt --by claude
    run-agy-job.py --project DIR --task A-20261201-two-stale-vetride-tests --by codex     (a task already on the board)
    run-agy-job.py ... --harder                 Carbon medium instead of Neon medium
    run-agy-job.py ... --mode accept-edits      agy may edit, in its own worktree and branch only
    run-agy-job.py ... --kind operational --approval '"<Anthony's words>" (Anthony, <date>, <where>)'

What it does, in order:
1. Board: when the project has `team/agent_tasks.py`, posts the job as a task owned by agy (or claims the `--task`
   given) with its kind and approval. `--no-board` skips this.
2. Worktree: a fresh one at `<project>/.claude/worktrees/agy-<id>` on branch `agy/<id>` from `origin/main`.
3. Brief: the standing rules below, then the task brief, then what the answer must hold.
4. Runs `run-agy-agent.sh` in that worktree with the pinned model (`gemini-4-neon-medium`, or Carbon with --harder; was
   `gemini-4-neon-medium` with `--harder`), the mode and a time limit (`--timeout`, default 10m, and a hard stop
   two minutes after it).
5. Result folder `~/Library/Application Support/Anthony/agy-jobs/<id>/` (outside Git): brief.txt, result.json
   (agy's full JSON), response.md, denied.json, changes.txt, diff.patch, summary.json. agy runs with the project's
   `.venv/bin` first on its PATH, so the `python3` its allow list permits is the project's own Python. An edit job's changes are committed on its local branch
   `agy/<id>` (never pushed); a read-only job that changed a file is flagged.
6. Board: the task goes to `needs-check` with a one-line result and the result folder's path.

The lead (Claude or Codex) then reads response.md and the diff, checks the claims in it, and closes the task with
`python3 team/agent_tasks.py update <id> --by <lead> --status done --result "..."` (or `refused`). Nothing agy wrote is
merged until the lead has checked it. The read-only worktree is removed after the run when it is still clean;
`--keep-worktree` keeps it. Prints one JSON summary on stdout. Exit 0 when agy finished cleanly.
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import os
import re
import subprocess
import sys
from pathlib import Path

WRAPPER = Path.home() / ".claude/scripts/run-agy-agent.sh"
RESULTS = Path.home() / "Library/Application Support/Anthony/agy-jobs"
MODELS = {"routine": "gemini-4-neon-medium", "harder": "gemini-4-carbon-medium"}  # Anthony, 2026-12-03: "you need to use carbon and neon"

STANDING_RULES = """Standing rules for this job (Anthony's defaults; only his own quoted words in the brief change one):
- You are working in your own git worktree: {worktree} (branch {branch}). Stay in it. Do not push, merge, rebase,
  switch branches, delete branches or run git stash; the lead does all of that after checking your work.
- Read GEMINI.md first if it is in this folder; it lists the project's rules, handoff, backlog and shared knowledge.
- Do not send email or any message, do not sign in anywhere, and do not change anything in AdvanceClaim, a payer
  portal, eFax, SharePoint, the bank or any website. If the job needs one of those, stop and say which step and why.
- Keep patient names, dates of birth, member IDs and contact details out of every file, commit and your answer.
  Claim numbers, payer names, check numbers and dollar amounts are fine.
- Tests: run only named test files tied to this job (at most 10), never the whole suite, as
  `python3 -m pytest -q tests/<file>.py` (python3 here is the project's own Python). Run one command per call,
  with no chaining (&&, |, ;), since chained commands are denied when no one can approve them.
- {commands}
- A denied command ends your run with no answer, so use only the commands named here.
- AdvanceClaim payers keep Box 9a and 9b off; a claim gets at most one note per day and only Anthony's approved text
  (these matter only if your brief is about a claim).
"""

ANSWER_SHAPE = """Your answer (plain language, no long dashes) has these parts:
RESULT: one or two sentences with the conclusion.
EVIDENCE: what you read or ran, with file paths and line numbers, and the output that shows it.
CHANGES: every file you changed, or "none".
UNVERIFIED: what you could not check, or "nothing".
"""


def run(cmd: list[str], cwd: Path | None = None, check: bool = True, timeout: int = 180) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, check=check, timeout=timeout,
                          env={**os.environ, "GIT_TERMINAL_PROMPT": "0"})


def git(repo: Path, *args: str, check: bool = True) -> subprocess.CompletedProcess:
    return run(["git", "-C", str(repo), *args], check=check)


def seconds(limit: str) -> int:
    found = re.fullmatch(r"(\d+)([sm])", limit)
    if not found or int(found.group(1)) == 0:
        raise SystemExit("--timeout looks like 300s or 10m (never 0).")
    return int(found.group(1)) * (60 if found.group(2) == "m" else 1)


def board_cmd(root: Path, *args: str) -> str:
    out = run([sys.executable, "-I", str(root / "team/agent_tasks.py"), "--repo", str(root), *args], check=False,
              timeout=400)
    if out.returncode != 0:
        raise SystemExit(f"board step failed: {(out.stderr or out.stdout).strip()}")
    return out.stdout.strip()


def board_brief(root: Path, task_id: str) -> str:
    shown = board_cmd(root, "show", task_id)
    found = re.search(r"^## Brief\n(.*?)(?=^## History|\Z)", shown, re.M | re.S)
    return found.group(1).strip() if found else ""


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    p.add_argument("--project", required=True)
    p.add_argument("--title")
    p.add_argument("--brief", default="")
    p.add_argument("--brief-file")
    p.add_argument("--task", help="a task already on the board (its brief is used when none is given)")
    p.add_argument("--by", required=True, help="the lead handing the job over: claude or codex")
    p.add_argument("--kind", choices=("read-only", "edit", "operational"))
    p.add_argument("--approval", default="")
    p.add_argument("--harder", action="store_true")
    p.add_argument("--model", help="an exact model Anthony chose (overrides --harder)")
    p.add_argument("--mode", choices=("plan", "accept-edits"), default="plan")
    p.add_argument("--timeout", default="10m")
    p.add_argument("--no-board", action="store_true")
    p.add_argument("--keep-worktree", action="store_true")
    a = p.parse_args(argv)

    limit = seconds(a.timeout)
    root = Path(git(Path(a.project), "rev-parse", "--show-toplevel").stdout.strip())
    common = Path(git(root, "rev-parse", "--path-format=absolute", "--git-common-dir").stdout.strip())
    main_root = common.parent if common.name == ".git" else root
    kind = a.kind or ("read-only" if a.mode == "plan" else "edit")
    brief = Path(a.brief_file).read_text(encoding="utf-8") if a.brief_file and a.brief_file != "-" else (
        sys.stdin.read() if a.brief_file == "-" else a.brief)
    use_board = not a.no_board and (root / "team/agent_tasks.py").exists()

    if use_board:
        if a.task:
            task_id = a.task
            if brief.strip():  # a corrected brief for a rerun replaces the one on the board
                board_cmd(root, "update", task_id, "--by", a.by, "--brief", brief)
            brief = brief or board_brief(root, task_id)
            board_cmd(root, "claim", task_id, "--by", "agy")
        else:
            if not a.title:
                raise SystemExit("--title is needed for a new task.")
            posted = [ "post", "--title", a.title, "--owner", "agy", "--by", a.by, "--kind", kind,
                       "--approval", a.approval, "--brief", brief, "--claim"]
            task_id = board_cmd(root, *posted).splitlines()[-1]
    else:
        stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
        task_id = a.task or f"J-{stamp}-" + re.sub(r"[^a-z0-9]+", "-", (a.title or "job").lower()).strip("-")[:40]
    if not brief.strip():
        raise SystemExit("The job has no brief.")

    model = a.model or MODELS["harder" if a.harder else "routine"]
    branch = f"agy/{task_id}"
    worktree = main_root / ".claude/worktrees" / f"agy-{task_id}"
    git(main_root, "fetch", "-q", "origin", "main", check=False)
    base = "origin/main" if git(main_root, "rev-parse", "-q", "--verify", "origin/main", check=False).returncode == 0 \
        else "HEAD"
    git(main_root, "worktree", "add", "-q", "-b", branch, str(worktree), base)
    start = git(worktree, "rev-parse", "HEAD").stdout.strip()

    out_dir = RESULTS / task_id
    out_dir.mkdir(parents=True, exist_ok=True)
    os.chmod(out_dir, 0o700)
    commands = ("This is a read-only job: use your file tools (read, search, list) and only these commands: "
                "ls, cat, grep, find, git status, git diff, git log, git show, git branch, git ls-tree. Do not run "
                "tests or python; the lead runs them. If a test result is needed, say which test to run."
                if a.mode == "plan" else
                "Use your file tools and simple commands one at a time; tests as `python3 -m pytest -q tests/<file>.py`.")
    prompt = (STANDING_RULES.format(worktree=worktree, branch=branch, commands=commands) +
              (f"\nKind: {kind}. Approval: {a.approval}\n" if a.approval else f"\nKind: {kind}.\n") +
              f"\nTask {task_id}:\n{brief.strip()}\n\n{ANSWER_SHAPE}")
    (out_dir / "brief.txt").write_text(prompt, encoding="utf-8")

    began = dt.datetime.now()
    try:
        env = dict(os.environ)
        venv = main_root / ".venv/bin"
        if venv.is_dir():  # agy may run "python3" (its allow list); this makes that the project's own Python
            env["PATH"] = f"{venv}:{env.get('PATH', '')}"
            env.pop("PYTHONHOME", None)
        done = subprocess.run([str(WRAPPER), "--raw", "--model", model, "--mode", a.mode, "--timeout", a.timeout,
                               str(worktree), "-"], input=prompt, capture_output=True, text=True,
                              timeout=limit + 120, env=env)
        code, stdout, stderr = done.returncode, done.stdout, done.stderr
    except subprocess.TimeoutExpired:
        code, stdout, stderr = 124, "", f"stopped at the hard limit of {limit + 120} seconds"
    took = round((dt.datetime.now() - began).total_seconds())
    (out_dir / "result.json").write_text(stdout or "{}", encoding="utf-8")
    (out_dir / "stderr.txt").write_text(stderr, encoding="utf-8")
    try:
        result = json.loads(stdout) if stdout.strip() else {}
    except json.JSONDecodeError:
        result = {}
    (out_dir / "response.md").write_text(result.get("response", ""), encoding="utf-8")

    changes = git(worktree, "status", "--porcelain").stdout
    (out_dir / "changes.txt").write_text(changes or "none\n", encoding="utf-8")
    flag = ""
    if changes.strip():
        git(worktree, "add", "-A")
        (out_dir / "diff.patch").write_text(git(worktree, "diff", "--cached", start).stdout, encoding="utf-8")
        if a.mode == "accept-edits":
            git(worktree, "-c", "user.name=Antigravity (agy)", "-c", "user.email=agy@localhost", "commit", "-qm",
                f"agy: {task_id}\n\nModel {model}. Checked by the lead before any merge.")
        else:
            flag = "; WARNING: a read-only job changed files"
    files = len([line for line in changes.splitlines() if line.strip()])
    ok = code == 0 and result.get("status") == "SUCCESS"
    denied = result.get("denied_actions") or []
    (out_dir / "denied.json").write_text(json.dumps(denied, indent=2), encoding="utf-8")
    said = result.get("status", "none") if (result.get("response") or "").strip() else "empty answer"

    summary = {"task": task_id, "ok": ok, "agy_status": said, "denied_actions": len(denied), "exit": code,
               "model": model,
               "mode": a.mode, "seconds": took, "files_changed": files, "branch": branch,
               "worktree": str(worktree), "result_dir": str(out_dir),
               "conversation_id": result.get("conversation_id", "")}
    (out_dir / "summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")

    if a.mode == "plan" and not changes.strip() and not a.keep_worktree:
        git(main_root, "worktree", "remove", "--force", str(worktree), check=False)
        git(main_root, "branch", "-D", branch, check=False)
        summary["worktree"] = summary["branch"] = ""
    if use_board:
        line = (f"agy {summary['agy_status']} in {took} s ({model}, {a.mode}), {files} file(s) changed{flag}; "
                f"{len(denied)} command(s) denied; waits for the lead's check")
        board_cmd(root, "update", task_id, "--by", "agy", "--status", "needs-check", "--result", line,
                  "--result-file", str(out_dir / "response.md"), "--branch", summary["branch"])
    print(json.dumps(summary, indent=2))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
