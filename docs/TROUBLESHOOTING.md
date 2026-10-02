# Troubleshooting: Claude + Codex

## Claude says “Not logged in”

1. Open Claude Code.
2. Type `/login` and press Return.
3. Complete the sign-in page that opens in the browser.
4. Start a fresh Claude session, then run `claude auto-mode critique` again.

This restores Claude access without changing the operating-system files.

## Claude still says “Bypass permissions”

1. Confirm `~/.claude/settings.json` contains `"defaultMode": "auto"`.
2. Run `claude --version`; Auto mode requires Claude Code 2.1.83 or later.
3. Run `claude auto-mode config`.
4. Start a new Claude session. Existing sessions may retain their starting mode.
5. If Auto mode is unavailable in Claude Code, confirm the plan, provider, and model requirements in Anthropic's current permission-mode documentation. Use `acceptEdits` temporarily; do not add unrestricted bypass to Claude Code host settings. Claude Desktop's separate project-scoped bypass and all-browser-actions settings are the accepted exception.

## Claude asks too many questions

- State the outcome, audience, examples, and “keep unchanged” boundaries.
- Say “make technical choices yourself; ask only about decisions that materially change the result.”
- Confirm Auto mode is active.
- Review `/permissions` for repeated Auto-mode denials. Add a destination to trusted infrastructure only when it is genuinely routine and internal.

## Claude or Codex ignores a standing rule

1. Start a fresh session so the current files load.
2. Run the AI-system audit.
3. In Claude, inspect `/context` or `/memory`.
4. In Codex or Antigravity, confirm `~/.codex/AGENTS.md` or `~/.gemini/GEMINI.md` links to `~/.claude/INSTRUCTIONS.md`.
5. Look for a nearer project instruction that conflicts with the shared rule.
6. Use `instruction-maintenance` to repair the authoritative source and remove duplication.

## A shared skill is missing

Run the audit. The canonical skill folder must exist in `~/.claude/skills`, and a symlink with the same name must exist in `~/.agents/skills`, `~/Projects/.agents/skills`, and any configured project customization folder.

Do not copy the skill into several places. Repair the link so future edits stay synchronized.

## Codex configuration changed after an update

Compare the stable facts in `~/.claude/config/codex-config-baseline.toml` with the live `~/.codex/config.toml`. Do not replace the live file wholesale; plugin caches, desktop values, and machine hashes are expected to change.

## Backup cannot reach GitHub

The work is still saved on the Mac. Re-authenticate the GitHub CLI as `lovelaceaml-hub`, then run `~/.claude/backup.sh` again. Never change a repository to public to work around an authentication problem.

If unrelated local files must remain untouched and the intended work is already
committed, run `~/.claude/backup.sh --push-only`. Read its final line carefully:
it distinguishes uploaded reviewed commits from local changes that are still not
backed up.

The backup script never stages files itself. If it stops because a repository is
dirty, ask an agent to separate and commit only the intended files; do not use a
blanket Git add to make the warning disappear.

If the script refuses a push because a committed file looks credential-shaped,
do not print the value. Ask an agent to identify the exact file safely, remove
the value from the commit, and rotate a real exposed credential through its
provider or Keychain workflow.

## Monthly audit reports dirty repositories

Ask an agent to inspect the named repository. Dirty means files have changed without a recorded commit; it does not automatically mean anything is broken. Preserve user changes, separate unrelated work, verify the intended changes, and back them up with a clear commit.

## The LaunchAgent did not run

1. Check that `~/Library/LaunchAgents/com.anthony.ai-system-audit.plist` exists.
2. Check `~/Automation/logs/ai-system-audit.log` and `.err.log`.
3. Run `~/.claude/scripts/run-monthly-audit.sh` manually.
4. Ask an agent to inspect `launchctl print gui/$(id -u)/com.anthony.ai-system-audit`.

The job intentionally uses home-level and `~/Automation` paths because macOS privacy controls can block background jobs from Desktop, Documents, and Downloads.

## The audit itself fails

Run `bash -n ~/.claude/scripts/audit-ai-system.sh` and then run it directly. The audit is read-only; a failure should produce a report rather than modify the operating system.
