#!/bin/bash
# Exercise the audit against temporary healthy and deliberately broken fixtures.

set -euo pipefail

source_root="$(cd "$(dirname "$0")/.." && pwd)"

# Anthony deliberately removed the global policy files on 2026-09-29 (fresh
# start). Every fixture below is built from them, so skip until they return.
if [ ! -f "$source_root/policy/SHARED-INSTRUCTIONS.md" ]; then
  echo "SKIP  global policy intentionally absent (fresh start); harness self-test not applicable"
  exit 0
fi

fixture="$(mktemp -d "${TMPDIR:-/tmp}/ai-os-audit-test.XXXXXX")"
trap 'rm -rf "$fixture"' EXIT

config="$fixture/claude"
skills="$fixture/skills"
workspace="$fixture/Projects"
codex="$fixture/codex"
gemini="$fixture/gemini"
launch_agent="$fixture/com.anthony.ai-system-audit.plist"
global_skills="$fixture/global-skills"
canonical_codex_agents="/Users/anthony/Projects/codex-workflow/codex-agents"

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

for required_role in executor_luna coordinator_terra capacity_probe_luna planner_sol reviewer_terra; do
  if [ ! -f "$canonical_codex_agents/$required_role.toml" ]; then
    echo "Missing canonical Codex role: $canonical_codex_agents/$required_role.toml" >&2
    exit 1
  fi
done

mkdir -p "$config" "$skills" "$workspace/.agents/skills" "$workspace/plaud-workflow/.agents/skills" "$codex/agents" "$global_skills" "$gemini/config/skills"
cp -R "$source_root/policy" "$config/policy"
cp -R "$source_root/scripts" "$config/scripts"
cp -R "$source_root/docs" "$config/docs"
cp -R "$source_root/launchd" "$config/launchd"
cp "$source_root/CLAUDE.md" "$config/CLAUDE.md"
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
cp "$canonical_codex_agents/executor_luna.toml" "$codex/agents/executor_luna.toml"
cp "$canonical_codex_agents/coordinator_terra.toml" "$codex/agents/coordinator_terra.toml"
cp "$canonical_codex_agents/capacity_probe_luna.toml" "$codex/agents/capacity_probe_luna.toml"
cp "$canonical_codex_agents/planner_sol.toml" "$codex/agents/planner_sol.toml"
cp "$canonical_codex_agents/reviewer_terra.toml" "$codex/agents/reviewer_terra.toml"

ln -s "$config/policy/CODEX-AGENTS.generated.md" "$codex/AGENTS.md"
ln -s "$config/policy/CODEX-AGENTS.generated.md" "$workspace/.agents/AGENTS.md"
ln -s "$config/policy/AGY-AGENTS.generated.md" "$gemini/GEMINI.md"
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
home_agents="$fixture/AGENTS.md"
ln -s "$config/policy/CODEX-AGENTS.generated.md" "$home_agents"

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
  AI_OS_HOME_AGENTS="$home_agents" \
  AI_OS_CODEX_ROLE_SOURCE="$canonical_codex_agents" \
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
  AI_OS_HOME_AGENTS="$home_agents" \
  AI_OS_CODEX_ROLE_SOURCE="$canonical_codex_agents" \
  AI_OS_SKIP_REMOTE_CHECKS=1 \
  AI_OS_SKIP_LAUNCHCTL=1 \
  "$config/scripts/audit-ai-system.sh" 2>&1 || true
}

run_codex_only() {
  AI_OS_CONFIG_ROOT="$config" \
  AI_OS_SKILLS_ROOT="$skills" \
  AI_OS_CODEX_HOME="$codex" \
  AI_OS_CODEX_ROLE_SOURCE="$canonical_codex_agents" \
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

unlink "$workspace/.agents/AGENTS.md"
if run_audit; then
  echo 'Audit failed to detect a broken adapter link.' >&2
  exit 1
fi
ln -s "$config/policy/CODEX-AGENTS.generated.md" "$workspace/.agents/AGENTS.md"

unlink "$gemini/GEMINI.md"
if run_audit; then
  echo 'Audit failed to detect a broken Antigravity adapter link.' >&2
  exit 1
fi
ln -s "$config/policy/AGY-AGENTS.generated.md" "$gemini/GEMINI.md"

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

unlink "$home_agents"
printf 'stale standalone instructions\n' > "$home_agents"
if run_audit; then
  echo 'Audit failed to detect a stale real file at the home-directory AGENTS.md.' >&2
  exit 1
fi
rm "$home_agents"
ln -s "$config/policy/CODEX-AGENTS.generated.md" "$home_agents"

# The copy also dirties the fixture repo (its own failure), so assert on the
# audit's OUTPUT line, not just its exit code.
cp -R "$source_root/scripts/fixtures/example-skill" "$workspace/.agents/skills/unmanaged-copy"
if ! run_audit_output | grep -q 'Unmanaged skill copy'; then
  echo 'Audit failed to warn about an unmanaged real-directory skill copy.' >&2
  exit 1
fi
rm -rf "$workspace/.agents/skills/unmanaged-copy"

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

sed -i '' 's/model_reasoning_effort = "high"/model_reasoning_effort = "medium"/' "$codex/agents/coordinator_terra.toml"
if run_audit; then
  echo 'Audit failed to detect a coordinator_terra effort-pin change.' >&2
  exit 1
fi
cp "$canonical_codex_agents/coordinator_terra.toml" "$codex/agents/coordinator_terra.toml"

sed -i '' '1s/^/# installed drift\n/' "$codex/agents/executor_luna.toml"
if run_audit; then
  echo 'Audit failed to detect canonical/installed executor_luna drift.' >&2
  exit 1
fi
cp "$canonical_codex_agents/executor_luna.toml" "$codex/agents/executor_luna.toml"

sed -i '' 's/Before an explicitly authorized wide resident canary/Before a selected wide resident canary/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the mandatory wide-canary preflight.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Do not broaden it for implementation/Allow implementation through the agent bridge/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect hidden Claude implementation permission.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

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

sed -i '' 's/launch a fresh Codex process or task rooted in the named non-sensitive repository/reuse the current process from any working directory/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the fresh non-sensitive canary root.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Restart or reopen Codex first when role\/configuration text changed/Keep the existing Codex process after role changes/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale process after canary role changes.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/using one coordinator and one probe/using an unspecified topology/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the coordinator-probe canary topology.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' "s/At project or full-plan completion, run the plan's declared controller review/For selected project completions/" "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the mandatory Codex completion review.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/The `codex-dispatch` exception remains authoritative/The dispatch exception is ignored/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the codex-dispatch completion controller.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Keep any requested independent review inside the authorized provider boundary/Keep any requested independent review across every provider/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of current-task provider authority.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/At project or full-plan completion, run only the review tier/For selected Claude completions/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Claude completion-review mechanism.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/Claude stays solo by default/Claude delegates automatically in every section/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of Claude automatic task-shaped fan-out.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/Handoffs start the next chat/Handoffs wait for a copy-paste only/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale Claude delegation gate inside approved sections.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/`ultracode` is an explicit opt-in/`ultracode` is always active/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Claude approved-section automatic fan-out rule.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/Fan-out never starts automatically/Fan-out starts automatically/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of Codex automatic topology selection.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/stay solo by default/delegate automatically in every section/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale Codex opt-in rule.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Fan-out remains opt-in/Fan-out is always active/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale Antigravity comparison that omits Claude.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' "s/At project or full-plan completion, run the plan's declared controller review/For selected Antigravity completions/" "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Antigravity completion-review mechanism.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/using the existing owner-only, history-free isolation and authorized provider boundary/using no provider boundary/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect Antigravity per-task provider reapproval.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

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

sed -i '' 's/Do not fan out until that preflight passes/Fan out before preflight completes/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect preflight bypass before wide fan-out.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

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

sed -i '' 's/authentication is unknown, not logged out/authentication means logged out/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect sandboxed Claude authentication misreporting.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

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

sed -i '' 's/Never interpolate brief text into a shell command or argument/Interpolate brief text into the shell command/' "$config/policy/CODEX-ADAPTER.md"
if ! run_audit_output | grep -q 'FAIL  Codex adapter defines the safe isolated Opus review bridge'; then
  echo 'Audit failed to detect unsafe reviewer-brief shell interpolation.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' '1s/^/fixture drift\n/' "$config/policy/CODEX-AGENTS.generated.md"
if run_audit; then
  echo 'Audit failed to detect a stale generated Codex adapter.' >&2
  exit 1
fi
"$config/scripts/render-adapters.sh" >/dev/null

sed -i '' '1s/^/fixture drift\n/' "$config/policy/AGY-AGENTS.generated.md"
if run_audit; then
  echo 'Audit failed to detect a stale generated Antigravity adapter.' >&2
  exit 1
fi
"$config/scripts/render-adapters.sh" >/dev/null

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
