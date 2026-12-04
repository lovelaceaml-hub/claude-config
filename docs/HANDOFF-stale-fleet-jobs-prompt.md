# Kickoff: the eight stale fleet jobs

Written 2026-09-10T23:35Z by the Workflow Prune 2 coordinator (Fable 5.1). Paste into a fresh chat, or start it from the chip.

## What to do

Plan first, then implement in a separate chat. This chat produces a locked plan file at /Users/anthony/.claude/docs/PLAN-stale-fleet-jobs.md using the `interview` skill (grill mode on the findings) and the `steps` skill (every unit annotated with model, effort, lane, review; record Parallel, Steps, or Full project as the execution choice at the end). Anthony is not a programmer; explain outcomes in plain language. Never write an em dash or en dash.

Make the fixes in the separate implementation chat. In this chat, diagnose from real evidence, propose, record rulings, and write the plan.

## Ground truth to read first

1. /Users/anthony/Automation/fleet-status.json (the health check's last run; regenerated daily at 06:40 by com.anthony.fleet-health)
2. /Users/anthony/.claude/scripts/fleet-manifest.json (per-job evidence source, cadence, stale threshold, owner_note)
3. /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/lanes/L1.md (how the checker judges each job) and decisions/2026-09-10T15-45Z-L0-rulings.md rulings 1 and 2 (log mtime is not proof of health; explicit success heartbeats are the recorded follow-up)
4. /Users/anthony/.claude/docs/PLAN-workflow-prune-2.md, Decisions log: the "five silent jobs" premise was disproven once already on 2026-09-10 (they had written that day). Verify each job's real last run before calling it broken.
5. Each job's plist under /Users/anthony/Library/LaunchAgents/ and the script it runs.

## The eight jobs flagged stale at 2026-09-10T22:44Z

| Job | Last evidence | Threshold | Evidence | Where the script lives (from owner_note) |
|---|---|---|---|---|
| com.anthony.song-ingest | 424 min ago | 60 min, every 5 min | heartbeat line in /Users/anthony/Automation/heartbeats.jsonl | run-ingest.sh under /Users/anthony/tools/song-ingest |
| com.anthony.church-announcements | 422 min ago | 60 min, every 5 min | heartbeat line | run-organizer.sh (organizer.js) |
| com.anthony.church-data-backup | 696 min ago | 1800 min, daily 03:30 | heartbeat line via scripts/lib.mjs | backup.mjs |
| com.anthony.docs-scout-weekly | 6594 min ago (4.6 days) | 12000 min, weekly Sunday 08:4x | heartbeat via writer/weekly.mjs | docs scout |
| com.anthony.ai-system-audit | 13305 min ago (9.2 days) | 50400 min, monthly day 1 10:00 | heartbeat via run-monthly-audit.sh | /Users/anthony/.claude/scripts/run-monthly-audit.sh |
| com.anthony.browser-shield.refresh-archive | 10125 min ago (7 days) | 1800 min, daily 00:10 | log mtime, /Users/anthony/Library/Application Support/Browser Shield/archive-logs/refresh-archive.out.log | Browser Shield, /Users/anthony/Projects/browser-shield |
| com.anthony.browser-shield.refresh-watv-truth | 6689 min ago (4.6 days) | 1800 min, daily 00:40 | log mtime, .../archive-logs/refresh-watv-truth.out.log | Browser Shield |
| com.anthony.browser-shield.watv-emergency-archive | 14914 min ago (10.4 days) | 1800 min, daily 01:10 | log mtime, .../archive-logs/watv-org.out.log | Browser Shield |

Note on the two 5-minute jobs and church-data-backup: the checker's own note says the heartbeat line is written by the wrapper script. A gap of 7 hours on a 5-minute job while the checker reads a live file is a real signal, but it can also mean the Mac was asleep or the heartbeat file rotated. Check `launchctl print gui/501/<label>` for last exit status and run count, and the job's own log, before ruling.

Note on ai-system-audit and docs-scout-weekly: check whether the manifest's threshold is simply wrong for the schedule (monthly and weekly jobs read as stale between runs would be a manifest bug in /Users/anthony/.claude/scripts/fleet-manifest.json, fixed as a threshold change with a behavior test, not a job fix). The heartbeat for ai-system-audit currently reads `status: attention` with no `ok` key, which the checker treats as not ok by design (ruling 4).

## Boundaries

- Browser Shield writes to Drive under My Drive/Browser Shield, not Anthony Mac Storage; its canonical plan is /Users/anthony/Projects/browser-shield/docs/PLAN-1-browser-shield-rebuild.md. Read its Build log before proposing anything there.
- song-ingest and church-announcements touch LV Zion church data; read the `lv-zion-firebase-apps` skill before proposing changes.
- academy-quiz-sync, the-room, claude-remote-control are deliberately unloaded; not in scope.
- No PHI anywhere in this work. No credentials in files.
- Writers: Codex (gpt-5.6-luna) default, Haiku 4.5 low for mechanical rows, Sonnet 5 for judgment; routing table at /Users/anthony/.claude/skills/steps/references/routing.md. Reviews: one Sonnet 5 landing review per lane for personal automations.

## Deliverable of this chat

/Users/anthony/.claude/docs/PLAN-stale-fleet-jobs.md with: per-job diagnosis (broken, asleep, or threshold wrong), the fix or the manifest change, verification (the fleet check reports ok after the fix), a Build log, and the steps annotations. Record tree at /Users/anthony/Projects/docs/runs/<plan-id>/ when implementation starts.
