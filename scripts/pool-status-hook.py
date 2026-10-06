#!/usr/bin/env python3
"""SessionStart hook - inject live provider pool state into a fresh chat.

Convenience for Claude sessions ONLY. It cannot bind Codex or Antigravity,
so it is not the enforcement mechanism for routing; the runtime-neutral
record is ~/.claude/skills/steps/references/routing.md. This just means a
Claude chat opens already knowing which pools have headroom.

Design rules, in order of importance:

1. NEVER break session start. Any failure exits 0 with no output.
2. Stale data is announced, not printed as numbers. A chat routing
   confidently against three-day-old readings is worse than one that knows
   it is blind -- and this is the only alarm that the collector has died.
3. A missing or expired window is unknown, never 0. "Unknown" and "plenty
   of headroom" must never look the same.
"""

import datetime
import json
import os
import sys

STATUS = "/Users/anthony/Projects/ai-usage-dashboard/data/status.json"
DASHBOARD = "http://127.0.0.1:8990"
ROUTING = "~/.claude/skills/steps/references/routing.md"
ROOT = "/Users/anthony/Projects"
STALE_SECONDS = 600

# Windows worth showing, in display order: (provider, key, label)
SHOWN = [
    ("claude", "five_hour", "claude 5h"),
    ("claude", "seven_day", "claude week"),
    ("claude", "seven_day_fable", "fable week"),
    ("codex", "primary", "codex primary"),
    ("codex", "spark", "codex spark 5h"),
    # Spark's WEEKLY window is the one that actually gates it for days. Showing only
    # the 5-hour window announced "codex spark 0%" on 2026-09-03 while every Spark
    # call was being refused until 2026-09-08.
    ("codex", "spark_weekly", "codex spark week"),
    ("antigravity", "gemini_weekly_bucket", "gemini week"),
]


def age_phrase(seconds):
    if seconds < 5400:
        return "%d minutes" % round(seconds / 60)
    if seconds < 172800:
        return "%.1f hours" % (seconds / 3600)
    return "%.1f days" % (seconds / 86400)


def main():
    # Only inside Anthony's project root; nothing to route elsewhere.
    try:
        cwd = os.path.realpath(os.getcwd())
    except Exception:
        return
    if not (cwd == ROOT or cwd.startswith(ROOT + os.sep)):
        return

    try:
        with open(STATUS) as handle:
            doc = json.load(handle)
    except Exception:
        print(
            "Pools: %s is unreadable -- routing unverified. Treat all pool "
            "capacity as unknown and ask before routing. Dashboard: %s"
            % (STATUS, DASHBOARD)
        )
        return

    generated = doc.get("generatedAt") or ""
    age = None
    if generated:
        try:
            stamped = datetime.datetime.fromisoformat(generated.replace("Z", "+00:00"))
            age = (datetime.datetime.now(datetime.timezone.utc) - stamped).total_seconds()
        except Exception:
            age = None

    providers = doc.get("providers") or {}
    watched = ("claude", "codex", "antigravity")
    provider_ok = all((providers.get(name) or {}).get("ok", True) for name in watched)
    provider_stale = any((providers.get(name) or {}).get("stale", False) for name in watched)

    if age is None or age > STALE_SECONDS or not provider_ok or provider_stale:
        detail = "age unknown" if age is None else "%s old" % age_phrase(age)
        print(
            "Pools: usage data is STALE (%s, generated %s) -- routing "
            "unverified. The collector may have stopped. Treat all pool "
            "capacity as unknown, say so, and ask before routing. "
            "Dashboard: %s" % (detail, generated or "unknown", DASHBOARD)
        )
        return

    lines = []
    soonest = None
    for provider, key, label in SHOWN:
        windows = (providers.get(provider) or {}).get("windows") or []
        window = next((w for w in windows if w.get("key") == key), None)
        if window is None:
            lines.append("%s unknown (window absent)" % label)
            continue
        if window.get("expired"):
            lines.append("%s unknown (expired)" % label)
            continue
        util = window.get("utilization")
        if util is None:
            lines.append("%s unknown" % label)
            continue
        lines.append("%s %d%%" % (label, round(float(util))))
        friendly = window.get("resetsFriendly")
        countdown = window.get("resetsCountdown")
        if friendly and countdown and soonest is None and float(util) > 0:
            soonest = "%s refills %s (%s)" % (label, friendly, countdown)

    print("Pool status (fresh, %s) -- routing table: %s" % (generated, ROUTING))
    print("  " + " | ".join(lines))
    if soonest:
        print("  " + soonest)
    print(
        "  Claude's weekly is the scarce pool. Plans Anthony runs from Claude "
        "build with Opus 5.5 high for every writer and critic lane, reviewed by "
        "a fresh Opus 5.5 or gpt-6.1-sol (Anthony's ruling, 2026-10-02). "
        "Exploration, internal prose and mechanical work go to Gemini 3.8 Flash. "
        "A window shown as unknown is NOT headroom, and a 0% window whose pool "
        "still refuses calls is not headroom either: probe before you trust it."
    )


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)
