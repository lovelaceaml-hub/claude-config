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
launch_agent="$fixture/com.anthony.ai-system-audit.plist"
global_skills="$fixture/global-skills"
canonical_codex_agents="/Users/anthony/Projects/codex-workflow/codex-agents"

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
cp -R "$source_root/skills/steps" "$skills/steps"
cp -R "$source_root/scripts/fixtures/build-polished-apps-skill" "$skills/build-polished-apps"
cp -R "$source_root/skills/project-lifecycle" "$skills/project-lifecycle"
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
ln -s "$skills/example-skill" "$gemini/config/skills/example-skill"
ln -s "$skills/build-polished-apps" "$workspace/.agents/skills/build-polished-apps"
ln -s "$skills/build-polished-apps" "$workspace/plaud-workflow/.agents/skills/build-polished-apps"
ln -s "$skills/build-polished-apps" "$global_skills/build-polished-apps"
ln -s "$skills/build-polished-apps" "$gemini/config/skills/build-polished-apps"
ln -s "$skills/project-lifecycle" "$workspace/.agents/skills/project-lifecycle"
ln -s "$skills/project-lifecycle" "$workspace/plaud-workflow/.agents/skills/project-lifecycle"
ln -s "$skills/project-lifecycle" "$global_skills/project-lifecycle"
ln -s "$skills/project-lifecycle" "$gemini/config/skills/project-lifecycle"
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
ln -s "$skills/example-skill" "$gemini/config/skills/example-skill"
ln -s "$skills/build-polished-apps" "$gemini/config/skills/build-polished-apps"
ln -s "$skills/project-lifecycle" "$gemini/config/skills/project-lifecycle"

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

printf '\nmanual fan-out opt-in\n' >> "$skills/steps/SKILL.md"
if ! run_audit_output | grep -q 'FAIL  Active Codex routing contains no contradictory legacy rule'; then
  echo 'Audit failed to detect contradictory legacy Codex routing in the primary Steps skill.' >&2
  exit 1
fi
cp -R "$source_root/skills/steps/." "$skills/steps/"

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

echo 'Audit fixture tests passed.'
