# Claude-specific adapter

- Claude Code loads this file through `~/.claude/CLAUDE.md`; do not duplicate the shared policy in another `CLAUDE.md`.
- **Chips, one step at a time (Anthony, 2026-08-07, all projects):** in the Claude Code desktop app, whenever the next piece of work needs a NEW chat — a plan is approved, a step/section completes, or a handoff says "open a fresh chat" — create a background-task chip (`spawn_task`) for exactly ONE step: the next one. Never queue chips for future steps in advance (Anthony's explicit correction after 6 were queued at once). Each chip's prompt must be fully self-contained with absolute paths, name exactly one step, and gate on the prior step being complete (check the project's build-state file; stop and report if it isn't). When a step finishes, that session (or the session notified of completion) issues the next chip. Chips complement — never replace — the copy-paste prompt in the completion report, because chips do not survive app restarts. Dismiss stale chips (`dismiss_task`) when a step is superseded or already done.
- Use Auto mode for low-interruption work on Anthony's Mac. Keep Anthropic's built-in classifier defaults and the user-level environment boundaries in `settings.json`.
- Use Plan mode for difficult or consequential work and leave it for routine reversible edits. After planning, execute, verify, and finish the complete task.
- Use `/context`, `/memory`, `/compact`, and `/clear` to protect the context budget. Auto memory is helpful recall, not the authoritative home of rules.
- Use skills for detailed repeatable procedures. Local personal skills are not automatically available in Claude cloud or Cowork; use repository skills or installed plugins when cloud portability is required.
- Delegate independent research or review when Anthony asks for agents or an applicable skill requires it. Keep one writer for overlapping files and return summaries rather than noisy logs.
- Give important work an executable or visible success check. UI work requires a human-like browser walkthrough when practical.
- Use hooks only for narrow deterministic enforcement or notification. Never create a broad auto-approval hook or an automatic deploy hook.
- Review denials instead of working around Auto mode. If Auto mode is unavailable, fall back to `acceptEdits` and explain the account or model requirement in plain language.
