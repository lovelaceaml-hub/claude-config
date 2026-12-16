---
description: Tidy the session sidebar - archive finished work, name and file what is left
---
Tidy my sessions. Read-only first, then act only on the safe list.

1. list_sessions (include_archived false, limit 100).
2. Safe to archive without asking: sessions whose PR is MERGED or CLOSED and that are idle or unread with no question pending; scheduled-task runs that succeeded more than 24 hours ago.
3. Ask first: anything in needs_input, anything with uncommitted changes, anything pinned.
4. For each kept session with an auto title that does not say what it is, set a title in the form "<Project>: <task> (<status>)".
5. File kept sessions into sidebar sections: OM RCM, Church apps, Media, AI setup, Personal. Pin at most 3 (the ones I am actively working on today).
6. Report: archived N, renamed N, waiting on me N with links.
