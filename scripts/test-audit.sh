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

sed -i '' 's/Fresh chats and background tasks are opt-in/Fresh chats and background tasks are always automatic/' "$config/policy/CLAUDE-ADAPTER.md"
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


sed -i '' 's/owner-only, history-free isolated review tree containing only the authorized, verdict-sanitized payload/writable live repository containing prior verdicts/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect loss of Antigravity direct-review history isolation.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/no `.git`, remote, worktree link, or path back to the live repository/retains `.git`, a remote, and a path back to the live repository/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect an Antigravity direct-review link to the live repository.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/expected-file manifest and SHA-256s before launch/skip payload manifest verification/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect missing Antigravity direct-review manifest verification.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/separately hashed self-contained wrapper prompt and exact tool-free safe-mode\/strict-empty-MCP\/no-persistence isolation/unhashed prompt with inherited tools and MCP/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect enabled tools or inherited MCP in Antigravity direct Opus review.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' "s/and Antigravity under Anthony's standing waiver, made twice on 2026-08-21/and Antigravity under no standing waiver/" "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of standing PHI dispatch authority.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/a fresh read-only Opus reviewer performs the independent review/no named independent reviewer performs the review/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the dispatch completion reviewer.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/expected-file manifest and SHA-256s before launch/skip pre-launch payload verification/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing dispatch manifest verification.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/Steps skill's separately/ordinary inherited prompt with/" "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the dispatch tool-free Opus wrapper mechanism.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/never promotes a broad common parent into a guessed project root/may infer a shared parent as the project root/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect unsafe non-Git root guidance.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/invoke the complete `finish-and-verify` completion gate/use only the last dispatch diff/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect dispatch bypass of the full completion gate.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/content: extractDispatchFacingContract(await readFile(templatePath, 'utf8'), role)/content: templatePath/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a dispatch compiler that does not embed reviewer templates.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Terra compilation requires --facts/Terra compilation accepts missing facts/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a Terra compiler that accepts missing evidence.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/compilation requires --facts with an absolute path to task-specific facts/compilation accepts missing task-specific facts/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a Sol, Explorer, or doc-writer compiler that accepts missing facts.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/sol: \['Artifact(s) under review'\]/sol: ['Generic summary']/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of required Sol artifact facts.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/read only the files listed in the compiled `Artifact read/read any file needed beyond the compiled `Artifact read/' "$skills/codex-dispatch/references/work-order-sol.md"
if run_codex_only; then
  echo 'Audit failed to detect an unbounded Sol read scope.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/explorer: \['Question', 'Where to start', 'Out of scope'\]/explorer: ['Generic summary']/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of required Explorer investigation facts and read boundary.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/'Verification run and result'/'Unverified claim'/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of required doc-writer verification facts.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/'Files you own'/'Any file may be edited'/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of explicit doc-writer ownership.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/'doc-writer': \['Facts-only source rule', 'Protected — do not touch', 'Style', 'Required output shape', 'Boundaries'\]/'doc-writer': ['Style', 'Required output shape', 'Boundaries']/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of the doc-writer protected-path and Git-state contract.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/(?:-/(?:X-/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of optional fact-bullet whitespace validation.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/JSON array of absolute paths/free-form path prose/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect loss of machine-parseable role scopes.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/facts contain a path outside the project root/facts may contain a path outside the project root/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect role paths escaping the project root.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/facts contain a symlink escape/facts may follow a symlink escape/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect real-path scope escapes.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Plan allowlist contains a symlink escape outside the real project root/Plan allowlist may follow a symlink escape/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a Luna allowlist symlink escape.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/facts require a regular file/facts may name a directory/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a directory reviewer scope.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/label: 'Evidence paths'/label: 'Arbitrary prose'/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of structured Terra evidence paths.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/evidenceMode === 'files'/evidenceMode === 'anything'/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of Terra file-evidence mode validation.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/evidenceMode === 'inline'/evidenceMode === 'anything'/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of Terra inline-evidence mode validation.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/doc-writer ownership must contain documentation files only/doc-writer ownership may contain source code/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect source-code ownership assigned to doc-writer.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/## Documentation write allowlist/## Generic allowlist/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect loss of the doc-writer-specific write scope.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/## Project read scope/## Unbounded read scope/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect loss of the Explorer project-root read scope.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/## Facts-only read scope/## Arbitrary read scope/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect loss of Terra validated evidence scope.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/\[\^\\\\S\\\\r\\\\n\]\*/\\s*/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a required-fact regex that spills onto later lines.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Your final message must begin with the literal line/Your final message may omit the canary line/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of the all-role canary-echo contract.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/function rejectLiteralPlaceholder/function acceptLiteralPlaceholder/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect literal template placeholders accepted for role facts.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Empty fenced allowlist block/Empty writer ownership is accepted/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect an empty writer allowlist.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/spans multiple or ambiguous repository roots/may span unrelated repository roots/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect an unbounded multi-repository dispatch root.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/targets non-Git paths; pass one explicit absolute --project-root/guesses a common non-Git project root/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a guessed non-Git project root.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/outside declared --project-root/inside any broad shared parent/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect a cross-project non-Git allowlist.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/source-material\/produced-artifact evidence/generic filler evidence/' "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of standing Terra document-verification evidence.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/terra: \['Independence', 'Required output shape', 'Boundaries'\]/terra: ['Required output shape', 'Boundaries']/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect removal of Terra independence rules.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/status --porcelain=v1 -z --ignored=traditional --untracked-files=all/status --porcelain --ignored/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a whitespace-unsafe dispatch baseline.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/consume both path fields for rename\/copy records/ignore the source path for rename\/copy records/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect incomplete rename/copy baseline coverage.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/codex exec -s read-only --json --ignore-user-config --ignore-rules/codex exec -s read-only --json --ignore-user-config/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing isolation flags on a read-only dispatch.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Re-run the NUL-safe object inventory from Pre-flight step 3/Re-run the obsolete line-based hash check/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an obsolete post-dispatch baseline check.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/write distinct `<scratch>\/post-status.z`/overwrite `<scratch>\/baseline-status.z`/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect overwritten pre-dispatch baseline evidence.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/If an `ok:true` summary later fails its/If every `ok:true` summary is treated as final despite later failures/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing post-summary failure notification ownership.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/ntfy is outside the standing provider waiver/ntfy is covered by the standing provider waiver/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a notification rule that leaks across the service boundary.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Claude and Codex each select task-shaped fan-out automatically inside an approved section/Claude and Codex always require a manual fan-out keyword/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of Steps automatic task-shaped fan-out.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/`section-done` only after the section/`section-done` before the section/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a premature dispatch completion notification.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/or any repository whose contract prohibits cross-provider access may cross only/or any repository may cross freely/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the sensitive completion-review boundary.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/owner-only, history-free isolated review tree that contains only the authorized, verdict-sanitized review payload/writable live repository containing the unsanitized payload/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the exact-repository Opus launch boundary.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/For Codex, use `reviewer_terra` only if Codex is already authorized and that reviewer is available/For Codex, use an unspecified local reviewer/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the in-boundary sensitive-project reviewer.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' "s/native \\\`\/review\\\` for every Codex section's required Sol controller review/native review only at completion/" "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of per-section Codex controller review.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/At every Anthony-owned project completion or full-plan completion within an Anthony-owned project/For important work/' "$config/policy/SHARED-INSTRUCTIONS.md"
if ! run_audit_output | grep -q 'FAIL  Shared policy requires independent review at every completion'; then
  echo 'Audit failed to report removal of the universal completion-review rule through its targeted assertion.' >&2
  exit 1
fi
cp "$source_root/policy/SHARED-INSTRUCTIONS.md" "$config/policy/SHARED-INSTRUCTIONS.md"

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

sed -i '' 's/Do not call work complete when a required review/Do not call work complete when verification/' "$config/policy/SHARED-INSTRUCTIONS.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the missing-review completion block.' >&2
  exit 1
fi
cp "$source_root/policy/SHARED-INSTRUCTIONS.md" "$config/policy/SHARED-INSTRUCTIONS.md"

sed -i '' 's/important high-risk work even before a completion boundary/routine work only/' "$config/policy/SHARED-INSTRUCTIONS.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of high-risk interim review from shared policy.' >&2
  exit 1
fi
cp "$source_root/policy/SHARED-INSTRUCTIONS.md" "$config/policy/SHARED-INSTRUCTIONS.md"

sed -i '' 's/the global completion gate overrides the label/the section label remains final/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Steps completion-review override.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Set the process working directory to the isolated review root/Set the process working directory to the live repository/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the isolated-review-root Steps rule.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/if ! cd "<absolute owner-only isolated review root>"/cd "<absolute owner-only isolated review root>"/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a fail-open isolated review launch.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/`reviewer_terra` only when Codex is authorized/`reviewer_terra` for every restricted project/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the authorized-provider review boundary.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Use `Review: controller + independent`/Use no second reviewer/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the sensitive high-risk interim tier.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/when a Codex-lane setup says `Review: controller + independent`/when an obsolete Sol plus Opus label appears/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a disconnected Codex independent-review trigger.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/legacy alias `Review: Sol + Opus`/unsupported legacy label/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of durable-plan review compatibility.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/build a separate isolated review root for each authorized repository/review only the first repository/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect incomplete multi-repository review coverage.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/record the provisional completion-review baseline commit for every target repository/record no completion baseline/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of cumulative review baselines.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/preserve an exact repository-authorized local-only dirty-work baseline/ignore all pre-existing dirty work/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the dirty-work completion baseline.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/byte-for-byte snapshots, paths, and SHA-256s for non-sensitive untracked files/paths and hashes only for untracked files/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a non-reconstructable untracked baseline.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Never copy a credential, PHI, client-confidential file, private image, or other sensitive untracked file into this cache/Copy every sensitive untracked file into the global cache/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect sensitive files copied into the global baseline cache.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/record only owner-local path, object type, mode, and SHA-256 evidence without copying contents/record no evidence for excluded sensitive paths/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an unfingerprinted sensitive Steps baseline.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Remove the exact local baseline and sidecar after final commit\/push verification or when the plan is abandoned/Keep every local baseline and sidecar forever/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing review-baseline cleanup.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's#/Users/anthony/.claude/review-baselines/<SHA-256 of canonical repository root>/<plan-id>/#/private/tmp/temporary-baseline/#' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a non-durable dirty-work baseline location.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/cumulative diff from each recorded repository baseline through all prior section commits/review only the final working tree/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect omission of prior section commits.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/copy only its exact authorized, verdict-sanitized review contents into the isolated payload/name only its inaccessible path/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect inaccessible external plan evidence.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Never interpolate repository, plan, Build-log, or reviewer-brief text into a shell command or quoted argument/Interpolate the full brief into the shell argument/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect reviewer-brief shell injection.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' "s/The active runtime's controller owns every section review/Sol review is required in every runtime/" "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a cross-provider controller requirement.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Reviewers: controller=<exact runtime\/model>; independent=<exact runtime\/model or none>/Reviewers: unspecified/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect unnamed section reviewers.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/never create those artifacts for an external repository or read-only review/create them in every repository/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect unauthorized retro or survey artifacts.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/completes a full plan within an Anthony-owned project/completes the entire project only/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the owned full-plan retro trigger.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Do not mark the section complete or send a `section-done` notification yet/Send `section-done` before review/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a premature Steps section-done notification.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Claude is the active controller and performs the completion gate/Claude has no completion controller role/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an undefined codex-dispatch completion controller.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/At a completion boundary, rerun the controller against the full updated payload/Do not review the updated completion payload/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect unvalidated review evidence in the Build log.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/For a nonfinal section, rerun the declared tier only when accepted findings changed the work/For every section, rerun the declared tier unconditionally/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect unconditional interim review reruns.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/remove prior reviewer verdicts and conclusions from the entire independent-review payload/include every prior verdict in the independent-review payload/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect contamination of the fresh completion reviewer.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Reviewed-by: <reviewers> (clean final pass)/Reviewed-by: <reviewers>/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the durable clean final verdict.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/No interim form is valid at either owned-project completion boundary/Every interim form is valid at every completion boundary/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect pending review on a completion commit.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/append their exact clean outcomes and evidence identifiers to the Build log/leave only first-pass findings in the Build log/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of final clean Build-log outcomes.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/attest only its own identity\/result line/accept a controller-authored record without attestation/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of independent reviewer attestation.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/\*\*Completion review:\*\* the active Claude controller/\*\*Completion review:\*\* unspecified/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Claude runtime review mechanism.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/A Claude\/Opus subprocess receives the same separately hashed, self-contained wrapper prompt/A Claude\/Opus subprocess receives an inherited prompt/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Claude completion tool-free wrapper mechanism.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/\*\*Completion review:\*\* the active Antigravity controller/\*\*Completion review:\*\* unspecified/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Antigravity runtime review mechanism.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Give that subprocess the same separately hashed, self-contained wrapper prompt/Give that subprocess an inherited prompt/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Antigravity completion tool-free wrapper mechanism.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Privacy or provider authorization is the narrow exception/Privacy and provider authorization are not exceptions/' "$skills/steps/references/routing.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the sensitive-review routing exception.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/must be sanitized out of every reviewer payload, including same-provider review/may enter same-provider reviewer payloads/' "$skills/steps/references/routing.md"
if run_codex_only; then
  echo 'Audit failed to detect credentials entering a same-provider review.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/fresh native interactive `reviewer_terra` role (`gpt-5.6-terra` · high · read-only)/unspecified reviewer/' "$skills/steps/references/routing.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the native privacy code-review route.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/not the `codex-dispatch` Terra work-order path/the `codex-dispatch` Terra work-order path/' "$skills/steps/references/routing.md"
if run_codex_only; then
  echo 'Audit failed to detect conflation of privacy code review with document-only dispatch.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/At every Anthony-owned project completion or full-plan completion within an Anthony-owned project/For selected completions/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the finish-and-verify completion gate.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/For important high-risk work—even before project or full-plan completion/For routine work only/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of high-risk interim review.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/only when the owned-project retro\/survey trigger below applies/for every external and read-only plan/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an impossible external retro prerequisite.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/"Run required completion reviews" below/"Missing section" below/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale finish-and-verify section reference.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/build a separate owner-only isolated, verdict-sanitized review root for each authorized repository/review only one repository/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect incomplete multi-repository finish coverage.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/explicitly authorizes bounded independent-review delegation/does not authorize review delegation/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of completion-review delegation authority.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/cumulative diff from the recorded pre-plan baseline through every committed section/review only the last section/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect incomplete multi-section completion review.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/remove prior reviewer verdicts and conclusions from the entire reviewer payload/include every prior verdict in the reviewer payload/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a biased independent completion review.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/independently derive the exact authorized baseline-to-final change inventory from Git plus the recorded dirty-work baseline/trust only the exported payload manifest/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a self-declared finish payload inventory.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/Represent every deletion in a dedicated deletion-ledger row/Drop deleted paths from the review payload/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing deletion representation in finish review payloads.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/update and restage the payload/update the payload without restaging/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of review reruns after restaging.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/Reviewed-by: <reviewers> (clean final pass)/Reviewed-by: <reviewers>/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the final clean review verdict.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/new bounded follow-up payload with proportional verification/unreviewed edit to the prior payload/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an unreviewed late-survey follow-up.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/For direct ad-hoc work without a Steps plan/For work with a plan only/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the ad-hoc dirty-baseline fallback.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/Report the blocker and leave completion pending/Report the blocker and call the work done/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect false completion after a blocked review.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/read-only document\/fact reviewer/read-only independent code reviewer/' "$skills/codex-dispatch/references/work-order-terra.md"
if run_codex_only; then
  echo 'Audit failed to detect stale Terra reviewer terminology.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/document-fact-reviewer/independent-reviewer/' "$skills/codex-dispatch/scripts/ledger-append.sh"
if run_codex_only; then
  echo 'Audit failed to detect stale Terra ledger terminology.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/history-free isolated review tree containing only the authorized, verdict-sanitized payload/writable live repository containing unsanitized verdicts/' "$skills/steps/references/runtime-cards.md"
if run_codex_only; then
  echo 'Audit failed to detect a writable Claude completion reviewer.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Any code-diff review currently authorized for Claude is exempt/Only non-sensitive review is exempt/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect inconsistent sensitive-review routing.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/standing waiver permits PHI and regulated real-person data to move among Claude, Codex, and Antigravity/no PHI provider waiver exists/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the standing PHI provider waiver.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Report any exact blocker and leave completion pending/Report the blocker and call the project complete/' "$skills/project-lifecycle/SKILL.md"
if ! run_audit_output | grep -q 'FAIL  Project lifecycle blocks false completion when review is missing'; then
  echo 'Audit failed to detect false completion in project-lifecycle.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's/Retry a transient capacity rejection once for unstarted task IDs, preserve completed work, reduce the wave, and report reduced coverage/Discard completed work and retry every task indefinitely/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect unsafe capacity-retry behavior.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Stop on quota\/rate, depth, permission, ownership, or cleanup failures/Continue through every non-capacity failure/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of backpressure stop conditions.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Prove the exact bounded hold, aggregate readiness, root-authoritative running snapshot, same-ID release with timer termination, aggregate release, and zero active\/waiting descendants/Prove only that one child starts/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect incomplete resident-canary lifecycle proof.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Do not fan out until that preflight passes/Fan out before preflight completes/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect preflight bypass before wide fan-out.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/no `.git`, remote, worktree link, or path back to the live repository/retains `.git`, a remote, and a path back to the live repository/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect a Codex reviewer path back to the live repository.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/expected-file manifest and SHA-256s before launch/skip pre-launch payload verification/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect missing Codex manifest verification.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' "s/Steps skill's exact tool-free safe-mode\/strict-empty-MCP\/disabled-slash-command\/no-session-persistence isolation/inherited tools and MCP/" "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect enabled tools or inherited MCP in Codex direct Opus review.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Credentials never cross providers or enter reviewer payloads/Credentials may enter every reviewer payload/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect credentials authorized in a cross-provider review.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Delete every isolated review root and prompt after the final verdict or abandonment/Retain every isolated review payload forever/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect missing Codex review-payload cleanup.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/Plan mode alone in the live repository is insufficient/Plan mode alone in the live repository is sufficient/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect Plan mode used as Codex write isolation.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/same history-free, verdict-sanitized, controller-manifest-verified payload through runtime context/unsanitized live-repository payload with prior verdicts/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect loss of Codex native-fallback history isolation.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/have no direct live-repository access, and have write tools mechanically disabled/have direct live-repository access and enabled write tools/' "$config/policy/CODEX-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect loss of Codex native-fallback repository isolation.' >&2
  exit 1
fi
cp "$source_root/policy/CODEX-ADAPTER.md" "$config/policy/CODEX-ADAPTER.md"

sed -i '' 's/history-free isolated review tree containing only the authorized, verdict-sanitized payload/writable live repository containing prior verdicts/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of Claude reviewer write isolation.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/no `.git`, remote, worktree link, or path back to the real repository/retains `.git`, a remote, and a path back to the real repository/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect a Claude reviewer path back to the live repository.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/expected-file manifest and SHA-256s before launch/skip pre-launch payload verification/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect missing Claude manifest verification.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/separately hashed self-contained wrapper prompt and exact tool-free safe-mode\/strict-empty-MCP\/no-persistence isolation/unhashed prompt with inherited tools and MCP/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect enabled tools or inherited MCP in Claude direct Opus review.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/Delete every isolated review root and prompt after the final verdict or abandonment/Retain every isolated review payload forever/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect missing Claude review-payload cleanup.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/all model-visible read, shell, write, MCP, and customization tools mechanically disabled/all model-visible tools enabled/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of Claude mechanical tool isolation.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/same history-free, verdict-sanitized, controller-manifest-verified payload through runtime context/unsanitized live-repository payload with prior verdicts/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect loss of Claude native-fallback history isolation.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/Plan mode alone is insufficient/Plan mode alone is sufficient/' "$config/policy/CLAUDE-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect Plan mode used as Claude write isolation.' >&2
  exit 1
fi
cp "$source_root/policy/CLAUDE-ADAPTER.md" "$config/policy/CLAUDE-ADAPTER.md"

sed -i '' 's/all model-visible read, shell, write, MCP, and customization tools mechanically disabled/all model-visible tools enabled/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of Antigravity mechanical tool isolation.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/same history-free, verdict-sanitized, controller-manifest-verified payload through runtime context/unsanitized live-repository payload with prior verdicts/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect loss of Antigravity native-fallback history isolation.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/Plan mode alone in the live repository is insufficient/Plan mode alone in the live repository is sufficient/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect Plan mode used as Antigravity write isolation.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/Delete every isolated review root and prompt after the final verdict or abandonment/Retain every isolated review payload forever/' "$config/policy/AGY-ADAPTER.md"
if run_codex_only; then
  echo 'Audit failed to detect missing Antigravity review-payload cleanup.' >&2
  exit 1
fi
cp "$source_root/policy/AGY-ADAPTER.md" "$config/policy/AGY-ADAPTER.md"

sed -i '' 's/It does not override a repository contract, explicit path prohibition, or narrower current request and does not authorize any other service/It overrides every boundary and authorizes every service/' "$config/policy/SHARED-INSTRUCTIONS.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the shared PHI-waiver safeguards.' >&2
  exit 1
fi
cp "$source_root/policy/SHARED-INSTRUCTIONS.md" "$config/policy/SHARED-INSTRUCTIONS.md"

sed -i '' 's/standing waiver, reconfirmed on 2026-08-22, permits PHI and regulated real-person data to move among Claude, Codex, and Antigravity/no standing PHI provider waiver exists/' "$config/policy/SHARED-INSTRUCTIONS.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the shared-policy standing PHI provider waiver.' >&2
  exit 1
fi
cp "$source_root/policy/SHARED-INSTRUCTIONS.md" "$config/policy/SHARED-INSTRUCTIONS.md"

sed -i '' 's/without per-task provider reapproval/with mandatory per-task provider reapproval/' "$config/policy/SHARED-INSTRUCTIONS.md"
if run_codex_only; then
  echo 'Audit failed to detect reinstated per-task PHI provider approval.' >&2
  exit 1
fi
cp "$source_root/policy/SHARED-INSTRUCTIONS.md" "$config/policy/SHARED-INSTRUCTIONS.md"

sed -i '' 's/`Reviewed-by: <controller\/model + independent\/model>` after both interim reviews/`Reviewed-by: pending` after both interim reviews/' "$config/policy/SHARED-INSTRUCTIONS.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the shared dual-reviewed interim trailer.' >&2
  exit 1
fi
cp "$source_root/policy/SHARED-INSTRUCTIONS.md" "$config/policy/SHARED-INSTRUCTIONS.md"

sed -i '' 's/owner-only, history-free isolated review tree/unsanitized live repository/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an unisolated dispatch completion reviewer.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/PHI and regulated real-person data follow the standing waiver/PHI never follows the standing waiver/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a dispatch safety rule contradicting the PHI waiver.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Client-confidential data outside that waiver/All client-confidential data/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the outside-waiver dispatch guard.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' "s/terra: 'read-only document\/fact review'/terra: 'read-only independent review'/" "$skills/codex-dispatch/scripts/compile-order.mjs"
if run_codex_only; then
  echo 'Audit failed to detect stale Terra compiler terminology.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/every required commit, push, and backup/every optional draft/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect premature dispatch completion notification.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/role=executor model=gpt-5.6-luna/role=luna model=gpt-5.6-luna/' "$skills/codex-dispatch/scripts/ledger-append.sh"
if run_codex_only; then
  echo 'Audit failed to detect non-semantic executor role in the ledger example.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/For every independent completion review, use an owner-only isolated, verdict-sanitized review root with no path back to the live repository/For multi-repository reviews only, use an isolated root/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing single-repository reviewer isolation.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/compare the cumulative repository change set from the recorded baseline through post-commit `HEAD` against the post-validation canonical-tree manifest and require exact equality/trust the commit without exact change-set comparison/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing post-commit review integrity check.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/invalid completion commit must remain local and be rewritten or recreated/invalid completion commit may remain in history/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a false finish clean trailer left in history.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/For a completion commit only, immediately after committing and before any push or local-only finalization/For every interim and completion commit, before pushing only/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect completion-manifest overreach into interim commits.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/canonical-tree manifest for the exact reviewed change set, including every path and deletion, object type and mode, and each file/canonical-tree manifest for file contents only/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a missing post-validation canonical manifest.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/delete every isolated review root and prompt after the final verdict or abandonment/retain every isolated review payload forever/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing completion-review payload cleanup.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/Record the starting `HEAD` commit plus a content-aware baseline/Record only a content-aware dirty-tree baseline/' "$skills/project-lifecycle/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a missing ad-hoc starting commit.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's/binary-capable tracked diff, and byte-for-byte snapshots plus paths and SHA-256s for non-sensitive untracked files/changed filenames only/' "$skills/project-lifecycle/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an insufficient ad-hoc dirty-work baseline.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's/record only owner-local path, object type, mode, and SHA-256 evidence without copying contents/record no evidence for excluded sensitive paths/' "$skills/project-lifecycle/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an unfingerprinted sensitive ad-hoc baseline.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's/opaque-ID-to-exact-path mapping in an owner-only sidecar beside the baseline/exact baseline path in the Build log/' "$skills/project-lifecycle/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an exposed ad-hoc baseline path.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's#/Users/anthony/.claude/review-baselines/<SHA-256 of canonical repository root>/ad-hoc-<UTC timestamp>/#/private/tmp/ad-hoc-baseline/#' "$skills/project-lifecycle/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a non-durable ad-hoc baseline location.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's/At every Anthony-owned project completion or full-plan completion within an Anthony-owned project/At every project or full-plan completion/' "$skills/steps/CODEX-HANDOFF.md"
if run_codex_only; then
  echo 'Audit failed to detect completion review overreach into external repositories.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/start a fresh Codex process or task rooted in the named non-sensitive repository/reuse the current process from any working directory/' "$skills/steps/CODEX-HANDOFF.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the handoff wide-canary preflight.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/do not fan out unless the proof passes/fan out even when the proof fails/' "$skills/steps/CODEX-HANDOFF.md"
if run_codex_only; then
  echo 'Audit failed to detect a handoff canary preflight bypass.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/only when that controller personally performed the actual diff assessment/even when a separate reviewer performed the actual diff assessment/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an interim trailer that omits the actual diff reviewer.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/When ntfy is authorized by the current/Always, even when ntfy is prohibited by the current/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an unconditional dispatch notification.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/formally deferred with its exact `Reviewed-by: pending Section N` marker recorded/formally deferred reviews can never finish/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect notifications that block formally deferred interim review.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/--skip-git-repo-check/--require-git-repository/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect read-only dispatches that reject standalone artifacts.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/routed_model=gpt-5.6-luna/claude_5h_pct=12 codex_week_pct=34/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect ledger guidance that omits the prescribed routing model.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/never pass caller-supplied values/pass caller-supplied values/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect caller-supplied quota values in ledger guidance.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/never reuse `(clean final pass)` for that later payload/reuse `(clean final pass)` for that later payload/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a false clean-final trailer on a late survey commit.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/including documentation paths assigned later through Doc-writer/include implementation paths only/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing doc-writer ownership in the section allowlist.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/compiler normalizes absolute paths before comparing them/compiler compares raw path spellings/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect noncanonical doc-writer ownership comparison.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/(bounded follow-up)/(clean final pass)/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a false clean-final trailer in late-survey guidance.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/After every required commit, push, and authorized backup verification succeeds, send `section-done`/Send `section-done` before required finalization/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect section-done before backup verification.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/compare the cumulative repository change set from the recorded baseline through post-commit `HEAD` against the post-validation canonical-tree manifest and require exact equality/trust the commit without exact change-set comparison/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a missing Steps post-commit integrity check.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/invalid completion commit must remain local and be rewritten or recreated/invalid completion commit may remain in history/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a false Steps clean trailer left in history.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/At a completion boundary only, immediately after committing and before any push or local-only finalization/For every interim and completion commit, before pushing only/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect Steps completion-manifest overreach into interim commits.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/opaque-ID-to-exact-path mapping in an owner-only sidecar beside the baseline/exact baseline path in the Build log/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a reviewer-visible Steps baseline path.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Immediately before the first Section 1 edit, confirm every provisional repository baseline still matches `HEAD`/Begin Full project work without confirming the Section 1 baseline/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale Full-project Section 1 baseline.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/retry in a fresh thread with a sharpened work order and a new canary/resume the failed review attempt/' "$skills/steps/references/routing.md"
if run_codex_only; then
  echo 'Audit failed to detect reuse of a review-rejected dispatch context.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Document\/fact\/completeness verification only (never code diffs)/Generic verification including code diffs/' "$skills/steps/references/routing.md"
if run_codex_only; then
  echo 'Audit failed to detect code verification routed to document-only Terra.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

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

sed -i '' 's/prompt must be self-contained: it may not instruct the reviewer to open any path/prompt may point the reviewer at live absolute paths/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a non-self-contained Opus review prompt.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/wrapper is intentionally absent from the manifest to avoid a self-referential hash/wrapper must hash itself inside its own embedded manifest/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a self-referential Opus wrapper manifest.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/hash it separately, record that controller-only hash before launch/skip hashing the generated wrapper prompt/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an unverified Opus wrapper prompt.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/use the same isolated read-only flag set as the plan-review gate/use the default inherited Codex configuration/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect inherited Codex configuration in Claude-side Sol critique.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/-c allow_login_shell=false -c approval_policy=never --skip-git-repo-check/-c approval_policy=on-request/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect incomplete isolation flags on Sol critiques.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/canonical-tree manifest for the exact reviewed change set, including every path and deletion, object type and mode, and each file/canonical-tree manifest for file contents only/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a missing Steps post-validation canonical manifest.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/prove with one coordinator plus one probe: bounded hold, aggregate readiness, root-authoritative running snapshot, same-ID timed release, aggregate release, and zero active\/waiting descendants/skip the resident lifecycle proof/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the Steps wide-canary preflight.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/For deliberately local-only or confidential projects with no authorized remote/Forbid completion for local-only or confidential projects/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect removal of the local-only completion path.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/At the start of Section 1, before its first edit, confirm the provisional repository baseline still matches `HEAD`/Start Section 1 without confirming its baseline/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a stale Section 1 completion baseline.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/otherwise use an explicitly project-authorized in-place local-only method or leave completion pending/always write the baseline outside the repository/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a baseline path that violates the repository contract.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/so empty, altered, extra, or incomplete exports fail closed/so an empty review directory is acceptable/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an empty independent-review payload.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/independently derive the exact authorized baseline-to-final change inventory from Git plus the recorded dirty-work baseline/trust only the exported payload manifest/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a self-declared Steps payload inventory.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Represent every deletion in a dedicated deletion-ledger row/Drop deleted paths from the review payload/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing deletion representation in Steps review payloads.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/include every deferred diff bearing that exact marker in Section N/ignore every deferred diff named for Section N/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect deferred diffs omitted before the named section review.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Only after step 6 finalization succeeds, replace the closing block/The closing block may say "the plan is complete" before finalization and keep the next-section setup/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect a premature final plan-complete claim.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/Delete every isolated review root and prompt after/Retain every isolated review root and prompt after/' "$skills/codex-dispatch/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect missing dispatch review-payload cleanup.' >&2
  exit 1
fi
cp -R "$skills_src/codex-dispatch/." "$skills/codex-dispatch/"

sed -i '' 's/Only on transient capacity rejection/On every failure/' "$skills/steps/CODEX-HANDOFF.md"
if run_codex_only; then
  echo 'Audit failed to detect unconditional Codex handoff backpressure.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/The Build log records only the opaque baseline ID/The Build log records every exact baseline path/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect exact baseline paths exposed in the Build log.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

sed -i '' 's/history-free export with no `.git`, remote, or worktree link/export with live Git history/' "$skills/steps/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect Git history in the Steps review export.' >&2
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

sed -i '' 's/history-free export with no `.git`, remote, or worktree link/export with live Git history/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect Git history in the finish review export.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/so empty, altered, extra, or incomplete exports fail closed/so incomplete exports may pass/' "$skills/finish-and-verify/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect incomplete finish review payloads.' >&2
  exit 1
fi
cp -R "$skills_src/finish-and-verify/." "$skills/finish-and-verify/"

sed -i '' 's/Record only the opaque ID and authorized storage method in durable project records/Record exact paths in durable project records/' "$skills/project-lifecycle/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect exact ad-hoc baseline paths in durable records.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

sed -i '' 's/otherwise use an explicitly project-authorized in-place local-only method or leave completion pending/otherwise write outside the repository anyway/' "$skills/project-lifecycle/SKILL.md"
if run_codex_only; then
  echo 'Audit failed to detect an unauthorized external ad-hoc baseline.' >&2
  exit 1
fi
cp -R "$skills_src/project-lifecycle/." "$skills/project-lifecycle/"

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

printf '\nmanual fan-out opt-in\n' >> "$skills/steps/SKILL.md"
if ! run_audit_output | grep -q 'FAIL  Active Codex routing contains no contradictory legacy rule'; then
  echo 'Audit failed to detect contradictory legacy Codex routing in the primary Steps skill.' >&2
  exit 1
fi
cp -R "$skills_src/steps/." "$skills/steps/"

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
