# Setup Guide: restoring Claude and Codex on a Mac

This guide restores Anthony's AI operating system after replacing or wiping the Mac. An agent performs the terminal work; click steps cover the few browser sign-ins that cannot be automated.

## Fastest restoration

Install Claude Code and Codex, sign in, then tell either agent:

> Restore my private `claude-config`, `claude-skills`, and `projects-index` repositories from the `lovelaceaml-hub` GitHub account. Follow the setup guide in `claude-config`, recreate the adapters and skill links, restore the Plaud MCP paths, install the monthly audit, and validate both tools while keeping secrets and transcripts out of Git.

## Accounts

- Claude and Codex account: `alovelace144@gmail.com`.
- GitHub account: `lovelaceaml-hub`, using git email `lovelace.aml@gmail.com`.
- Repositories default to private.

## 1. Install and sign in

1. Install Claude Code from Anthropic's current official instructions.
2. Install the ChatGPT/Codex desktop app from OpenAI's official download page.
3. Open each app once and sign in.
4. Install the GitHub CLI at user level. On Anthony's current Mac it lives at `~/.local/bin/gh`; Homebrew may not be installed.
5. Sign into GitHub through the browser if the agent reports that authentication expired.

## 2. Restore the source repositories

Restore these private repositories:

- `lovelaceaml-hub/claude-config` to `~/.claude`.
- `lovelaceaml-hub/claude-skills` to `~/.claude/skills`.
- `lovelaceaml-hub/projects-index` to `~/Projects` without overwriting individual project repositories.

The `~/.claude` repository uses an allow-list that keeps `settings.local.json`, session transcripts, caches, and tokens out of Git.

## 3. Recreate the instruction links

All four local clients read `~/.claude/INSTRUCTIONS.md`. Recreate these links:

    ~/.claude/CLAUDE.md  -> INSTRUCTIONS.md
    ~/.codex/AGENTS.md   -> ~/.claude/INSTRUCTIONS.md
    ~/.gemini/GEMINI.md  -> ~/.claude/INSTRUCTIONS.md
    ~/.copilot/copilot-instructions.md -> ~/.claude/INSTRUCTIONS.md

Cloud jobs use [the versioned repository instructions](SHARED-INSTRUCTIONS-ROLLOUT.md).

## 4. Restore shared skills

Link every folder in `~/.claude/skills` into:

- `~/.agents/skills/`
- `~/Projects/.agents/skills/`
- `~/Projects/plaud-workflow/.agents/skills/` when that customization folder exists

Links keep one canonical skill body while making it available to Codex, Claude, and the workspace customization system. Use symlinks rather than copied skill folders in `~/.agents/skills`; move any old copy aside before creating its link. Run the system audit to find a missing or drifted link.

## 5. Restore Claude settings

The backed-up `~/.claude/settings.json` sets Auto mode and retains Anthropic's built-in classifier defaults. Auto mode requires a supported Claude Code version, plan, provider, and model.

Run:

    claude --version
    claude auto-mode config
    claude auto-mode critique

If Auto mode is unavailable in Claude Code, use `acceptEdits` until the account or model requirement is met. Claude Desktop keeps its separate project-scoped bypass and all-browser-actions settings for its configured roots.

`settings.local.json` is deliberately not restored because it may contain secrets and machine-specific approvals.

## 6. Restore Codex settings

Open `~/.claude/config/codex-config-baseline.toml` and compare it with the live `~/.codex/config.toml`; merge only the baseline settings rather than overwriting the entire live file.

Confirm:

- Model and reasoning defaults match the reviewed baseline unless Anthony has deliberately changed them.
- The `[features.multi_agent_v2]` settings expose per-sub-agent model routing and use the `agents` tool namespace; Codex helpers run on `gpt-6-luna` while the main session leads.
- `/Users/anthony/Projects` is trusted.
- Installed document, browser, and computer-control plugins remain enabled.
- The Plaud MCP uses `/Users/anthony/.nvm/versions/node/v24.15.0/bin/node` and the `@plaud-ai/mcp` script inside `plaud-workflow`.

Codex may regenerate plugin paths, hashes, and desktop settings. Those machine values belong only in the live file.

## 7. Restore the monthly audit

Copy `~/.claude/launchd/com.anthony.ai-system-audit.plist` to `~/Library/LaunchAgents/`, load it with `launchctl`, and run the audit once manually.

The job runs at 10:00 AM on the first day of each month. Logs go under `~/Automation/logs/`; the latest private report goes to `~/.claude/audit-reports/latest.txt`.

## 8. Validate the full system

Run:

    ~/.claude/scripts/audit-ai-system.sh
    ~/.claude/backup.sh

Use `~/.claude/backup.sh --push-only` when commits are already ready to push without staging or committing other local changes; it reports which repositories still have Mac-only work. Without that flag, the script expects clean repositories before pushing. Both modes scan changed file versions in outbound commit history for credential-shaped content before pushing.

Start a fresh Claude session and check `/context` or `/memory`. It should load the shared instructions once.

Start a fresh Codex task inside `~/Projects`. It should load the shared instructions and discover the owning project’s skills.

Codex's isolated reviews to Claude run through `/Users/anthony/.claude/scripts/run-codex-claude-review.sh`. Pre-allow that command prefix in Codex's rules so reviews run without a prompt. That launcher runs outside the workspace sandbox so the native Claude executable can read its existing macOS Keychain credential; Claude's reviewer tools, customizations, connectors, session persistence, and live-repository access stay disabled.

Pre-allow `/Users/anthony/.claude/scripts/run-codex-claude-agent.sh` in Codex so bounded Claude analysis runs directly. That bridge is read-only: it confines file access to one project and disables commands, edits, web access, connectors, customizations, and session persistence.

Ask each tool to explain its default work loop in one sentence. Both should describe grounding, appropriate planning, verification, documentation, and private backup; Claude should mention Auto mode, while Codex should mention its native sandbox or worktree choices. For a clearly separable large task, Codex should also describe the main session leading and helpers running on `gpt-6-luna`.

In that fresh Codex task, ask it to launch a no-file `gpt-6-luna` probe. If the selected model is unavailable, report it and use the current shared routing defaults.

## Items that require separate restoration

- Keychain secrets.
- Firebase, Vercel, Google, Plaud, and other service logins.
- Individual project repositories.
- Chrome extensions.
- Project-specific LaunchAgents and local helpers.

Use each project's Setup Guide for those items.
