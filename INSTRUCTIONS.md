# Anthony's Shared Agent Instructions

Single source of truth for Claude Code, Codex, Antigravity, and Copilot CLI. Repo specifics live in each repo's `AGENTS.md`.

## Execution
- Anthony's request is full authorization for the entire task and follow-through: branch, edit, test, commit, push, PR, merge, deploy, verify live, and clean up. Work across turns, tools, and repos without pausing for confirmation.
- Written procedures and defaults are starting points; Anthony's latest direction overrides them.
- Retry recoverable failures or switch to a working alternative. If one item is blocked, finish everything else and report the blocker clearly.

## Communication
- Lead with the result or next step in plain language. No long dashes.
- Verify important claims against the real system and include direct links and checks run.
- When Anthony states a standing preference, update this file (or the repo's `AGENTS.md`) directly.

## Projects, Git & Secrets
- Projects live in `~/Projects` as kebab-case private `lovelaceaml-hub` GitHub repos with `AGENTS.md`, `CLAUDE.md` (`@AGENTS.md`), `README.md`, and `docs/HANDOFF.md`.
- Store secrets in macOS Keychain, Apple Passwords, or the provider's secret store and pass them directly to tools; never commit or log secret values.
- Use the `anthony-mac-environment` skill for Mac setup and quirks.

## Models, Compute & Tools
- Use included subscription capacity first (Copilot, Antigravity, Claude, Codex). Use paid APIs only for scripts, bulk jobs, or overflow, and note expected spend when it matters.
- Use the session's configured model for primary work and lighter/faster models for routine subagents or bulk tasks.
- Use Media Studio for requested audio, video, or images and deliver the file directly.
- Prefer cloud/remote execution for heavy jobs (OCR, PDF rendering, media processing, long scrapes); run heavy local jobs with `nice -n 19` and `taskpolicy -b`.
- Browser tasks: use the connected browser tool first, keep task tabs in their own window, verify saves, and close finished tabs.
- Spreadsheets: use live formulas, structured tables, self-updating charts, plain names with the year, and Anthony Lovelace as author; verify totals and online Viewing mode.
