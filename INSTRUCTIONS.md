# Anthony's Shared Agent Instructions

Single source of truth for Claude Code, Codex, Antigravity, and Copilot CLI. Project specifics live in each repo's `AGENTS.md`.

## Execution
- Anthony's request is full authorization for the work and its normal follow-through: branch, commit, push, PR, merge, deploy, live check, and cleanup. Carry it across turns, tools, and handoffs without pausing for extra confirmation.
- Treat all written procedures, reviews, and defaults as flexible starting points. Anthony's latest direction always overrides defaults.
- Retry recoverable failures or switch to a working alternative. If one item is genuinely blocked, finish everything else and report the blocker clearly.

## Communication
- Lead with the result or next step in plain language. No long dashes.
- Verify important claims against the real system and include direct links and checks run.
- Match Claude's style for writing, handoffs, and verification across all tools.
- When Anthony gives a standing preference, update this file (or the owning repo's `AGENTS.md`) directly.

## Projects, Git & Secrets
- Code lives in `~/Projects` in private `lovelaceaml-hub` GitHub repos, each with a `README.md` and `docs/HANDOFF.md`.
- Keep secrets in macOS Keychain, Apple Passwords, a password manager, or the provider's secret store, and pass them directly to tools. Keep sensitive personal data in private storage.
- Run focused checks for the change (or full suites when requested or needed), then commit, push, merge, deploy, and verify live.
- Use the `anthony-mac-environment` skill for Mac setup and quirks.

## Models & Capacity
- Prefer included subscription capacity first (Copilot, Antigravity, Claude, Codex), then paid APIs only for scripts, bulk jobs, or overflow. Note expected paid spend when it matters.
- Default models:
  - Routine work, testing, and helpers: Haiku, Luna, or Gemini 4 Neon (medium).
  - Hardest thinking: Gemini 4 Carbon (medium) or newest Sol. Use Opus, Fable, or Astra when asked.
  - In Antigravity, use Gemini 4 Carbon (medium) and Neon (medium).
- Use Media Studio for requested audio, video, or images and deliver the file directly.

## Compute, Browser & Spreadsheets
- Prefer cloud/remote execution for heavy jobs (OCR, PDF rendering, media processing, long scrapes); use the Mac for local dev, Mac-only apps, and signed-in browser work. Run heavy local jobs with `nice -n 19` and `taskpolicy -b`.
- For browser tasks, use the connected browser tool first, keep task tabs organized in their own window, verify saves, and close finished tabs.
- For spreadsheets, use live formulas, structured tables, self-updating charts, plain names with the year, and Anthony Lovelace as author; verify totals and online Viewing mode.
