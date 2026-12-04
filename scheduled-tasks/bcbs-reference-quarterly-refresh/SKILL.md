---
name: bcbs-reference-quarterly-refresh
description: Re-audit every Blue plan payer ID and filing limit against its source, rebuild the reference, open a pull request and update the Blue Plans Reference page
---

Carry forward Anthony's existing authorization for this task and its ordinary steps without asking for confirmation again.

Quarterly re-check of OptimuMedicine's Blue Cross Blue Shield payer reference. Anthony asked for this on 2026-10-14 ("do 5": a quarterly rebuild that re-audits payer IDs and filing limits). He approved Haiku workflow agents for this work. Before starting, read the current project AGENTS.md, docs/workflows/ai-instructions.md and docs/BCBS-PAYER-REFERENCE.md. If an owning source is unavailable, report the gap and continue with what is available. Use Outlook drafts for email correspondence when needed. Keep the reference focused on public payer information (omitting patient data, claim numbers, and dollar amounts).

Why on the Mac (cloud-first guidance): its working data and tools live in ~/Library/Application Support/Anthony/bcbs-ref/ on this Mac, and it rebuilds and publishes from them.

Paths:
- Project root: /Users/anthony/OM - Revenue Cycle Management (work in a separate git worktree so another session can use the main checkout).
- Data and tools: ~/Library/Application Support/Anthony/bcbs-ref/ (tools/refresh_inputs.py, tools/audit-workflow.js, tools/rebuild.py, tools/pdftext.py, build_inputs.json, built.json).
- Private Artifact "Blue Plans Reference": https://claude.ai/artifact/Y4KtoFshQDTvNvRqfas74Z

Steps:
1. Let D be today's date as YYYY-MM-DD and RUN = ~/Library/Application Support/Anthony/bcbs-ref/refresh/D. Run: python3 -I "~/Library/Application Support/Anthony/bcbs-ref/tools/refresh_inputs.py" "RUN" (expand the paths). It prints a JSON list of plan ids.
2. Run the Workflow tool with scriptPath ~/Library/Application Support/Anthony/bcbs-ref/tools/audit-workflow.js (expanded) and args {"dir": "RUN", "ids": <that list>}. Each Haiku agent reopens the source of every payer ID and filing limit and quotes it. When it completes, copy its journal.jsonl (path given in the completion notice) to RUN/journal.jsonl. If agents fail for network reasons, resume the workflow with resumeFromRunId and the same args once; if still failing, report the network failure.
3. Create a worktree: git -C "/Users/anthony/OM - Revenue Cycle Management" fetch origin, then git worktree add .claude/worktrees/bcbs-refresh-D -b bcbs-refresh-D origin/main (inside the project root). Call it W.
4. Rebuild: python3 -I "<bcbs-ref>/tools/rebuild.py" "W/docs/BCBS-PAYER-REFERENCE.md" "<your scratchpad>/blue-plans-reference.html" "RUN". It prints the re-audit tally (correct, mislabeled, wrong_value, not_found, unreadable). Check the new pages contain no em or en dashes and no dollar amounts.
5. Look for newer Anthem Nevada manuals: open https://www.anthem.com/nv/provider/individual-commercial/ manuals pages (WebFetch) and note if a commercial manual newer than PM_NV_00015 (effective 2026-10-01) is in effect (PM_NV_00016 was announced for 2027-01-01). If so, read its claims filing and ambulance pages with python3 -I tools/pdftext.py URL and report whether the 90-day filing limit, the one-year dispute window or the pickup-ZIP ambulance rule changed.
6. In W run ../../../.venv/bin/python scripts/check_docs.py. If it passes and the pages changed, commit (message "Blue reference: quarterly re-check D", ending with the Co-Authored-By line from the session's attribution reminder), push the branch, and open a pull request to main with gh. If nothing changed, remove the worktree and branch instead.
7. Update the Artifact: read https://claude.ai/artifact/Y4KtoFshQDTvNvRqfas74Z with the Artifact tool (action read), then publish the rebuilt HTML file to that url.
8. Report in plain language: the re-audit tally; every fact now disputed or no longer found (plan and what it is, no patient data); whether a newer Anthem Nevada manual changed anything; the pull request link; the Artifact link. Remind Anthony that RCM Inputs, Deadline Rules rows TF-ANTHEM-NV-COMM, TF-ANTHEM-NV-MCD and the AP-ANTHEM-NV-* rows came from this reference: if any of their sources changed, he can recheck them in Excel. End with a "What you need to do" list.