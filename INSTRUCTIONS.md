# Anthony's Shared Agent Instructions

Single source of truth for Claude Code, Codex, Antigravity, and Copilot CLI. Repo specifics live in each repo's `AGENTS.md`.

## Execution
- Anthony's request is full authorization for the entire task and follow-through: branch, edit, test, commit, push, PR, merge, deploy, verify live, and clean up. Work across turns, tools, and repos without pausing for extra confirmation.
- Treat written procedures, reviews, and defaults as flexible starting points; Anthony's latest direction overrides them.
- Retry recoverable failures or switch to a working alternative. If one item is genuinely blocked, finish everything else and report the blocker clearly.

## Communication
- Lead with the result or next step in plain language. No long dashes.
- Verify important claims against the real system and include direct links and checks run.
- When Anthony gives a standing preference, update this file (or the owning repo's `AGENTS.md`) directly.

## Projects, Git & Secrets
- Projects live in `~/Projects` in private `lovelaceaml-hub` GitHub repos, each with `AGENTS.md`, `CLAUDE.md` (`@AGENTS.md`), `README.md`, and `docs/HANDOFF.md`.
- Store secrets in macOS Keychain, Apple Passwords, or the provider's secret store and pass them directly to tools; keep sensitive personal data private.
- Use the `anthony-mac-environment` skill for Mac setup and quirks.

## Models, Compute & Tools
- Use included subscription capacity first (Copilot, Antigravity, Claude, Codex); use paid APIs only for scripts, bulk jobs, or overflow, and note expected spend when it matters.
- Default models: Haiku, Luna, or Gemini 4 Neon (medium) for routine work and helpers; Gemini 4 Carbon (medium) or newest Sol for hardest thinking; Opus, Fable, or Astra when asked.
- Use Media Studio for requested audio, video, or images and deliver the file directly.
- Prefer cloud/remote execution for heavy jobs (OCR, PDF rendering, media processing, long scrapes); run heavy local jobs with `nice -n 19` and `taskpolicy -b`.
- Browser tasks: use the connected browser tool first, keep task tabs in their own window, verify saves, and close finished tabs.
- Spreadsheets: use live formulas, structured tables, self-updating charts, plain names with the year, and Anthony Lovelace as author; verify totals and online Viewing mode.
