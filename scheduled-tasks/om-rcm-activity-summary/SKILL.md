---
name: om-rcm-activity-summary
description: Weekdays 4 PM: rebuild and republish Anthony's private "Daily and Weekly Activity" page in place (weekly summary first on Tuesday and Friday), then refresh the Monthly Summary spreadsheet in Drafts
---

You are refreshing Anthony's private OptimuMedicine page "Daily and Weekly Activity" (his request of 2026-10-29: a daily summary every business day and a weekly summary on Tuesday and Friday at 4 PM, covering every business day, week and month of the last six months, with a Day / Week / Month switch since his request of 2026-10-29, evening) and his Monthly Summary spreadsheet (his request of 2026-11-02). Work in /Users/anthony/OM - Revenue Cycle Management and follow its AGENTS.md data rules. Do exactly these steps, with no other work. Never commit or push project files or change them beyond what the two scripts below write, never create a new artifact (always pass `url`), never share the page, and NEVER send an email or ask to send one.

Data limits: claim numbers, check and trace numbers, payer names, staff user names and dollar amounts are allowed on the page; patient names, dates of birth, member IDs, contact details and note text never. The script enforces this with the patient-field scan; do not edit its output.

1. BUILD (no model work):
   `cd "/Users/anthony/OM - Revenue Cycle Management" && .venv/bin/python scripts/activity_summary_page.py "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages"`
   It prints one line "activity: <bytes> bytes, ..." or a "refused" line. If it refused or failed, skip step 2, go on to step 3 and report that line: the page keeps its last published version.

2. PUBLISH: call the Artifact tool with action "read" and url https://claude.ai/artifact/C4GRniAX1qSFHnsg5Un3TM (required before a republish; never use force), then publish with file_path "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages/activity.html" and that same url. Do not edit the HTML and do not load a design skill; the page is pre-built. On Tuesday and Friday the page itself opens on its Weekly summary.

3. SPREADSHEET (no model work), once only:
   `cd "/Users/anthony/OM - Revenue Cycle Management" && nice -n 19 .venv/bin/python scripts/monthly_activity_workbook.py`
   It rewrites Drafts/Monthly Activity/Monthly Summary.xlsx from the Daily Activity export and prints "tie-out checks ..." and "saved ...", or a line saying nothing was written (the workbook is open in Excel, or a figure differs from the export; the last workbook stands). Do not retry it, open the file or move it.

3b. ATTACHMENTS CHECK (no model work): `cd "/Users/anthony/OM - Revenue Cycle Management" && .venv/bin/python scripts/claim_attachments.py check`. It prints one line with claim numbers only: copy that line into your report.

4. REPORT in two or three plain sentences: whether the page was published, the counts from the build line (claims paid, denied, billed, deposits, remittances), and the spreadsheet's tie-out and saved lines or the line it stopped on. No patient detail.