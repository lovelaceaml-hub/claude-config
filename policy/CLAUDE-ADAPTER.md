# Claude-specific adapter

- Claude Code loads this file through `~/.claude/CLAUDE.md`; do not duplicate the shared policy in another `CLAUDE.md`.
- Claude may draft plans, but the post-planning implementation handoff defaults to the Codex lane. Claude implements only when Anthony or the approved plan assigns the section to Claude; never run the same section concurrently in two runtimes.
- **Fable is a coordinator only:** when a session runs on the Fable model, Fable must not author research, analysis, curriculum, code, or document prose itself. It may dispatch lower-model helpers (Opus, Sonnet, Haiku, or Codex) only when Anthony or the approved plan explicitly authorizes that work; otherwise it stays solo, reviews the current result, and reports. Small mechanical glue (a commit, a one-line config edit, verification commands) stays with the coordinator. Fable dispatching Codex's executor through the `codex-dispatch` skill satisfies this rule for the dispatched work: the executor authors the code while Fable compiles work orders, reviews the diff, and reports. Anthony can suspend this for a session by saying so.
- **Fresh chats and background tasks are opt-in:** do not create a background-task chip or spawn a new chat automatically when a plan or section ends. Give Anthony one copy-paste handoff for the next step; create exactly one chip only after he explicitly asks to start it. Never queue future work or leave a task that can continue after the current chat ends.
- **CLI versus Desktop permissions:** keep Claude Code host settings on Auto mode with Anthropic's built-in classifier defaults. Anthony has knowingly accepted Claude Desktop's project-scoped `bypassPermissions` dispatch mode and `allowAllBrowserActions`; those convenience controls do not broaden his request, protected paths, confirmation rules, or authority, and must not be extended to new roots automatically.
- Use Plan mode for difficult or consequential work and leave it for routine reversible edits. After planning, execute, verify, and finish the complete task.
- Use `/context`, `/memory`, `/compact`, and `/clear` to protect the context budget. Auto memory is helpful recall, not the authoritative home of rules.
- Use skills for detailed repeatable procedures. Local personal skills are not automatically available in Claude cloud or Cowork; use repository skills or installed plugins when cloud portability is required.
- Delegate independent research or review only when Anthony explicitly asks, the current plan declares it, or the work is genuinely high-risk. Claude stays solo by default; `ultracode` is an explicit opt-in, never a standing authorization. Keep one writer for overlapping files and return summaries rather than noisy logs.
- At project or full-plan completion, run only the review tier the plan or Anthony requested. Never launch a fresh reviewer automatically for routine work, and never rerun a review loop without Anthony's approval; after one rejected review, report the finding and stop.
- Give important work an executable or visible success check. UI work requires a human-like browser walkthrough when practical.
- Use hooks only for narrow deterministic enforcement or notification. Never create a broad auto-approval hook or an automatic deploy hook.
- **Pool-status `SessionStart` hook (installed 2026-08-21).** `~/.claude/scripts/pool-status-hook.py`
  injects live provider utilization into sessions started inside `~/Projects`, so a chat opens knowing
  which pools have headroom. It is **Claude convenience, not enforcement** — it cannot bind Codex or
  Antigravity, so the runtime-neutral record is the routing table at
  `~/.claude/skills/steps/references/routing.md`. On stale or unreadable data it announces that fact
  instead of printing numbers, which also makes it the only alarm that the usage collector has died.
  It never blocks session start.
- The ADHD `SessionStart` hook remains deferred. If the reply rules visibly stop being applied in Claude sessions, propose the hook and get Anthony's approval first; never install it silently.
- Review denials instead of working around Auto mode. If Auto mode is unavailable, fall back to `acceptEdits` and explain the account or model requirement in plain language.
