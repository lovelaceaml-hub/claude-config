#!/bin/bash
# Exercise the audit against temporary healthy and deliberately broken fixtures.

set -euo pipefail

source_root="$(cd "$(dirname "$0")/.." && pwd)"

fixture="$(mktemp -d "${TMPDIR:-/tmp}/ai-os-audit-test.XXXXXX")"
trap 'rm -rf "$fixture"' EXIT

config="$fixture/claude"
skills="$fixture/skills"
workspace="$fixture/Projects"
codex="$fixture/codex"
gemini="$fixture/gemini"
copilot="$fixture/copilot"
export AI_OS_COPILOT_HOME="$copilot"
launch_agent="$fixture/com.anthony.ai-system-audit.plist"
global_skills="$fixture/global-skills"

# The claude-skills repo (steps, lane-handoff, parallel-runner, project-lifecycle,
# finish-and-verify, codex-dispatch, ...) lives at /Users/anthony/.claude/skills
# and is gitignored inside claude-config, so a plain `git worktree add` of this
# repo never checks it out. When this script's own repo root does not carry a
# real skills/ directory (the worktree case), fall back to the live skills
# root instead of failing the initial fixture copy.
skills_src="$source_root/skills"
if [ ! -d "$skills_src/steps" ]; then
  skills_src="${AI_OS_TEST_SKILLS_SOURCE:-/Users/anthony/.claude/skills}"
fi

mkdir -p "$config" "$skills" "$workspace/.agents/skills" "$workspace/plaud-workflow/.agents/skills" "$codex" "$global_skills" "$gemini/config/skills" "$copilot"
cp -R "$source_root/scripts" "$config/scripts"
cp -R "$source_root/docs" "$config/docs"
cp -R "$source_root/launchd" "$config/launchd"
cp "$source_root/INSTRUCTIONS.md" "$config/INSTRUCTIONS.md"
cp "$source_root/AGENTS.md" "$config/AGENTS.md"
ln -s "$config/INSTRUCTIONS.md" "$copilot/copilot-instructions.md"
# Relative, like the live link, so it survives the fixture being moved.
ln -s INSTRUCTIONS.md "$config/CLAUDE.md"
cp "$source_root/settings.json" "$config/settings.json"
cp "$source_root/launchd/com.anthony.ai-system-audit.plist" "$launch_agent"
cp -R "$source_root/scripts/fixtures/example-skill" "$skills/example-skill"
cp -R "$skills_src/steps" "$skills/steps"
cp -R "$skills_src/lane-handoff" "$skills/lane-handoff"
cp -R "$source_root/scripts/fixtures/build-polished-apps-skill" "$skills/build-polished-apps"
# The fixture copy is deliberately minimal (see its own header comment) and
# predates the L2b move of the UI-first completion paragraph out of
# SHARED-INSTRUCTIONS.md into the real build-polished-apps skill. Extend this
# temp-directory copy only (never the tracked fixture file) so the two checks
# that now read build-polished-apps/SKILL.md have real text to find and to
# corrupt.
cat >> "$skills/build-polished-apps/SKILL.md" <<'EOF'
- For every new app and future redesign, provide a complete clickable phone and desktop journey and call the app complete only once the completion review passes the fidelity, accessibility, function, and performance gates on the real production build.
EOF
cp -R "$skills_src/project-lifecycle" "$skills/project-lifecycle"
cp -R "$skills_src/finish-and-verify" "$skills/finish-and-verify"
cp -R "$skills_src/codex-dispatch" "$skills/codex-dispatch"
cp "$source_root/scripts/fixtures/codex-config.toml" "$codex/config.toml"

ln -s "$config/INSTRUCTIONS.md" "$codex/AGENTS.md"
ln -s "$config/INSTRUCTIONS.md" "$gemini/GEMINI.md"
ln -s "$skills/example-skill" "$workspace/.agents/skills/example-skill"
ln -s "$skills/example-skill" "$workspace/plaud-workflow/.agents/skills/example-skill"
ln -s "$skills/example-skill" "$global_skills/example-skill"
ln -s "$skills/steps" "$workspace/.agents/skills/steps"
ln -s "$skills/steps" "$workspace/plaud-workflow/.agents/skills/steps"
ln -s "$skills/steps" "$global_skills/steps"
ln -s "$skills/steps" "$gemini/config/skills/steps"
ln -s "$skills/lane-handoff" "$workspace/.agents/skills/lane-handoff"
ln -s "$skills/lane-handoff" "$workspace/plaud-workflow/.agents/skills/lane-handoff"
ln -s "$skills/lane-handoff" "$global_skills/lane-handoff"
ln -s "$skills/lane-handoff" "$gemini/config/skills/lane-handoff"
ln -s "$skills/example-skill" "$gemini/config/skills/example-skill"
ln -s "$skills/build-polished-apps" "$workspace/.agents/skills/build-polished-apps"
ln -s "$skills/build-polished-apps" "$workspace/plaud-workflow/.agents/skills/build-polished-apps"
ln -s "$skills/build-polished-apps" "$global_skills/build-polished-apps"
ln -s "$skills/build-polished-apps" "$gemini/config/skills/build-polished-apps"
ln -s "$skills/project-lifecycle" "$workspace/.agents/skills/project-lifecycle"
ln -s "$skills/project-lifecycle" "$workspace/plaud-workflow/.agents/skills/project-lifecycle"
ln -s "$skills/project-lifecycle" "$global_skills/project-lifecycle"
ln -s "$skills/project-lifecycle" "$gemini/config/skills/project-lifecycle"
ln -s "$skills/finish-and-verify" "$workspace/.agents/skills/finish-and-verify"
ln -s "$skills/finish-and-verify" "$workspace/plaud-workflow/.agents/skills/finish-and-verify"
ln -s "$skills/finish-and-verify" "$global_skills/finish-and-verify"
ln -s "$skills/finish-and-verify" "$gemini/config/skills/finish-and-verify"
ln -s "$skills/codex-dispatch" "$workspace/.agents/skills/codex-dispatch"
ln -s "$skills/codex-dispatch" "$workspace/plaud-workflow/.agents/skills/codex-dispatch"
ln -s "$skills/codex-dispatch" "$global_skills/codex-dispatch"
ln -s "$skills/codex-dispatch" "$gemini/config/skills/codex-dispatch"

for repo in "$config" "$skills" "$workspace"; do
  git -C "$repo" init -q
  git -C "$repo" remote add origin "https://github.com/lovelaceaml-hub/fixture.git"
  git -C "$repo" add -A
  git -C "$repo" commit -q -m 'Create healthy audit fixture'
done

run_audit() {
  AI_OS_CONFIG_ROOT="$config" \
  AI_OS_SKILLS_ROOT="$skills" \
  AI_OS_WORKSPACE="$workspace" \
  AI_OS_CODEX_HOME="$codex" \
  AI_OS_GEMINI_HOME="$gemini" \
  AI_OS_LAUNCH_AGENT="$launch_agent" \
  AI_OS_GLOBAL_SKILLS_ROOT="$global_skills" \
  AI_OS_SKIP_REMOTE_CHECKS=1 \
  AI_OS_SKIP_LAUNCHCTL=1 \
  "$config/scripts/audit-ai-system.sh" >/dev/null 2>&1
}

run_audit_output() {
  AI_OS_CONFIG_ROOT="$config" \
  AI_OS_SKILLS_ROOT="$skills" \
  AI_OS_WORKSPACE="$workspace" \
  AI_OS_CODEX_HOME="$codex" \
  AI_OS_GEMINI_HOME="$gemini" \
  AI_OS_LAUNCH_AGENT="$launch_agent" \
  AI_OS_GLOBAL_SKILLS_ROOT="$global_skills" \
  AI_OS_SKIP_REMOTE_CHECKS=1 \
  AI_OS_SKIP_LAUNCHCTL=1 \
  "$config/scripts/audit-ai-system.sh" 2>&1 || true
}

run_codex_only() {
  AI_OS_CONFIG_ROOT="$config" \
  AI_OS_SKILLS_ROOT="$skills" \
  AI_OS_CODEX_HOME="$codex" \
  AI_OS_GEMINI_HOME="$gemini" \
  AI_OS_CODEX_ONLY=1 \
  "$config/scripts/audit-ai-system.sh" >/dev/null 2>&1
}


if ! run_audit; then
  echo 'Healthy audit fixture failed:' >&2
  run_audit_output >&2
  exit 1
fi
if ! run_codex_only; then
  echo 'Healthy Codex-only audit fixture failed.' >&2
  exit 1
fi

# The three runtimes read the one shared file through links. The fixture repo
# gets dirty when its own files change (a failure of its own), so those cases
# assert on the audit's OUTPUT line, not just its exit code.
unlink "$codex/AGENTS.md"
if run_codex_only; then
  echo 'Audit failed to detect a missing Codex link to INSTRUCTIONS.md.' >&2
  exit 1
fi
ln -s "$config/INSTRUCTIONS.md" "$codex/AGENTS.md"

unlink "$gemini/GEMINI.md"
printf 'stale standalone instructions\n' > "$fixture/stale-GEMINI.md"
ln -s "$fixture/stale-GEMINI.md" "$gemini/GEMINI.md"
if run_codex_only; then
  echo 'Audit failed to detect an Antigravity link that points away from INSTRUCTIONS.md.' >&2
  exit 1
fi
unlink "$gemini/GEMINI.md"
ln -s "$config/INSTRUCTIONS.md" "$gemini/GEMINI.md"

unlink "$config/CLAUDE.md"
cp "$config/INSTRUCTIONS.md" "$config/CLAUDE.md"
if ! run_audit_output | grep -q "FAIL  $config/CLAUDE.md links to INSTRUCTIONS.md"; then
  echo 'Audit failed to detect a standalone CLAUDE.md copy instead of the link.' >&2
  exit 1
fi
rm "$config/CLAUDE.md"
ln -s INSTRUCTIONS.md "$config/CLAUDE.md"

printf '\nAn em dash \342\200\224 slipped in.\n' >> "$config/INSTRUCTIONS.md"
if ! run_audit_output | grep -q 'FAIL  INSTRUCTIONS.md contains no em or en dashes'; then
  echo 'Audit failed to detect an em dash in INSTRUCTIONS.md.' >&2
  exit 1
fi
cp "$source_root/INSTRUCTIONS.md" "$config/INSTRUCTIONS.md"

mv "$config/INSTRUCTIONS.md" "$fixture/INSTRUCTIONS.md.away"
if ! run_audit_output | grep -q 'FAIL  Shared instructions file exists (INSTRUCTIONS.md)'; then
  echo 'Audit failed to detect a missing INSTRUCTIONS.md.' >&2
  exit 1
fi
mv "$fixture/INSTRUCTIONS.md.away" "$config/INSTRUCTIONS.md"

unlink "$gemini/config/skills/steps"
if run_audit; then
  echo 'Audit failed to detect a broken Antigravity steps skill link.' >&2
  exit 1
fi
ln -s "$skills/steps" "$gemini/config/skills/steps"

unlink "$gemini/config/skills/example-skill"
if run_audit; then
  echo 'Audit failed to detect a missing Antigravity skill link (non-steps skill).' >&2
  exit 1
fi
ln -s "$skills/example-skill" "$gemini/config/skills/example-skill"

# The copy also dirties the fixture repo (its own failure), so assert on the
# audit's OUTPUT line, not just its exit code.
cp -R "$source_root/scripts/fixtures/example-skill" "$workspace/.agents/skills/unmanaged-copy"
if ! run_audit_output | grep -q 'Unmanaged skill copy'; then
  echo 'Audit failed to warn about an unmanaged real-directory skill copy.' >&2
  exit 1
fi
rm -rf "$workspace/.agents/skills/unmanaged-copy"

# The Claude app's synced-skills folder is managed by the app, not a stray
# copy. Without its manifest it is just another real directory and must warn.
mkdir -p "$global_skills/synced/account/example-skill"
printf '{"skills": []}\n' > "$global_skills/synced/account/manifest.json"
if ! run_audit; then
  echo 'Audit flagged the Claude app synced-skills folder.' >&2
  run_audit_output | grep -v '^PASS' >&2
  exit 1
fi
rm "$global_skills/synced/account/manifest.json"
if ! run_audit_output | grep -q 'Unmanaged skill copy'; then
  echo 'Audit failed to warn about a synced folder without the Claude app manifest.' >&2
  exit 1
fi
rm -rf "$global_skills/synced"

rm -rf "$gemini/config/skills"
if run_audit; then
  echo 'Audit failed to detect a missing Antigravity skills directory.' >&2
  exit 1
fi
mkdir -p "$gemini/config/skills"
ln -s "$skills/steps" "$gemini/config/skills/steps"
ln -s "$skills/lane-handoff" "$gemini/config/skills/lane-handoff"
ln -s "$skills/example-skill" "$gemini/config/skills/example-skill"
ln -s "$skills/build-polished-apps" "$gemini/config/skills/build-polished-apps"
ln -s "$skills/project-lifecycle" "$gemini/config/skills/project-lifecycle"
ln -s "$skills/finish-and-verify" "$gemini/config/skills/finish-and-verify"
ln -s "$skills/codex-dispatch" "$gemini/config/skills/codex-dispatch"

sed -i '' 's/hide_spawn_agent_metadata = false/hide_spawn_agent_metadata = true/' "$codex/config.toml"
if run_audit; then
  echo 'Audit failed to detect hidden Codex sub-agent model routing.' >&2
  exit 1
fi
sed -i '' 's/hide_spawn_agent_metadata = true/hide_spawn_agent_metadata = false/' "$codex/config.toml"

sed -i '' 's/tool_namespace = "agents"/tool_namespace = "collaboration"/' "$codex/config.toml"
if run_audit; then
  echo 'Audit failed to detect the incompatible Codex multi-agent tool namespace.' >&2
  exit 1
fi
sed -i '' 's/tool_namespace = "collaboration"/tool_namespace = "agents"/' "$codex/config.toml"

sed -i '' '/^\[agents\]$/,/^\[/{/max_concurrent_threads_per_session = 100/d;}' "$codex/config.toml"
if run_audit; then
  echo 'Audit failed to detect a missing primary Codex concurrency ceiling.' >&2
  exit 1
fi
cp "$source_root/scripts/fixtures/codex-config.toml" "$codex/config.toml"

sed -i '' '/\[features.multi_agent_v2\]/,/^\[/{s/max_concurrent_threads_per_session = 100/max_concurrent_threads_per_session = 50/;}' "$codex/config.toml"
if run_audit; then
  echo 'Audit failed to detect a mismatched Multi-Agent V2 compatibility ceiling.' >&2
  exit 1
fi
cp "$source_root/scripts/fixtures/codex-config.toml" "$codex/config.toml"

sed -i '' 's/max_depth = 2/max_depth = 3/' "$codex/config.toml"
if run_audit; then
  echo 'Audit failed to detect Codex nested-depth drift.' >&2
  exit 1
fi
cp "$source_root/scripts/fixtures/codex-config.toml" "$codex/config.toml"

sed -i '' 's#/Users/anthony/.claude/scripts/run-codex-claude-review.sh#scripts/run-codex-claude-review.sh#' "$config/docs/CREATION-GUIDE.md"
if run_codex_only; then
  echo 'Audit failed to detect a noncanonical Claude review path in the creation guide.' >&2
  exit 1
fi
cp "$source_root/docs/CREATION-GUIDE.md" "$config/docs/CREATION-GUIDE.md"

sed -i '' 's#/Users/anthony/.claude/scripts/run-codex-claude-review.sh#scripts/run-codex-claude-review.sh#' "$config/docs/SETUP-GUIDE.md"
if run_codex_only; then
  echo 'Audit failed to detect a noncanonical Claude review path in the setup guide.' >&2
  exit 1
fi
cp "$source_root/docs/SETUP-GUIDE.md" "$config/docs/SETUP-GUIDE.md"

sed -i '' 's#/Users/anthony/.claude/scripts/run-codex-claude-agent.sh#scripts/run-codex-claude-agent.sh#' "$config/docs/SETUP-GUIDE.md"
if run_codex_only; then
  echo 'Audit failed to detect a noncanonical Claude agent path in the setup guide.' >&2
  exit 1
fi
cp "$source_root/docs/SETUP-GUIDE.md" "$config/docs/SETUP-GUIDE.md"

sed -i '' 's/Claude implementation is a lane assignment, not a hidden agent call/Claude implementation may use the hidden agent bridge/' "$skills/steps/references/runtime-cards.md"
if run_codex_only; then
  echo 'Audit failed to detect hidden Claude implementation in Steps.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/add an independent review only when the plan or Anthony requests it/add an independent review for every completion/' "$config/docs/CREATION-GUIDE.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale guide that contradicts the standing review waiver.' >&2
  exit 1
fi
cp "$source_root/docs/CREATION-GUIDE.md" "$config/docs/CREATION-GUIDE.md"

sed -i '' "s/inside the work's authorized privacy, data, provider, and permission boundary/without regard to provider boundaries/" "$skills/finish-and-verify/SKILL.md"
if ! run_audit_output | grep -q 'FAIL  Shared completion review preserves authorization boundaries'; then
  echo 'Audit failed to detect removal of the shared completion privacy boundary.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/Interim commits follow their declared controller, independent, or deferred review tier/Interim commits require both completion reviews/' "$skills/lane-handoff/SKILL.md"
if ! run_audit_output | grep -q 'FAIL  Shared completion gate preserves interim section commits'; then
  echo 'Audit failed to detect a completion gate that blocks interim section commits.' >&2
  exit 1
fi
cp -R "$skills_src/lane-handoff/." "$skills/lane-handoff/"

sed -i '' 's/history-free isolated review tree containing only the authorized, verdict-sanitized payload/writable live repository containing unsanitized verdicts/' "$skills/steps/references/runtime-cards.md"
if run_codex_only; then
  echo 'Audit failed to detect a writable Claude completion reviewer.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Report any exact blocker and leave completion pending/Report the blocker and call the project complete/' "$skills/project-lifecycle/SKILL.md"
if ! run_audit_output | grep -q 'FAIL  Project lifecycle blocks false completion when review is missing'; then
  echo 'Audit failed to detect false completion in project-lifecycle.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's/--safe-mode --strict-mcp-config/--permission-mode plan/' "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect inherited Claude customizations in Opus review.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' "s#PATH='/usr/bin:/bin:/usr/sbin:/sbin'#PATH='/tmp:/usr/bin:/bin'#" "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect an untrusted Claude review PATH.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' 's/manifest does not enumerate every payload file exactly once/manifest accepts unlisted files/' "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect incomplete Claude review manifest enforcement.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' 's/Claude review diagnostic:/Review failed:/' "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect discarded Claude review diagnostics.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' 's/--disable-slash-commands --tools "" --no-session-persistence/--tools default/' "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect model-visible tools enabled for Opus review.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' 's/--output-format json/--output-format text/' "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect unstructured Claude review output.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' 's/(.structured_output.review | gsub("\[\[:space:\]\]"; "") | length) > 0/true/' "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect acceptance of an empty Claude review.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' 's/--json-schema "$review_schema"/--json-schema "{}"/' "$config/scripts/run-codex-claude-review.sh"
if run_codex_only; then
  echo 'Audit failed to detect a missing Claude review schema.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-review.sh" "$config/scripts/run-codex-claude-review.sh"

sed -i '' 's/--restricted --safe-mode --strict-mcp-config/--safe-mode --strict-mcp-config/' "$config/scripts/run-codex-claude-agent.sh"
if run_codex_only; then
  echo 'Audit failed to detect an unconfined Claude agent call.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-agent.sh" "$config/scripts/run-codex-claude-agent.sh"

sed -i '' "s#PATH='/usr/bin:/bin:/usr/sbin:/sbin'#PATH='/tmp:/usr/bin:/bin'#" "$config/scripts/run-codex-claude-agent.sh"
if run_codex_only; then
  echo 'Audit failed to detect an untrusted Claude agent PATH.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-agent.sh" "$config/scripts/run-codex-claude-agent.sh"

sed -i '' 's/Claude agent diagnostic:/Agent failed:/' "$config/scripts/run-codex-claude-agent.sh"
if run_codex_only; then
  echo 'Audit failed to detect discarded Claude agent diagnostics.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-agent.sh" "$config/scripts/run-codex-claude-agent.sh"

sed -i '' 's/--tools "Read,Glob,Grep"/--tools "Read,Glob,Grep,Edit,Bash"/' "$config/scripts/run-codex-claude-agent.sh"
if run_codex_only; then
  echo 'Audit failed to detect write and command tools in the Claude agent launcher.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-agent.sh" "$config/scripts/run-codex-claude-agent.sh"

sed -i '' 's/project contains a symlink whose target escapes the approved root/project symlink accepted/' "$config/scripts/run-codex-claude-agent.sh"
if run_codex_only; then
  echo 'Audit failed to detect missing Claude agent symlink protection.' >&2
  exit 1
fi
cp "$source_root/scripts/run-codex-claude-agent.sh" "$config/scripts/run-codex-claude-agent.sh"

sed -i '' 's/sandbox_permissions: require_escalated/sandbox_permissions: use_default/' "$skills/steps/references/runtime-cards.md"
if run_codex_only; then
  echo 'Audit failed to detect a Claude review left inside the Codex Keychain sandbox.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Credentials never cross providers or enter reviewer payloads/Credentials may enter reviewer payloads/' "$skills/steps/references/runtime-cards.md"
if run_codex_only; then
  echo 'Audit failed to detect credentials allowed into Steps reviewer payloads.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Delete every isolated review root and prompt after the final verdict or abandonment/Retain every isolated review root and prompt forever/' "$skills/steps/references/runtime-cards.md"
if run_codex_only; then
  echo 'Audit failed to detect missing Steps review-payload cleanup.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Plan mode alone in the live repository is insufficient/Plan mode in the live repository is sufficient/' "$skills/steps/references/runtime-cards.md"
if run_codex_only; then
  echo 'Audit failed to detect live-repository Plan mode used as review isolation.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/"defaultMode": "auto"/"defaultMode": "default"/' "$config/settings.json"
if run_audit; then
  echo 'Audit failed to detect Claude permission drift.' >&2
  exit 1
fi
cp "$source_root/settings.json" "$config/settings.json"

if ! run_audit; then
  echo 'Audit fixture was not healthy after all negative tests were restored.' >&2
  exit 1
fi

echo 'Audit fixture tests passed.'
