#!/usr/bin/env python3
"""Render the compact, path-free cloud copy of Anthony's policy.

Source: INSTRUCTIONS.md (the shared instructions every agent on the Mac reads;
CLAUDE.md is the same text). Output: cloud/cloud-policy.md, which is committed
into other repositories as .claude/rules/anthony-policy.md (and loaded by cloud
sessions and routines, which never see ~/.claude).

The renderer keeps the policy sections, rewrites the few Mac-only lines with a
fixed rule table, appends a short "Cloud sessions" section and stamps a version
(a hash of the source text). It refuses to render when the source contains a
Mac-only line that no rule covers, so a new Mac path in the policy cannot leak
into the cloud copy silently.

Usage:
  render-cloud-policy.py                 write cloud/cloud-policy.md
  render-cloud-policy.py --stdout        print the rendered text
  render-cloud-policy.py --check         exit 1 if the committed file is stale or fails lint
  render-cloud-policy.py --lint FILE...  lint any files (no Mac paths, no em or en dash)

Standard library only. This file never contains a literal em or en dash; both
are built from code points below.
"""
from __future__ import annotations

import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "INSTRUCTIONS.md"
OUTPUT = ROOT / "cloud" / "cloud-policy.md"

EM_DASH = chr(0x2014)
EN_DASH = chr(0x2013)

# Sections copied from the source, in this order. Anything else is dropped.
KEEP_SECTIONS = [
    "Who you're working with",
    "How to reply",
    "How much to do on your own",
    "Data and secrets",
    "Projects",
    "Finishing",
]

# (pattern, replacement). A replacement of None drops the whole line.
# Patterns are matched against single lines with re.search; replacement uses re.sub.
LINE_RULES: list[tuple[str, str | None]] = [
    (
        r" Mac-specific facts \(tool paths, quirks, live background jobs\) are in the "
        r"`anthony-mac-environment` skill\.",
        "",
    ),
    (
        r"Use the macOS Keychain or the provider's secret store\.",
        "Use the provider's secret store (GitHub Actions secrets, the routine environment, "
        "Supabase secrets).",
    ),
    (
        r"^- PHI and other regulated personal data \(OptimuMedicine work\).*$",
        "- PHI and other regulated personal data (OptimuMedicine work) never go into a cloud "
        "session, a GitHub repo or any other service. OptimuMedicine repos hold code and docs "
        "only. Report OptimuMedicine folders as a count, never by name or content.",
    ),
    (
        r"^- Projects live in `/Users/anthony/Projects`\. When creating or editing project "
        r"files, follow the `project-lifecycle` skill\.$",
        "- Work only inside the repositories cloned into this session, and follow each "
        "repository's own CLAUDE.md or AGENTS.md.",
    ),
    (
        r"one line in `/Users/anthony/Projects/README\.md`",
        "one line in the projects-index README",
    ),
    (
        r"^- Finished files belong in Git or Google Drive, not left sitting on the Mac\.$",
        "- Finished files belong in Git or Google Drive, never left only inside a cloud session.",
    ),
    (
        r"use the `steps` skill; it holds",
        "use the `steps` skill when it is available; it holds",
    ),
]

# A rendered line may not contain any of these (checked before and after rules).
MAC_ONLY = [
    re.compile(r"/Users/"),
    re.compile(r"~/"),
    re.compile(r"\$HOME/\.claude"),
    re.compile(r"\.claude/(?!rules/)"),
    re.compile(r"Keychain"),
    re.compile(r"launchctl|LaunchAgent"),
]

CLOUD_SECTION = """## Cloud sessions

- You may be running in a cloud session or a Claude routine with no Mac. The Mac's home folder, its
  Claude settings folder, the Keychain, launchd jobs and local MCP servers are not available. If
  `$HOME/Projects` does not exist, you are in the cloud: use repository-relative paths, skip steps
  marked Mac only, and say what you skipped.
- Never write a Mac home path into a file, commit message or pull request.
- Push your branch and open a pull request. Merging, deploying, changing secrets or console
  settings, and deleting anything still need Anthony's approval for that exact action.
- Anything only Anthony can do (console clicks, secrets, sign-ins, approvals on his phone) goes in
  the "What you need to do" list as numbered, copy-paste steps.
"""


class RenderError(Exception):
    pass


def split_sections(text: str) -> tuple[str, dict[str, list[str]]]:
    title = ""
    sections: dict[str, list[str]] = {}
    current: str | None = None
    for line in text.splitlines():
        if line.startswith("# ") and not title:
            title = line[2:].strip()
            continue
        if line.startswith("## "):
            current = line[3:].strip()
            sections[current] = []
            continue
        if current is not None:
            sections[current].append(line)
    return title, sections


def apply_rules(line: str) -> str | None:
    for pattern, replacement in LINE_RULES:
        if re.search(pattern, line):
            if replacement is None:
                return None
            line = re.sub(pattern, lambda _m: replacement, line)
    return line


def mac_only_hits(line: str) -> list[str]:
    return [p.pattern for p in MAC_ONLY if p.search(line)]


def source_version(text: str) -> str:
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:12]


def render(source_text: str) -> str:
    title, sections = split_sections(source_text)
    missing = [name for name in KEEP_SECTIONS if name not in sections]
    if missing:
        raise RenderError("source is missing sections: " + ", ".join(missing))

    out: list[str] = [
        "# " + (title or "Working with Anthony") + " (cloud copy)",
        "",
        "Same as Anthony's global policy on his Mac, version " + source_version(source_text)
        + ", with Mac-only details removed. Rendered from claude-config `INSTRUCTIONS.md` by "
        "`scripts/render-cloud-policy.py`. Do not edit this file in a project repository; "
        "change claude-config and re-render.",
    ]
    for name in KEEP_SECTIONS:
        body: list[str] = []
        for raw in sections[name]:
            line = apply_rules(raw)
            if line is None:
                continue
            hits = mac_only_hits(line)
            if hits:
                raise RenderError(
                    "unhandled Mac-only text in section '{}': {!r} (add a rule to LINE_RULES)".format(
                        name, raw.strip()[:120]
                    )
                )
            body.append(line.rstrip())
        while body and not body[0]:
            body.pop(0)
        while body and not body[-1]:
            body.pop()
        out += ["", "## " + name, ""] + body
    out += ["", CLOUD_SECTION.rstrip()]
    text = "\n".join(out) + "\n"
    problems = lint_text(text)
    if problems:
        raise RenderError("rendered text fails lint: " + "; ".join(problems))
    return text


def lint_text(text: str, label: str = "rendered") -> list[str]:
    problems = []
    for number, line in enumerate(text.splitlines(), 1):
        if EM_DASH in line or EN_DASH in line:
            problems.append("{}:{}: em or en dash".format(label, number))
        if "/Users/anthony" in line:
            problems.append("{}:{}: /Users/anthony path".format(label, number))
        if "~/.claude" in line:
            problems.append("{}:{}: ~/.claude path".format(label, number))
    return problems


def main(argv: list[str]) -> int:
    if argv and argv[0] == "--lint":
        problems: list[str] = []
        for name in argv[1:]:
            problems += lint_text(Path(name).read_text(encoding="utf-8"), name)
        for problem in problems:
            print("FAIL " + problem)
        print("lint: {} file(s), {} problem(s)".format(len(argv) - 1, len(problems)))
        return 1 if problems else 0

    try:
        text = render(SOURCE.read_text(encoding="utf-8"))
    except RenderError as exc:
        print("render-cloud-policy: " + str(exc), file=sys.stderr)
        return 2

    if argv and argv[0] == "--stdout":
        sys.stdout.write(text)
        return 0
    if argv and argv[0] == "--check":
        current = OUTPUT.read_text(encoding="utf-8") if OUTPUT.exists() else ""
        if current != text:
            print("FAIL cloud/cloud-policy.md is stale: run scripts/render-cloud-policy.py")
            return 1
        print("PASS cloud/cloud-policy.md is current and passes lint")
        return 0
    if argv:
        print(__doc__)
        return 64
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(text, encoding="utf-8")
    print("wrote cloud/cloud-policy.md (version {})".format(source_version(SOURCE.read_text(encoding="utf-8"))))
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
