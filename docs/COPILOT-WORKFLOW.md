# Copilot workflow for Codex and Claude

## Automatic behavior

The shared rule now requires Copilot reviews for task code changes and overflow at 80% used or a confirmed usage limit. The lead checks supported live usage before substantial work and during long work. Stale readings never count as spare capacity. A fully exhausted lead cannot initiate a new handoff, so route before exhaustion.

Foreground hooks in Claude Code and Codex add routing context on each user prompt. A Stop hook runs one bounded, tool-free Luna code review for new task changes in the active Git checkout, then returns findings to the lead. It cannot edit, test, publish, merge, or launch subagents. The lead handles supported corrections.

This needs the Mac's active coding checkout and local CLI subscription login. No scheduled or background job was created. Cloud-first remains the route for long tasks or oversized reviews.

The review skips files already dirty or untracked when the session first saw that checkout, symlinks, non-code files, secret-like filenames, subagents, unchanged evidence and repeated Stop continuations. If an initially dirty code file changes again, the Stop hook explicitly sends the lead back to review the authorized edits, without submitting the earlier unrelated changes. Non-Git workspaces and cloud sessions rely on the shared rule. A review over 60 KB or one that cannot finish within 120 seconds needs a bounded cloud review. Luna is the explicit automatic-review model; the lead can request a stronger permitted reviewer for complex changes. Each local attempt has a 100-credit soft cap and runs once per diff, including failures, so it cannot loop and spend repeatedly.

Hook definitions are backed up in `config/copilot/hooks.json`; the runtime is `scripts/copilot-auto.py`. Merge those definitions into `~/.claude/settings.json` and `~/.codex/hooks.json` on a replacement Mac. Preserve other hooks and settings. Codex requires its normal hook trust review before new hooks execute. Existing running sessions may need to reopen to load hook configuration.

For Gemini helpers and the Antigravity overflow route, see `GEMINI-WORKFLOW.md`. Both Codex and Claude can call that installed CLI directly.

## Routes

- Lead assistant: keep the current Claude or Codex session responsible for scope, verification and delivery.
- Cloud tasks: use the repository's GitHub Agents page, choose Copilot and an explicit permitted model, and submit one bounded task. Copilot cloud access is already enabled for all repositories on the account. This uses GitHub compute, not the Mac.
- Review: use a bounded CLI review with only read tools, or request Copilot as a pull request reviewer after checking repository instructions and automatic checks. The lead verifies every actionable finding. Do not fix code or submit a review unless that assignment authorizes it.
- Overflow: use the CLI with an explicit permitted model for light local work, or use the cloud route for long work. Work in an isolated branch or checkout when editing, preserve existing edits and pass exact paths and acceptance checks.

## Model selection and cost

- Default CLI model: `gpt-6-luna`. Harder work: the newest Sol, `gpt-6.2-sol` since 2026-11-23. Independent review from an OpenAI lead: Gemini 4 Neon medium through agy (never Flash, Anthony 2026-11-23), or Grok or Kimi through Copilot on code only. Follow the shared model rules for all other choices.
- Never use Auto for delegated tasks: it can select prohibited models. Never silently substitute a model when the requested one is unavailable.
- GitHub's current `gh agent-task create` command has no model selector. Official cloud docs say entrypoints without a picker use Auto. Do not use that creation command or `/delegate` until permitted model selection is supported and verified. Listing and viewing tasks with `gh agent-task` works.
- Partner Claude/Codex agents are separate from the local Claude and Codex apps. Their account toggles are off as of setup. They are not needed for either lead to delegate to Copilot. Do not enable them silently or use ambiguous @Claude/@Codex mentions.
- Included allowance only. Account additional usage was disabled with a $0 budget at setup. Do not enable overages. Check the current balance with `/usage` or https://github.com/settings/copilot/features before substantial delegation.
- Use `--max-ai-credits 30` for a small check, or choose a deliberate higher cap for the task. This is a soft cap: a model call can overshoot it. The account's disabled overages are the spending backstop.
- Do not set provider API keys or BYOK settings for this workflow. Use the existing Copilot subscription login.

## CLI examples for the lead

Run from the exact authorized checkout. Put a complete bounded brief in the prompt, including the shared helper rules and project instructions. Use the installed `copilot` command; no terminal work is required from Anthony.

Read-only review:

```sh
nice -n 19 copilot -C /absolute/project/path \
  --model gpt-6-luna --max-ai-credits 100 \
  --disable-builtin-mcps --available-tools view grep glob \
  --deny-tool write --deny-tool shell --no-ask-user \
  -p 'Review the specified change only. Read AGENTS.md first. Do not edit, run commands, delegate, or publish. Report actionable findings with file and line evidence.'
```

For overflow edits, the lead chooses only the tool permissions necessary for the authorized task. Do not set global allow-all permissions. Inspect scripts before running checks. Never run a full suite without the specific current approval required by the shared rules.

## Handoff contents

Pass the repository, base commit, isolated branch, exact task, allowed files, completion checks, permitted model, credit cap and the shared short helper brief. Follow the owning project’s data handling rules and keep restricted personal data out of GitHub. No secrets in prompts or files. Include full-suite restrictions explicitly. Do not let the helper run additional agents with unapproved models. Inspect results before landing them.

## Verification on November 16, 2026

- Account: lovelaceaml-hub, Copilot Pro+ active.
- Included usage: website showed 47 of 7,000 credits used; CLI showed 49 of 7,000. Treat the balance as a live value with reporting lag, not a saved quota. Reset shown: November 30, 2026.
- Additional usage: not enabled, $0 budget.
- Cloud, CLI and code review: enabled. Cloud repository access: all repositories.
- CLI version 1.0.95. GitHub CLI authenticated using its existing keyring login.
- A bounded Luna prompt returned COPILOT_READY successfully.
- Shared instructions already reach Claude, Codex and Copilot through their existing instruction-file links.
- No cloud task was launched during setup. Cloud model selection and each project's checks must be inspected when dispatching the first real task.

References: https://docs.github.com/en/copilot/concepts/copilot-surfaces/copilot-cli and https://docs.github.com/en/copilot/how-tos/use-copilot-agents/cloud-agent/changing-the-ai-model

## Automatic setup validation

On November 16, 2026 the UserPromptSubmit and Stop definitions were merged into both local runtimes, preserving existing settings and hooks. Codex hook trust was completed through its normal hook browser. The shared rule applies to Claude and Codex sessions; hook execution requires those coding runtimes, not ordinary Claude web chat.

Focused fixture checks passed for the 80% threshold, stale and missing usage, clean-session no-op, initial-edit notice, automatic review continuation, unchanged-diff deduplication, timeout reporting and loop prevention. A live Luna review completed through the subscription. Its initial-edit finding was addressed by an explicit continuation for changed initial edits. The source-only review did not publish repository content or change files. No full project suite was run.

Automatic overflow is lead-directed delegation, not replacement of the model powering an existing chat. It cannot revive a lead after all allowance is exhausted. No continuous watcher was installed. Already-open sessions may need one reopen to load hooks.

## Live billing connection, November 16, 2026

Anthony authorized the existing GitHub CLI login's required `user` permission. AI Usage now polls GitHub's documented personal AI-credit report every ten minutes, using the keyring login. November's 7,000-credit allowance was verified on the account page. The collector marks missing access as Connect billing and leaves unverified future allowances unknown. Use the fresh `providers.copilot.creditUsage` reading in AI Usage, or the supported live account page, before substantial delegation. Billing has reporting lag. Paid additional usage remains disabled with a $0 budget.

Routine Gemini delegation now uses Hydrogen through Antigravity, with Neon medium for harder work; never Argon, high effort or Flash (Anthony, 2026-11-23). Standalone Gemini CLI was removed. The shared routing hook filters suspect, expired and malformed windows, and recognizes explicit source-reported usage limits.
