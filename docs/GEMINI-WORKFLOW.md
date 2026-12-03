# Gemini helpers for Codex and Claude

Both leads can invoke the installed Antigravity CLI directly. Anthony does not need to switch apps or run a terminal command. This uses Antigravity's existing signed-in model access, not a new Gemini API key.

## Choosing the model

Anthony, 2026-12-03: "you need to use carbon and neon". Use Gemini 4 Carbon (`gemini-4-carbon-medium`) and Neon (`gemini-4-neon-medium`) for Antigravity work, not Hydrogen: Carbon for the hardest thinking (analysis, planning, render and pipeline problems), Neon for building, research and reviews. The older Hydrogen routine default below is superseded. Anthony can directly approve another model that Antigravity supports. Use `--model MODEL` for that choice. Continue through a supported route if the requested model is unavailable.

For full suites, prefer focused checks by default and carry forward Anthony's direct request or approval for a full run. Neon medium is the default Gemini choice for that run.

## The wrapper (use this first)

`/Users/anthony/.claude/scripts/run-agy-agent.sh` is the standard way for Claude Code and Codex to hand a bounded task to Gemini (added November 20, 2026).

```sh
/Users/anthony/.claude/scripts/run-agy-agent.sh PROJECT_DIR 'Task brief here.'
/Users/anthony/.claude/scripts/run-agy-agent.sh PROJECT_DIR - < brief.txt
/Users/anthony/.claude/scripts/run-agy-agent.sh --conversation ID PROJECT_DIR 'Follow-up question.'
```

What it does:

- Runs `agy` from the project folder with `nice -n 19`, Neon medium, plan (read-only) mode, JSON output and a 300 second limit by default.
- A new conversation first tells Gemini to read the project's `CLAUDE.md`, `AGENTS.md` and `docs/HANDOFF.md` (whichever exist), then the helper scope and operating defaults, then the task. A `--conversation` follow-up sends only the new text.
- Prints one JSON object: `status`, `conversation_id`, `response`, `duration_seconds`, `total_tokens` (`--raw` gives agy's full JSON). Exits 0 only on `SUCCESS` with a non-empty response.
- Use `--model` for a supported model and choose plan or edit mode for the work. `--approved-model` remains an alias for older callers.
- Choose a project folder Antigravity can access. Isolated checkouts and light local work are useful defaults.

Verified November 20, 2026: a read-only question in a project worktree returned `SUCCESS` in 32 seconds with the right answer after reading the three files; a `--conversation` follow-up returned `SUCCESS` in the same conversation; the worktree stayed clean. Each new conversation costs about 90,000 tokens of reading, so batch small questions into one brief.

The wrapper does not give agy Chrome or any browser control.

## Launching a bounded helper by hand

Use a checkout that fits the task. An isolated checkout is useful for parallel edits. Give the helper the scope, checks, and any approval Anthony already gave.

```sh
nice -n 19 /Users/anthony/.local/bin/agy \
  --model gemini-4-neon-medium --mode plan \
  --print-timeout 60s \
  --output-format json \
  --print 'Read-only bounded task and complete helper brief here.'
```

Choose edit mode when it fits the assignment. Check the result and use another supported route if Antigravity cannot complete the task.

## Cloud and local boundaries

The installed CLI advertises `--remote-agent`, but the verified runtime rejects its combination with `--print`: `--remote-agent does not support --print yet`. (Re-checked 2026-12-03 on 1.5.23.) Interactive cloud agents DO work (verified 2026-12-03): `agy --remote-agent --model MODEL -i 'prompt'` in a Terminal-panel tab, after a one-time "trust this folder" click by Anthony. Hydrogen, Carbon and Neon all got the same Linux devbox: 2 processors, 7 GB memory, 85 GB free disk, Python 3 and git, no Blender, no ffmpeg. GitHub works there already: Antigravity's built-in GitHub plugin signs `git` and `gh` in as lovelaceaml-hub with the noreply commit email, so a remote agent can clone, branch, push and open PRs with no setup. Too small to help render; good for code work and checks off the Mac. Prefer a supported provider cloud task for heavy or long work. Use `agy --print` for small foreground tasks that need the Mac checkout; keep it throttled and within the current local concurrency guidance. Model inference goes to the provider, while the helper and file tools run on the Mac.

## Automatic routing

Both leads can consider Gemini during planning and delegate suitable bounded research, independent analysis, routine implementation or focused review when it adds capacity or an independent opinion. Anthony does not need to request Gemini each time. Trivial questions stay with the lead, and completed work is not duplicated. The per-prompt routing hook surfaces Gemini capacity separately from Claude and Codex, including stale or expired readings. For low-allowance overflow, prefer the order Copilot, Antigravity, then authorized API overflow. Before substantial work, inspect fresh supported usage. The collector's November 16 Antigravity windows were marked expired, so their displayed zero did not prove spare capacity. A successful small check establishes current access, not a remaining quota.

Copilot's automatic code-review hook still uses Luna by default. This setup adds Gemini as a callable helper and overflow destination; it does not replace that review default. If Gemini is unavailable, the lead follows the next authorized route and reports the concrete limit without asking Anthony to run the terminal.

## Verification

A bounded November 16, 2026 call using `gemini-3.8-flash-low` returned status `SUCCESS` and the exact response `AGY_GEMINI_READY`. No task tools were requested. This verifies the existing sign-in and model access. Argon was present in the live model list, but no Argon inference check was needed.

The CLI warns that plan mode has no effect when slash command expansion is disabled. The recipe above therefore keeps plan mode without combining it with `--disable-slash-commands`. Plan mode is guidance, not a substitute for a bounded brief and checking denied actions and results.

Delegation is a lead-directed option for suitable work. Anthony can change the route or ask the lead to proceed directly. Both coding runtimes use the existing trusted routing hook; no new hook definition or account permission is needed.

## Standalone Gemini CLI removed

On November 16, 2026, Anthony requested removal of the independent CLI. Version 0.53.1 under Node 24.18.0 was uninstalled. `gemini` is no longer on PATH, and `agy models` still works. Shared instructions, credentials, API keys and conversation history remain intact. Do not invoke the retired executable.

Before removal, the CLI failed its Google-account model check with license error #3501. Google's [transition announcement](https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/) explains the move to Antigravity. No paid API fallback was enabled.

## Hydrogen routine default, November 16

Anthony corrected the routine model: "im pretty sure hydrogen was created to replace flash."
Google describes Hydrogen as an upgrade from Flash for rapid execution, while Argon serves harder reasoning. [Official announcement](https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-4-hydrogen/).

A bounded Hydrogen call returned `HYDROGEN_READY` with status `SUCCESS`. Use `gemini-4-hydrogen-medium` for routine work. (The Argon and Flash choices of that day were replaced on 2026-11-23: Neon medium became the preferred default for harder work.) Full-suite tests retain their separate approved-model rule.

## Read-only git history allowed everywhere (Anthony, 2026-11-22)

Anthony asked to make this universal after two reviews stopped because headless agy auto-denied `git log`. The user-level allow list in `~/.gemini/antigravity-cli/settings.json` (applies to every project) now also allows `git log`, `git show`, `git branch`, `git for-each-ref`, `git ls-tree` and `git rev-parse`, alongside the existing `git status` and `git diff`. These only read history. Verified the same day: a Hydrogen plan-mode call in concert-backdrops ran `git log` and `git branch -r` with no denied actions. Prefer the supported permission mode and route. Check `denied_actions` in the JSON output: a `SUCCESS` status with an empty response usually means a needed command was denied.

## Neon for harder work (Anthony, 2026-11-22; narrowed 2026-11-23)

His words: "agy can be used since i have Gemini subscription and should use it. Neon and argon are very good capable models"

- The Gemini subscription covers agy use, so leads use it readily for substantive work, not only overflow or routine tasks.
- Gemini 4 Neon medium (`gemini-4-neon-medium`) is the choice for harder work since 2026-11-23 (Argon and the low, high and xhigh efforts are no longer used): implementation in an isolated git worktree (`--mode accept-edits`), research, analysis and independent reviews. Hydrogen stays the default for simple, mechanical tasks.
- The wrapper defaults to Hydrogen medium or Neon medium and accepts a different supported choice via `--approved-model` when Anthony asks for it. (History: Neon high and Argon high completed read-only reviews of concert-backdrops on 2026-11-22, before the 11/23 rule.)
- Headless agy cannot ask for permission. Give it a brief that needs only file tools, or allowed simple commands (one command per call, no chaining with `&&`, `|` or `;`); chained commands are auto-denied and the run ends with an empty response.

## One launcher for agy jobs, shared by Claude and Codex (2026-12-01)

`/Users/anthony/.claude/scripts/run-agy-job.py` is the one command both leads use to hand Antigravity a job (Phase 3 of the plan Anthony approved on 2026-11-20). It builds on `run-agy-agent.sh`, which it calls.

```sh
python3 ~/.claude/scripts/run-agy-job.py --project PROJECT_DIR --title "Short title" --brief-file brief.txt --by claude
python3 ~/.claude/scripts/run-agy-job.py --project PROJECT_DIR --task <board task id> --by codex
#   --harder (Neon medium), --mode accept-edits, --timeout 10m, --kind operational --approval '"his words" (Anthony, date, where)'
```

What it does: posts the job on the project's shared task board (`team/agent_tasks.py`, branch `team-board`, folder `agent-tasks/`; skipped with `--no-board` or when the project has no board), or claims the task given; makes a fresh worktree `<project>/.claude/worktrees/agy-<id>` on branch `agy/<id>` from `origin/main`; sends the standing rules (own worktree only, no push or merge, no email, no sign-in, no portal or AdvanceClaim change, no patient details, focused tests only, one command per call), the brief and the answer shape (RESULT, EVIDENCE, CHANGES, UNVERIFIED); pins the model (`gemini-4-hydrogen-medium`, or `gemini-4-neon-medium` with `--harder`, since Neon replaced Argon for harder work on 2026-11-23); enforces the time limit plus a hard stop two minutes later; writes `~/Library/Application Support/Anthony/agy-jobs/<id>/` (brief, result.json, response.md, changes, diff, summary); commits an edit job's changes on its local branch only; flags a read-only job that changed a file; and moves the board task to needs-check with a one-line result.

The lead then checks the result itself (reads response.md and the diff, reruns what matters) and closes the task with `team/agent_tasks.py update <id> --status done` or `refused`. Nothing agy wrote is merged before that check. Projects: GEMINI.md at the project root is loaded by agy at start (verified 2026-12-01 in OM RCM: agy named GEMINI.md and AGENTS.md as loaded before opening any file).
