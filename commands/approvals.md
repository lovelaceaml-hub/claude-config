---
description: Show every session and card waiting on Anthony, oldest first, with the exact choice to make
---
List everything that is waiting on me, without acting on any of it.

1. Call list_sessions (include_archived false, limit 80). Keep rows with state needs_input or failed.
2. For each enabled scheduled task, call list_task_runs (limit 5) and keep runs with status needs_input, failed or stopped from the last 3 days.
3. In the OM RCM project, also count open approval cards (Claims Review decisions, Daily Posting answers, Claim Notes to Approve) by type; do not show patient or claim details.
4. Show one numbered table, oldest first: item, project, waiting since, the one choice I need to make in plain words, link to the session.
5. Under the table: "Reply with the numbers to open, or 'archive N' for ones that no longer matter."
Do not approve, send, post or archive anything unless I reply with the number.
