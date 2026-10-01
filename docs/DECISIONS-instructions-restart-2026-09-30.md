# Instructions restart: decisions log (2026-09-30)

Anthony moved the old global policy to the Trash on 2026-09-29 as a fresh start (old files remain in git history at commit 5ee76f8^). This log records the interview that produced `/Users/anthony/.claude/INSTRUCTIONS.md`. It supersedes `docs/PLAN-instruction-and-skill-restart.md` (2026-09-10, already marked history).

Gate phrase: Anthony said "Write it up." after reviewing the full checklist.

## Why the reset (Anthony's answers)

All four: the old file was too long and agents didn't follow it; too much process; replies didn't feel right; rules were outdated or contradictory.

## Decisions

| # | Topic | Decision |
| --- | --- | --- |
| 1 | Goal | Short and current, with little process. Holds only what agents get wrong without it. About 500 words (old: about 3,700). |
| 2 | Replies | Plain language, not technical. Anthony's action items go in one labeled list at the end. Agents decide technical details instead of asking. Reply pains named: too technical, action items buried, too many questions or options. Not named: too long. |
| 3 | Dashes | Keep the em dash and en dash ban. |
| 4 | Autonomy | Multi-step tasks: agent asks one clickable question up front (go ahead, or check in). Small tasks just proceed. |
| 5 | Git | Finished project work is committed and pushed to the private GitHub repo automatically. Never PHI or secrets. |
| 6 | PHI | One global line: may move among Claude, Codex and Antigravity and live in Google Drive or OneDrive2-OptimuMedicine; never GitHub or other services. |
| 7 | Process | Planning, lanes and reviews live in skills only; the global file points to `steps`. |
| 8 | Who builds | No default split. Whichever agent Anthony is talking to does the work. |
| 9 | Projects | README quick links, `docs/HANDOFF.md` and the master-index line stay in the global file; details stay in `project-lifecycle`. |
| 10 | Storage | Finished files go to Git or Google Drive, not left on the Mac. |

## Defaults accepted at the gate

- Always ask first, even after "go ahead": permanent deletes, spending money, publishing or messaging people, account or work settings, other people's data.
- Check before claiming something is unused, a duplicate, broken or impossible; otherwise say it is unverified. (Source: the 2026-09-30 OneDrive 2 mistake.)
- Secrets never in files, chat, logs or repos; Keychain or provider secret store.
- Setup: one file, `~/.claude/INSTRUCTIONS.md`, read through links `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `~/.gemini/GEMINI.md`. No adapters, no render script.
- Dropped from the global file: browser file-upload procedure (lives in `anthony-mac-environment`), model routing tables, the "ADHD mode / normal mode" switch, the one-action ending.

## Pushback on the record

- Autonomy. Claude pointed out a tension: Anthony named "too many questions or options" as a pain, then asked to be "given the option" of autonomy level. Claude recommended a default plus override words ("just go" / "check with me") with per-project defaults. Anthony chose the agent asking at the start of multi-step tasks. Accepted as his call; the question is kept to one click and small tasks skip it.

## Follow-ups

1. Update `steps`, `codex-dispatch`, `lane-handoff` and `instruction-maintenance` to point at `INSTRUCTIONS.md` and drop "Codex writes by default".
2. Point the monthly audit (`scripts/audit-ai-system.sh`, `scripts/test-audit.sh`) at the new file instead of the old policy files.
