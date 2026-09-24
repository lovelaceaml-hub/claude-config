#!/usr/bin/env python3
"""Verify that every model named in the routing table still exists.

A routing rule pointing at a retired model fails SILENTLY: the dispatch runs
on something else, or not at all, and nothing says so. This check exists
because the steps skill named Gemini 3.6 Flash as the balanced Antigravity
tier while 3.7 Flash was the live model, and Anthony caught it by eye.

Called by audit-ai-system.sh. Emits one `LEVEL<TAB>MESSAGE` line per finding
(pass / warn / fail) for the caller to render with its own helpers.

Exit code is always 0 -- the caller counts the levels.
"""

import json
import os
import re
import sys

ROUTING = os.path.expanduser("~/.claude/skills/steps/references/routing.md")
CODEX_AGENTS = os.path.expanduser("~/.codex/agents")
CODEX_CACHE = os.path.expanduser("~/.codex/models_cache.json")
STATUS = "/Users/anthony/Projects/ai-usage-dashboard/data/status.json"

CODEX_SLUG = r"gpt-\d+(?:\.\d+)?-[a-z0-9-]+"
GEMINI_NAME = r"Gemini \d+\.\d+ (?:Pro|Flash) \(\w+\)"


def emit(level, message):
    sys.stdout.write("%s\t%s\n" % (level, message))


def main():
    table_path = sys.argv[1] if len(sys.argv) > 1 else ROUTING
    try:
        text = open(table_path, encoding="utf-8").read()
    except Exception:
        emit("fail", "Routing table unreadable at %s" % table_path)
        return

    # --- Codex slugs: must appear in the models cache or a pinned role file ---
    known = set()
    older = set()
    try:
        cache_text = open(CODEX_CACHE, encoding="utf-8").read()
        known |= set(re.findall(CODEX_SLUG, cache_text))
        # Codex labels superseded models "Older ..." in their description; the
        # 5.6 family sat in the routing table for days after GPT-6 shipped.
        for entry in json.loads(cache_text).get("models") or []:
            if str(entry.get("description") or "").startswith("Older"):
                older.add(entry.get("slug"))
    except Exception:
        emit("warn", "Codex models cache unreadable; slugs checked against role files only")
    try:
        for name in sorted(os.listdir(CODEX_AGENTS)):
            if name.endswith(".toml"):
                body = open(os.path.join(CODEX_AGENTS, name), encoding="utf-8").read()
                known |= set(re.findall(CODEX_SLUG, body))
    except Exception:
        pass

    for slug in sorted(set(re.findall(CODEX_SLUG, text))):
        if not known:
            emit("warn", "Could not verify Codex model %s (no readable source)" % slug)
        elif slug in older:
            emit("warn", "Routing table names %s, which Codex marks as an older model" % slug)
        elif slug in known:
            emit("pass", "Routing table model %s still exists" % slug)
        else:
            emit("fail", "Routing table names %s, which no longer exists" % slug)

    # --- Antigravity names: must appear in the live pool's model list ---
    wanted = sorted(set(re.findall(GEMINI_NAME, text)))
    if not wanted:
        return
    try:
        doc = json.load(open(STATUS, encoding="utf-8"))
    except Exception:
        emit("warn", "Usage status file unreadable; Antigravity model names unverified")
        return

    live = set()
    for window in (doc.get("providers", {}).get("antigravity") or {}).get("windows") or []:
        live |= set(window.get("models") or [])
    if not live:
        emit("warn", "Antigravity pool lists no models; Gemini names unverified")
        return
    for name in wanted:
        if name in live:
            emit("pass", "Routing table model %s still exists" % name)
        else:
            emit("fail", "Routing table names %s, absent from the live Antigravity pool" % name)


if __name__ == "__main__":
    try:
        main()
    except Exception as exc:  # never break the audit run
        emit("warn", "Routing model check errored: %s" % exc)
    sys.exit(0)
