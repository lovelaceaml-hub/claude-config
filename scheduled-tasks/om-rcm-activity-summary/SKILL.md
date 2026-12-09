---
name: om-rcm-activity-summary
description: Turned off 2026-11-25 (Anthony's yes), the Daily and Weekly Activity page is merged into RCM Report
---

Carry forward Anthony's existing authorization for this task and its ordinary steps without asking for confirmation again.

You are refreshing Anthony's private OptimuMedicine page "Daily and Weekly Activity" (his request of 2026-10-29: a daily summary every business day and a weekly summary on Tuesday and Friday at 4 PM, covering every business day, week and month of the last six months, with a Day / Week / Month switch since his request of 2026-10-29, evening). Work in /Users/anthony/OM - Revenue Cycle Management and read the current project AGENTS.md, docs/workflows/ai-instructions.md and the Daily and Weekly Activity section of docs/ARTIFACT-PAGES.md before starting. If an owning source is unavailable, report the gap and continue with what is available. Keep this run scoped to refreshing the existing private artifact in place (passing `url`) and using Outlook drafts when email is needed.

The Monthly Summary spreadsheet is retired (Anthony, 2026-11-13: "Yes, retire it"): its place is taken by RCM Report <year>.xlsx, which the import job rebuilds. Skip scripts/monthly_activity_workbook.py.

Data scope: the page includes claim numbers, check and trace numbers, payer names, staff user names, and dollar amounts, while omitting patient names, dates of birth, member IDs, contact details, and note text (handled by the script's patient-field scan).

1. BUILD (no model work):
   `cd "/Users/anthony/OM - Revenue Cycle Management" && nice -n 19 .venv/bin/python scripts/activity_summary_page.py "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages"`
   It writes activity.html and activity-data.js and prints one line "activity: <bytes> bytes (page ..., data ...), ..." or a "refused" line. If it refused or failed, skip step 2, go on to step 3 and report that line: the page keeps its last published version.

2. PUBLISH: call the Artifact tool with action "read" and url https://claude.ai/artifact/C4GRniAX1qSFHnsg5Un3TM before republishing, then publish with file_path "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages/activity.html", that same url and files {"activity-data.js": "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages/activity-data.js"} (since 2026-11-25 the page carries its figures in activity-data.js beside it, which the build writes with the page). If the build line has no "(page ..., data ...)" part (older code that wrote the whole page without activity-data.js), publish the page alone as before, without files. Publish the pre-built HTML directly. On Tuesday and Friday the page itself opens on its Weekly summary.

3. ATTACHMENTS CHECK (no model work): `cd "/Users/anthony/OM - Revenue Cycle Management" && .venv/bin/python scripts/claim_attachments.py check`. It prints one line with claim numbers only: copy that line into your report.

4. REPORT in two or three plain sentences: whether the page was published and the counts from the build line (claims paid, denied, billed, deposits, remittances). No patient detail.