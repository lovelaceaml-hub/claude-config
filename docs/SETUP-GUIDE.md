# Setup Guide — restoring Claude and Codex on a Mac

This guide restores Anthony's AI operating system after replacing or wiping the Mac. An agent should perform the terminal work; the click steps are included for the few moments that require Anthony.

## Fastest restoration

Install Claude Code and Codex, sign in, then tell either agent:

> Restore my private `claude-config`, `claude-skills`, and `projects-index` repositories from the `lovelaceaml-hub` GitHub account. Follow the setup guide in `claude-config`, recreate the adapters and skill links, restore the Plaud MCP paths, install the monthly audit, validate both tools, and do not copy secrets or transcripts.

## Accounts

- Claude and Codex account: `alovelace144@gmail.com`.
- GitHub account: `lovelaceaml-hub`, using git email `lovelace.aml@gmail.com`.
- Repositories are private unless Anthony explicitly requests otherwise.

## 1. Install and sign in

1. Install Claude Code from Anthropic's current official instructions.
2. Install the ChatGPT/Codex desktop app from OpenAI's official download page.
3. Open each app once and sign in.
4. Install the GitHub CLI at user level. On Anthony's current Mac it lives at `~/.local/bin/gh`; do not assume Homebrew is available.
5. Sign into GitHub through the browser if the agent reports that authentication expired.

## 2. Restore the source repositories

Restore these private repositories:

- `lovelaceaml-hub/claude-config` to `~/.claude`.
- `lovelaceaml-hub/claude-skills` to `~/.claude/skills`.
- `lovelaceaml-hub/projects-index` to `~/Projects` without overwriting individual project repositories.

The `~/.claude` repository uses an allow-list. Do not change it to a normal block-list, and never invite `settings.local.json`, session transcripts, caches, or tokens into Git.

## 3. Recreate live adapters

Run the adapter renderer:

    ~/.claude/scripts/render-adapters.sh

Then recreate these links:

    ~/.codex/AGENTS.md -> ~/.claude/policy/CODEX-AGENTS.generated.md
    ~/Projects/.agents/AGENTS.md -> ~/.claude/policy/CODEX-AGENTS.generated.md

Claude uses `~/.claude/CLAUDE.md`, which imports the shared policy and Claude adapter directly.

## 4. Restore shared skills

Every folder in `~/.claude/skills` must be linked into:

- `~/.agents/skills/`
- `~/Projects/.agents/skills/`
- `~/Projects/plaud-workflow/.agents/skills/` when that customization folder exists

Links keep one canonical skill body while making it available to Codex, Claude, and the workspace customization system. Do not leave ordinary copied skill folders in `~/.agents/skills`; move an old copy aside before creating its link. Run the system audit to find a missing or drifted link.

## 5. Restore Claude settings

The backed-up `~/.claude/settings.json` sets Auto mode and retains Anthropic's built-in classifier defaults. Auto mode requires a supported Claude Code version, plan, provider, and model.

Run:

    claude --version
    claude auto-mode config
    claude auto-mode critique

If Auto mode is unavailable in Claude Code, use `acceptEdits` until the account or model requirement is corrected. Do not add unrestricted bypass to Claude Code host settings. Claude Desktop's separate project-scoped bypass and all-browser-actions settings are an accepted Anthony-approved trade and must not be extended to new roots automatically.

`settings.local.json` is deliberately not restored because it may contain secrets and machine-specific approvals.

## 6. Restore Codex settings

Open `~/.claude/config/codex-config-baseline.toml` and compare it with the live `~/.codex/config.toml`; do not overwrite the entire live file.

Confirm:

- Model and reasoning defaults match the reviewed baseline unless Anthony has deliberately changed them.
- The `[features.multi_agent_v2]` settings expose per-sub-agent model routing and use the `agents` tool namespace; the Codex adapter routes substantial parallel work to Terra and clear, repeatable work to Luna while Sol leads.
- `/Users/anthony/Projects` is trusted.
- Installed document, browser, and computer-control plugins remain enabled.
- The Plaud MCP uses `/Users/anthony/.nvm/versions/node/v24.15.0/bin/node` and the `@plaud-ai/mcp` script inside `plaud-workflow`.

Codex may regenerate plugin paths, hashes, and desktop settings. Those machine values belong only in the live file.

## 7. Restore the monthly audit

Copy `~/.claude/launchd/com.anthony.ai-system-audit.plist` to `~/Library/LaunchAgents/`, load it with `launchctl`, and run the audit once manually.

The job runs at 10:00 AM on the first day of each month. Logs go under `~/Automation/logs/`; the latest private report goes to `~/.claude/audit-reports/latest.txt`.

## 8. Validate the full system

Run:

    ~/.claude/scripts/render-adapters.sh
    ~/.claude/scripts/audit-ai-system.sh
    ~/.claude/backup.sh

Use `~/.claude/backup.sh --push-only` only when an agent has already created a
reviewed narrow commit. It pushes existing commits without staging or committing
any other local changes, and reports which repositories still have Mac-only work.
Without that flag, the script fails closed when any repository is dirty and asks
an agent to review and commit exact files first.
Both modes scan every changed file version in outbound commit history for
credential-shaped content before they push, including values removed by a later
local commit.

Start a fresh Claude session and check `/context` or `/memory`. It should load the shared policy and Claude adapter once.

Start a fresh Codex task inside `~/Projects`. It should load the generated shared policy plus the Codex adapter and discover the shared skills.

The first time Codex sends an isolated review to Claude, approve the narrow `/Users/anthony/.claude/scripts/run-codex-claude-review.sh` command prefix. That launcher runs outside the workspace sandbox only so the native Claude executable can read its existing macOS Keychain credential; Claude's reviewer tools, customizations, connectors, session persistence, and live-repository access remain disabled.

Approve `/Users/anthony/.claude/scripts/run-codex-claude-agent.sh` when Codex first requests bounded Claude analysis. That bridge is read-only: it confines file access to one project and disables commands, edits, web access, connectors, customizations, and session persistence.

Ask each tool to explain its default work loop in one sentence. Both should describe grounding, appropriate planning, verification, documentation, and private backup; Claude should mention Auto mode, while Codex should mention its native sandbox or worktree choices. For a clearly separable large task, Codex should also describe Sol leading, Terra handling substantial parallel work, and Luna handling fast, repeatable work.

In that fresh Codex task, ask it to launch a no-file Luna probe. If the launcher does not expose `gpt-5.6-luna`, keep the documented Terra fallback and recheck after the next Codex update.

## Items that require separate restoration

- Keychain secrets.
- Firebase, Vercel, Google, Plaud, and other service logins.
- Individual project repositories.
- Chrome extensions.
- Project-specific LaunchAgents and local helpers.

Use each project's Setup Guide for those items.
