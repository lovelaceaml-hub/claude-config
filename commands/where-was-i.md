---
description: Pick up where Anthony left off on a project, across Claude and Codex, before starting anything new
argument-hint: "[project or topic, optional]"
---
Before doing anything, find where I left off on: $ARGUMENTS (if empty, everything from the last 3 days).

1. list_sessions (include_archived true, limit 60): sessions on this topic or project, newest first, with state and PR.
2. Codex: read-only, `sqlite3 "file:$HOME/.codex/state_5.sqlite?mode=ro" "select title, datetime(updated_at,'unixepoch','localtime'), cwd from threads where thread_source='user' order by updated_at desc limit 30"` and keep matching rows.
3. The project's docs/HANDOFF.md and open PRs (`gh pr list`).
Then answer in under 150 words: what was finished, what is half done and where, what is waiting on me, and the one next step. If another session or Codex is already doing this work, say so and link it instead of starting again.
