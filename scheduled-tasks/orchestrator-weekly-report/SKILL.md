---
name: orchestrator-weekly-report
description: Orchestrator weekly report — ledger rollup → stable private Artifact page → phone ping (Sundays 18:00)
---

You are running the Claude–Codex Orchestrator "weekly report" procedure (orchestrator sense — NOT the Plaud recordings digest). Do exactly these steps, in order, with no extra work. Use absolute paths only.

1. GENERATE: run `/usr/bin/python3 /Users/anthony/Projects/scripts/weekly_report.py`. It reads /Users/anthony/Projects/docs/orchestrator-ledger.csv plus live meters and /Users/anthony/Projects/docs/orchestrator-queue.md and writes /Users/anthony/Projects/docs/orchestrator-reports/weekly-<today's date>.md and the STABLE file /Users/anthony/Projects/docs/orchestrator-reports/weekly-latest.html. Read the new weekly-<date>.md to get the five headline lines (Built / Spent / Window % / Pass rate / Queued). If the script fails, go to step 4 (fallback) with the error in the ping message (generic wording only).

2. PUBLISH: the private page already exists at https://claude.ai/code/artifact/093eabb7-c84e-4ed3-a44a-cd036fddef9c. First call WebFetch on that URL (required — the Artifact tool refuses to redeploy until this session has viewed the current version; do NOT use force). Then call the Artifact tool with file_path=/Users/anthony/Projects/docs/orchestrator-reports/weekly-latest.html, url=https://claude.ai/code/artifact/093eabb7-c84e-4ed3-a44a-cd036fddef9c, favicon=📊, description="Private weekly rollup of orchestrator dispatches, tokens, pass rate, and queue.", label="week-<date>". Never publish without the url parameter (that would create a second page). Never add PHI, confidential-project detail, file contents, or thread IDs to the page — the generator already redacts; do not edit the HTML. Do not load or apply any design skill; the page is pre-built.

3. PING: run `bash /Users/anthony/Projects/scripts/orchestrator_notify.sh weekly-report --title "Orchestrator weekly report" --message "<the 5 headline numbers in one short line, e.g. 'Aug 13–19: Built 13 · Spent 384.3M ledger tokens · Claude wk 22% / Codex wk 96% · Pass 93% (13/1) · Queued 5'>" --url "https://claude.ai/code/artifact/093eabb7-c84e-4ed3-a44a-cd036fddef9c"`. Do NOT pass --force (quiet hours 22:00–07:00 deliver silently by design). Generic wording only: counts and percentages — never file contents, patient/client/financial detail, or confidential project names (use "(confidential project)" if the report does). Never print, log, or copy the ntfy topic.

4. FALLBACK: only if publishing in step 2 fails, copy the markdown to /Users/anthony/Projects/docs/daily-briefs/orchestrator-weekly-<date>.md and send the step-3 ping with that file path in --message instead of --url.

5. RECORD: `cd /Users/anthony/Projects && git add docs/orchestrator-reports/weekly-<date>.md docs/orchestrator-reports/weekly-latest.html docs/orchestrator-reports/notify-log.txt && git commit -m "Orchestrator weekly report <date> (scheduled)"`. Commit only; do not push. Do not stage anything else.

Finish with a 3-line summary: report path, Artifact URL (same as above), ping result line from /Users/anthony/Projects/docs/orchestrator-reports/notify-log.txt. Do not open other files, do not edit the queue, do not dispatch anything.