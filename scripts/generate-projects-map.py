#!/usr/bin/env python3
"""Regenerate the inventory half of the anthony-projects-map skill.

The skill has two halves:

  * the **gotchas**: hand-written, the actual value (deploy warnings, shared
    backends, project IDs). Never touched by this script.
  * the **inventory**: every project with its current status, regenerated from
    the projects themselves so it cannot drift.

The inventory lives between two markers. Everything outside them is preserved
exactly, so the gotchas survive every regeneration.

    python3 generate-projects-map.py           # rewrite the inventory
    python3 generate-projects-map.py --check   # exit 1 if it is out of date
"""
from __future__ import annotations

import argparse
import json
import re
import subprocess
import sys
from datetime import datetime
from pathlib import Path


def undash(text):
    """Anthony's files never contain em or en dashes; READMEs sometimes do."""
    text = re.sub(r"(\w)\u2013(\w)", r"\1 to \2", text)
    return re.sub(r"\s*[\u2013\u2014]\s*", ", ", text)

HOME = Path.home()
PROJECTS = HOME / "Projects"
SKILL = HOME / ".claude" / "skills" / "anthony-projects-map" / "SKILL.md"
BEGIN = "<!-- BEGIN GENERATED INVENTORY -->"
END = "<!-- END GENERATED INVENTORY -->"

# Folders in ~/Projects that are not projects. "Archive" holds finished
# projects; build_inventory lists them on one line of their own.
SKIP = {"docs", "images", "deliverables", ".agents", ".claude", ".git", "Archive"}
SKIP_PREFIXES = ("the-room-teamtest",)

STATUS_RE = re.compile(r"^\s*[-*]?\s*\*\*Status:?\*\*\s*(.+?)\s*$", re.M)
WEBSITE_RE = re.compile(r"^\s*[-*]?\s*\*\*(?:Website|Live|App|Current[^:*]*)[^:*]*:?\*\*\s*(.+?)\s*$", re.M | re.I)
URL_RE = re.compile(r"https?://[^\s)>\]|*]+")


def run(cmd: list[str], cwd: Path) -> str:
    try:
        p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=15)
        return p.stdout.strip()
    except (subprocess.SubprocessError, OSError):
        return ""


def tidy(text: str) -> str:
    """One clean sentence: drop markdown links and clip to a readable length."""
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    text = text.replace("**", "").replace("`", "").strip(" .")
    if len(text) > 165:
        cut = text[:165].rsplit(" ", 1)[0]
        text = cut + "…"
    return text


def describe(project: Path) -> dict:
    readme = project / "README.md"
    text = readme.read_text(errors="replace") if readme.exists() else ""

    status = ""
    m = STATUS_RE.search(text)
    if m:
        status = tidy(m.group(1))
    else:
        # No Status line: use the first real sentence under the title.
        for line in text.splitlines():
            line = line.strip()
            if line and not line.startswith(("#", ">", "-", "*", "|", "!")):
                status = tidy(line)
                break

    url = ""
    m = WEBSITE_RE.search(text)
    if m:
        found = URL_RE.search(m.group(1))
        if found:
            url = found.group(0)
    if not url:
        # fall back to the first link in the Quick links block
        block = text.split("## ", 2)
        head = block[1] if len(block) > 1 else text[:1200]
        found = URL_RE.search(head)
        if found and "github.com" not in found.group(0):
            url = found.group(0)

    info: dict = {"name": project.name, "status": status, "url": url, "flags": []}

    if (project / ".git").is_dir():
        branch = run(["git", "rev-parse", "--abbrev-ref", "HEAD"], project)
        if branch and branch not in ("main", "HEAD"):
            ahead = run(["git", "rev-list", "--count", f"main..{branch}"], project)
            extra = f", {ahead} ahead of main" if ahead.isdigit() and int(ahead) else ""
            info["flags"].append(f"⚠️ on branch `{branch}`{extra}")
        if not run(["git", "remote"], project):
            info["flags"].append("⚠️ no GitHub backup")
        info["last"] = run(["git", "log", "-1", "--format=%cd", "--date=short"], project)
    else:
        info["flags"].append("not a git repo")
        info["last"] = ""

    return info


def build_inventory() -> str:
    projects = sorted(
        p for p in PROJECTS.iterdir()
        if p.is_dir()
        and p.name not in SKIP
        and not p.name.startswith(".")
        and not p.name.startswith(SKIP_PREFIXES)
    )

    lines = [
        BEGIN,
        "",
        f"*Generated from the projects themselves on "
        f"{datetime.now().strftime('%d %B %Y')}. Do not hand-edit this section; "
        f"it is rewritten by `~/.claude/scripts/generate-projects-map.py`. "
        f"Every folder in `~/Projects` appears here, so nothing can go missing.*",
        "",
        f"**{len(projects)} projects.** Each project's own README `## Quick links` block is the "
        "source of truth; this is a roll-up of it.",
        "",
    ]

    for info in (describe(p) for p in projects):
        parts = [f"- **{info['name']}**"]
        if info["status"]:
            parts.append(f": {undash(info['status'])}")
        if info["url"]:
            parts.append(f" · {info['url']}")
        if info["last"]:
            parts.append(f" · last changed {info['last']}")
        if info["flags"]:
            parts.append(f" · {' · '.join(info['flags'])}")
        lines.append("".join(parts))

    archive = PROJECTS / "Archive"
    if archive.is_dir():
        archived = sorted(p for p in archive.iterdir() if p.is_dir() and not p.name.startswith("."))
        if archived:
            names = []
            for p in archived:
                last = describe(p)["last"]
                names.append(f"{p.name} (last changed {last})" if last else p.name)
            lines += ["", f"**Archived** (finished, kept in `~/Projects/Archive`; GitHub copies, where one exists, are archived read-only): {' · '.join(names)}"]

    lines += ["", END]
    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true", help="exit 1 if the file is out of date")
    args = ap.parse_args()

    current = SKILL.read_text()
    inventory = build_inventory()

    if BEGIN in current and END in current:
        head, rest = current.split(BEGIN, 1)
        _, tail = rest.split(END, 1)
        updated = head + inventory + tail
    else:
        # First run: insert the inventory ahead of the hand-written gotchas.
        marker = "\n## "
        idx = current.find(marker, current.find("---", 4))
        if idx == -1:
            updated = current.rstrip() + "\n\n" + inventory + "\n"
        else:
            updated = current[:idx] + "\n" + inventory + "\n" + current[idx:]

    if args.check:
        if updated != current:
            print("projects map is OUT OF DATE: run generate-projects-map.py")
            return 1
        print("projects map is current")
        return 0

    changed = updated != current
    if changed:
        SKILL.write_text(updated)

    try:
        with open(HOME / "Automation" / "heartbeats.jsonl", "a") as fh:
            fh.write(json.dumps({
                "job": "projects-map",
                "ts": datetime.now().strftime("%Y-%m-%d %H:%M:%S"),
                "ok": True,
                "detail": "updated" if changed else "already current",
            }) + "\n")
    except OSError:
        pass

    print(f"projects map {'updated' if changed else 'already current'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
