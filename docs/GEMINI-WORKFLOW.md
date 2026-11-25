# Gemini helpers for Codex and Claude

Both leads can invoke the installed Antigravity CLI directly. Anthony does not need to switch apps or run a terminal command. This uses Antigravity's existing signed-in model access, not a new Gemini API key.

## Choosing the model

**Current rule, replacing every older model choice on this page:** Gemini models (Anthony, 2026-11-23: "only use hydrogen and neon medium"): agy runs only `gemini-4-hydrogen-medium` (default) and `gemini-4-neon-medium` (harder work). Never Argon, never a high or xhigh effort, never Flash.

Verified with `agy models` on November 16, 2026:

- Routine work: `gemini-4-hydrogen-medium`. (No Flash fallback since 2026-11-23.)
- Harder analysis or independent review: `gemini-4-neon-medium` (Argon was the choice here before 2026-11-23).
- Also available in the Antigravity model list: Gemini 4 Hydrogen, with `gemini-4-hydrogen-low`, `gemini-4-hydrogen-medium`, `gemini-4-hydrogen-high` and `gemini-4-hydrogen-xhigh`. Medium effort is the routine automatic default; availability of other efforts is not an automatic selection.
- Pin the model explicitly. Never use Sonnet, Terra, or another provider model through this route. Do not silently replace a requested model.

## The wrapper (use this first)

`/Users/anthony/.claude/scripts/run-agy-agent.sh` is the standard way for Claude Code and Codex to hand a bounded task to Gemini (added November 20, 2026).

```sh
/Users/anthony/.claude/scripts/run-agy-agent.sh PROJECT_DIR 'Task brief here.'
/Users/anthony/.claude/scripts/run-agy-agent.sh PROJECT_DIR - < brief.txt
/Users/anthony/.claude/scripts/run-agy-agent.sh --conversation ID PROJECT_DIR 'Follow-up question.'
```

What it does:

- Runs `agy` from the project folder with `nice -n 19`, Hydrogen medium, plan (read-only) mode, JSON output and a 300 second limit by default.
- A new conversation first tells Gemini to read the project's `CLAUDE.md`, `AGENTS.md` and `docs/HANDOFF.md` (whichever exist), then the short helper rules (read-only, stay in the folder, no email or posting, no secrets, no full suite, no dashes), then the task. A `--conversation` follow-up sends only the new text.
- Prints one JSON object: `status`, `conversation_id`, `response`, `duration_seconds`, `total_tokens` (`--raw` gives agy's full JSON). Exits 0 only on `SUCCESS` with a non-empty response.
- Options: `--model` (only `gemini-4-hydrogen-medium` or `gemini-4-neon-medium` since 2026-11-23; anything else is refused), `--mode accept-edits` (refused unless the folder is a git worktree), `--timeout 5m` (never 0).
- Refuses to start when the Mac's 1-minute load is above 50, and refuses folders outside `/Users/anthony`. agy failed with "backend returned an empty conversation id" when started from `/private/tmp`, so run it from a real project folder or worktree.

Verified November 20, 2026: a read-only question in a project worktree returned `SUCCESS` in 32 seconds with the right answer after reading the three files; a `--conversation` follow-up returned `SUCCESS` in the same conversation; the worktree stayed clean. Each new conversation costs about 90,000 tokens of reading, so batch small questions into one brief.

The wrapper does not give agy Chrome or any browser control.

## Launching a bounded helper by hand

Run from the exact authorized checkout. For edits, use an isolated branch or worktree. The lead supplies a complete task brief, shared short helper rules, allowed files, current commit, completion checks and full-suite restrictions. Keep the lead's current session responsible for inspecting results and delivering.

```sh
nice -n 19 /Users/anthony/.local/bin/agy \
  --model gemini-4-hydrogen-medium --mode plan \
  --print-timeout 60s \
  --output-format json \
  --print 'Read-only bounded task and complete helper brief here.'
```

For explicitly authorized edits, choose `--mode accept-edits` in the isolated checkout. Do not globally bypass permissions. Use an appropriate finite timeout, inspect the returned status and denied actions, and report failure instead of treating empty output as completion. Do not retry a consequential action without inspecting its state.

## Cloud and local boundaries

The installed CLI advertises `--remote-agent`, but the verified runtime rejects its combination with `--print`: `--remote-agent does not support --print yet`. Do not claim unattended remote Antigravity delegation works through that combination. Prefer a supported provider cloud task for heavy or long work. Use `agy --print` for small foreground tasks that need the Mac checkout; keep it throttled and within the seven-local-agent cap. Model inference goes to the provider, while the helper and file tools run on the Mac.

## Automatic routing

Both leads assess Gemini during planning and automatically delegate suitable bounded research, independent analysis, routine implementation or focused review when it adds capacity or an independent opinion. Anthony does not need to request Gemini each time. Trivial questions stay with the lead, and completed work is not duplicated. The per-prompt routing hook surfaces Gemini capacity separately from Claude and Codex, including stale or expired readings. For low-allowance overflow, preserve the order Copilot, Antigravity, then authorized API overflow. Before substantial work, inspect fresh supported usage. The collector's November 16 Antigravity windows were marked expired, so their displayed zero did not prove spare capacity. A successful small check establishes current access, not a remaining quota.

Copilot's automatic code-review hook still uses Luna by default. This setup adds Gemini as a callable helper and overflow destination; it does not replace that review default. If Gemini is unavailable, the lead follows the next authorized route and reports the concrete limit without asking Anthony to run the terminal.

## Verification

A bounded November 16, 2026 call using `gemini-3.8-flash-low` returned status `SUCCESS` and the exact response `AGY_GEMINI_READY`. No task tools were requested. This verifies the existing sign-in and model access. Argon was present in the live model list, but no Argon inference check was needed.

The CLI warns that plan mode has no effect when slash command expansion is disabled. The recipe above therefore keeps plan mode without combining it with `--disable-slash-commands`. Plan mode is guidance, not a substitute for a bounded brief and checking denied actions and results.

Automatic delegation was made mandatory on November 16, 2026. It remains lead-directed task selection, not an independent background dispatcher. Both coding runtimes use the existing trusted routing hook; no new hook definition or account permission is needed.

## Standalone Gemini CLI removed

On November 16, 2026, Anthony requested removal of the independent CLI. Version 0.53.1 under Node 24.18.0 was uninstalled. `gemini` is no longer on PATH, and `agy models` still works. Shared instructions, credentials, API keys and conversation history remain intact. Do not invoke the retired executable.

Before removal, the CLI failed its Google-account model check with license error #3501. Google's [transition announcement](https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/) explains the move to Antigravity. No paid API fallback was enabled.

## Hydrogen routine default, November 16

Anthony corrected the routine model: "im pretty sure hydrogen was created to replace flash."
Google describes Hydrogen as an upgrade from Flash for rapid execution, while Argon serves harder reasoning. [Official announcement](https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-4-hydrogen/).

A bounded Hydrogen call returned `HYDROGEN_READY` with status `SUCCESS`. Use `gemini-4-hydrogen-medium` for routine work. (The Argon and Flash choices of that day were replaced on 2026-11-23: Neon medium for harder work, never Argon or Flash.) Full-suite tests retain their separate approved-model rule.

## Read-only git history allowed everywhere (Anthony, 2026-11-22)

Anthony asked to make this universal after two reviews stopped because headless agy auto-denied `git log`. The user-level allow list in `~/.gemini/antigravity-cli/settings.json` (applies to every project) now also allows `git log`, `git show`, `git branch`, `git for-each-ref`, `git ls-tree` and `git rev-parse`, alongside the existing `git status` and `git diff`. These only read history. Verified the same day: a Hydrogen plan-mode call in concert-backdrops ran `git log` and `git branch -r` with no denied actions. Still never use `--dangerously-skip-permissions`. Check `denied_actions` in the JSON output: a `SUCCESS` status with an empty response usually means a needed command was denied.

## Neon for harder work (Anthony, 2026-11-22; narrowed 2026-11-23)

His words: "agy can be used since i have Gemini subscription and should use it. Neon and argon are very good capable models"

- The Gemini subscription covers agy use, so leads use it readily for substantive work, not only overflow or routine tasks.
- Gemini 4 Neon medium (`gemini-4-neon-medium`) is the choice for harder work since 2026-11-23 (Argon and the low, high and xhigh efforts are no longer used): implementation in an isolated git worktree (`--mode accept-edits`), research, analysis and independent reviews. Hydrogen stays the default for simple, mechanical tasks.
- The wrapper `scripts/run-agy-agent.sh` accepts only Hydrogen medium and Neon medium. (History: Neon high and Argon high completed read-only reviews of concert-backdrops on 2026-11-22, before the 11/23 rule.)
- Headless agy cannot ask for permission. Give it a brief that needs only file tools, or allowed simple commands (one command per call, no chaining with `&&`, `|` or `;`); chained commands are auto-denied and the run ends with an empty response.
