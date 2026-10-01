#!/bin/bash
# Read-only health check for Anthony's Claude + Codex operating system.

set -uo pipefail

config_root="${AI_OS_CONFIG_ROOT:-/Users/anthony/.claude}"
skills_root="${AI_OS_SKILLS_ROOT:-$config_root/skills}"
workspace="${AI_OS_WORKSPACE:-/Users/anthony/Projects}"
codex_home="${AI_OS_CODEX_HOME:-/Users/anthony/.codex}"
launch_agent="${AI_OS_LAUNCH_AGENT:-/Users/anthony/Library/LaunchAgents/com.anthony.ai-system-audit.plist}"
global_skills="${AI_OS_GLOBAL_SKILLS_ROOT:-/Users/anthony/.agents/skills}"
gemini_home="${AI_OS_GEMINI_HOME:-/Users/anthony/.gemini}"
expected_codex="$config_root/policy/CODEX-AGENTS.generated.md"
expected_agy="$config_root/policy/AGY-AGENTS.generated.md"
codex_agents="$codex_home/agents"
codex_role_source="${AI_OS_CODEX_ROLE_SOURCE:-/Users/anthony/Projects/codex-workflow/codex-agents}"
codex_claude_review_launcher="$config_root/scripts/run-codex-claude-review.sh"
codex_claude_agent_launcher="$config_root/scripts/run-codex-claude-agent.sh"
failures=0
warnings=0

pass() { printf 'PASS  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }
warn() { printf 'WARN  %s\n' "$1"; warnings=$((warnings + 1)); }
info() { printf 'INFO  %s\n' "$1"; }

# Fresh start, 2026-09-29: Anthony deliberately moved the global instruction
# files to the Trash (policy/*.md, CLAUDE.md, the Codex and Antigravity adapter
# links, ~/AGENTS.md and the installed Codex role files). While the shared
# policy is absent, the checks that read those files are skipped behind one
# INFO line instead of failing every month. They run normally again as soon
# as policy/SHARED-INSTRUCTIONS.md comes back.
policy_present=1
[ -f "$config_root/policy/SHARED-INSTRUCTIONS.md" ] || policy_present=0

contains() {
  file="$1"
  text="$2"
  label="$3"
  if [ -f "$file" ] && grep -Fq -- "$text" "$file"; then
    pass "$label"
  else
    fail "$label"
  fi
}

# contains, for a check that reads a global policy file (see policy_present).
policy_contains() {
  [ "$policy_present" -eq 1 ] || return 0
  contains "$@"
}

# A skill added by the skills installer (`npx skills add`, tracked in
# ~/.agents/.skill-lock.json) keeps its real copy in ~/.agents/skills, and the
# canonical ~/.claude/skills entry links to it; the installer updates it there.
installer_managed_skill() {
  [ -L "$skills_root/$1" ] || return 1
  case "$(readlink "$skills_root/$1")" in
    *".agents/skills/$1") grep -q "\"$1\"" "$global_skills/../.skill-lock.json" 2>/dev/null ;;
    *) return 1 ;;
  esac
}

link_points_to() {
  link="$1"
  target="$2"
  label="$3"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
    pass "$label"
  else
    fail "$label"
  fi
}

toml_table_value() {
  file="$1"
  table="$2"
  key="$3"
  awk -v wanted_table="$table" -v wanted_key="$key" '
    {
      header = $0
      sub(/[[:space:]]*#.*/, "", header)
      if (header ~ /^[[:space:]]*\[/) {
        section = ""
        if (header ~ /^[[:space:]]*\[[^]]+\][[:space:]]*$/) {
          section = header
          gsub(/[[:space:]]/, "", section)
        }
        next
      }
    }
    section == "[" wanted_table "]" {
      line = $0
      sub(/[[:space:]]*#.*/, "", line)
      lhs = line
      sub(/=.*/, "", lhs)
      gsub(/[[:space:]]/, "", lhs)
      if (lhs == wanted_key) {
        sub(/^[^=]*=/, "", line)
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
        print line
        exit
      }
    }
  ' "$file" 2>/dev/null
}

check_toml_table_value() {
  file="$1"
  table="$2"
  key="$3"
  expected="$4"
  label="$5"
  actual="$(toml_table_value "$file" "$table" "$key")"
  if [ "$actual" = "$expected" ]; then
    pass "$label"
  else
    fail "$label"
  fi
}

check_codex_role_contract() {
  role="$1"
  want_model="$2"
  want_effort="$3"
  want_sandbox="$4"
  role_file="$codex_agents/$role.toml"
  if [ ! -f "$role_file" ]; then
    fail "Codex role $role is installed"
    return
  fi
  pass "Codex role $role is installed"
  if grep -Eq "^[[:space:]]*model[[:space:]]*=[[:space:]]*\"$want_model\"" "$role_file"; then
    pass "Codex role $role runs on $want_model"
  else
    fail "Codex role $role runs on $want_model"
  fi
  if grep -Eq "^[[:space:]]*model_reasoning_effort[[:space:]]*=[[:space:]]*\"$want_effort\"" "$role_file"; then
    pass "Codex role $role uses $want_effort effort"
  else
    fail "Codex role $role uses $want_effort effort"
  fi
  if grep -Eq "^[[:space:]]*sandbox_mode[[:space:]]*=[[:space:]]*\"$want_sandbox\"" "$role_file"; then
    pass "Codex role $role uses $want_sandbox sandbox"
  else
    fail "Codex role $role uses $want_sandbox sandbox"
  fi
}

run_codex_orchestration_checks() {
  codex_config="$codex_home/config.toml"
  check_toml_table_value "$codex_config" agents max_concurrent_threads_per_session 100 'Codex spawned-agent ceiling is 100'
  check_toml_table_value "$codex_config" features.multi_agent_v2 max_concurrent_threads_per_session 100 'Codex Multi-Agent V2 compatibility ceiling is 100'
  check_toml_table_value "$codex_config" agents max_depth 2 'Codex nested-agent depth is two'
  contains "$codex_config" 'hide_spawn_agent_metadata = false' 'Codex exposes sub-agent model routing'
  contains "$codex_config" 'tool_namespace = "agents"' 'Codex uses the compatible multi-agent tool namespace'

  if [ "$policy_present" -eq 1 ]; then
    check_codex_role_contract executor_luna gpt-6-luna max workspace-write
    check_codex_role_contract coordinator_terra gpt-6-sol high workspace-write
    check_codex_role_contract capacity_probe_luna gpt-6-luna low read-only
    check_codex_role_contract planner_sol gpt-6-astra max read-only
    check_codex_role_contract reviewer_terra gpt-6-sol high read-only

    for role in executor_luna coordinator_terra capacity_probe_luna planner_sol reviewer_terra; do
      if [ ! -f "$codex_role_source/$role.toml" ]; then
        fail "Canonical Codex role $role is present at $codex_role_source"
      elif [ ! -f "$codex_agents/$role.toml" ]; then
        fail "Installed Codex role $role is available for source comparison"
      elif cmp -s "$codex_role_source/$role.toml" "$codex_agents/$role.toml"; then
        pass "Codex role $role matches its canonical source"
      else
        fail "Installed Codex role $role differs from its canonical source"
      fi
    done
  fi

  if [ -f "$codex_agents/executor_sol.toml" ]; then
    fail 'Codex executor_sol is retired (an active executor_sol.toml is present)'
  else
    pass 'Codex executor_sol is retired'
  fi

  # These checks are intentionally aligned to the current opt-in policy. The
  # older audit corpus asserted automatic fan-out and universal independent
  # review, which is the behavior this incident requires removing.
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Sol is the sole Codex root/controller' 'Codex adapter keeps Sol as sole root'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'stay solo by default' 'Codex stays solo by default'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Fan-out never starts automatically' 'Codex fan-out is opt-in'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Before an explicitly authorized wide resident canary' 'Codex canary is gated by explicit authorization'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'launch a fresh Codex process or task rooted in the named non-sensitive repository' 'Codex canary starts in a fresh non-sensitive root'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Restart or reopen Codex first when role/configuration text changed' 'Codex canary restarts after configuration changes'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'using one coordinator and one probe' 'Codex canary uses one coordinator and one probe'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Do not fan out until that preflight passes' 'Codex fan-out waits for canary proof'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" "At project or full-plan completion, run the plan's declared controller review" 'Codex uses the declared review tier'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'never launch it automatically for every completion' 'Codex does not launch independent review automatically'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'shared five-consecutive-failure correction and retry rule' 'Codex enforces five-failure review retries'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'The `codex-dispatch` exception remains authoritative' 'Codex preserves the dispatch controller'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Keep any requested independent review inside the authorized provider boundary' 'Codex keeps review inside the authorized provider boundary'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'sandbox_permissions: require_escalated' 'Codex Claude review crosses the Keychain boundary explicitly'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'authentication is unknown, not logged out' 'Codex does not misreport sandboxed Claude authentication'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" '/Users/anthony/.claude/scripts/run-codex-claude-agent.sh' 'Codex uses the bounded Claude agent launcher'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'retain its session ID' 'Codex preserves long-running Claude review sessions'
  policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Do not broaden it for implementation' 'Codex keeps Claude implementation in the declared lane'
  contains "$config_root/docs/CREATION-GUIDE.md" '/Users/anthony/.claude/scripts/run-codex-claude-review.sh' 'Creation guide uses the canonical Claude review launcher path'
  contains "$config_root/docs/SETUP-GUIDE.md" '/Users/anthony/.claude/scripts/run-codex-claude-review.sh' 'Setup guide uses the canonical Claude review launcher path'
  contains "$config_root/docs/SETUP-GUIDE.md" '/Users/anthony/.claude/scripts/run-codex-claude-agent.sh' 'Setup guide uses the canonical Claude agent launcher path'

  policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'Handoffs start the next chat' 'Claude handoffs start the next chat'
  policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'only when Anthony or the approved plan explicitly authorizes that work' 'Fable helper dispatch is explicitly authorized'
  policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'Claude stays solo by default' 'Claude stays solo by default'
  policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" '`ultracode` is an explicit opt-in' 'Claude fan-out requires explicit ultracode opt-in'
  policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'At project or full-plan completion, run only the review tier' 'Claude uses the declared review tier'
  policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'Never launch a fresh reviewer automatically' 'Claude review is not automatic'
  policy_contains "$config_root/policy/AGY-ADAPTER.md" 'Fan-out remains opt-in' 'Antigravity fan-out is opt-in'
  policy_contains "$config_root/policy/AGY-ADAPTER.md" "At project or full-plan completion, run the plan's declared controller review" 'Antigravity uses the declared review tier'
  policy_contains "$config_root/policy/AGY-ADAPTER.md" 'using the existing owner-only, history-free isolation and authorized provider boundary' 'Antigravity keeps review inside the authorized boundary'
  policy_contains "$config_root/policy/AGY-ADAPTER.md" 'Do not start a reviewer automatically' 'Antigravity review is not automatic'
  contains "$config_root/docs/CREATION-GUIDE.md" 'add an independent review only when the plan or Anthony requests it' 'Creation guide keeps independent review opt-in'

  contains "$skills_root/steps/SKILL.md" 'use only when Anthony or the approved plan explicitly authorizes a bounded helper' 'Steps helpers require explicit authorization'
  contains "$skills_root/steps/SKILL.md" 'Full fan-out**: opt-in only' 'Steps fan-out is opt-in'
  contains "$skills_root/lane-handoff/SKILL.md" "Run the section's declared review tier once" 'Steps runs one declared review tier'
  contains "$skills_root/lane-handoff/SKILL.md" 'Ask Anthony only after five consecutive unsuccessful results for the same gate' 'Steps enforces five-failure review retries'
  contains "$skills_root/lane-handoff/SKILL.md" 'one chat per handoff, at most five automatic handoffs in a row' 'Steps starts one next chat per handoff with a cap of five'
  contains "$skills_root/lane-handoff/SKILL.md" 'actions, production deploys, and Anthony-only decisions still stop and ask' 'Steps handoff keeps the stop-and-ask gates'
  contains "$skills_root/lane-handoff/SKILL.md" 'Do not auto-archive, call session-management tools' 'Steps does not auto-archive chats'

  contains "$skills_root/finish-and-verify/SKILL.md" "Routine completions use the controller's review once and do not start an independent reviewer automatically" 'Finish-and-verify uses one routine controller review'
  contains "$skills_root/finish-and-verify/SKILL.md" 'five-consecutive-failure correction and retry loop' 'Finish-and-verify enforces five-failure review retries'
  contains "$skills_root/steps/references/routing.md" 'stop and report the failure' 'Routing stops infrastructure retries'
  contains "$skills_root/steps/references/routing.md" 'five consecutive unsuccessful review results' 'Routing enforces five-failure review retries'

  # Keep the isolation and provider-boundary checks in the skill that is loaded
  # only for review work, rather than bloating every Claude prompt with them.
  contains "$skills_root/steps/references/runtime-cards.md" 'history-free isolated review tree containing only the authorized, verdict-sanitized payload' 'Review payload is isolated and verdict-sanitized'
  contains "$skills_root/steps/references/runtime-cards.md" '--safe-mode --strict-mcp-config' 'Review disables project customizations'
  contains "$skills_root/steps/references/runtime-cards.md" '--disable-slash-commands --tools "" --no-session-persistence' 'Review disables model-visible tools'
  contains "$skills_root/steps/references/runtime-cards.md" 'Credentials never cross providers or enter reviewer payloads' 'Review keeps credentials out of payloads'
  contains "$skills_root/steps/references/runtime-cards.md" 'Plan mode alone in the live repository is insufficient' 'Plan mode is not write isolation'
  contains "$skills_root/steps/references/runtime-cards.md" 'Delete every isolated review root and prompt after the final verdict or abandonment' 'Review payloads are deleted after use'
  contains "$skills_root/steps/references/runtime-cards.md" '/Users/anthony/.claude/scripts/run-codex-claude-review.sh' 'Steps uses the fixed Codex Claude review launcher'
  contains "$skills_root/steps/references/runtime-cards.md" 'sandbox_permissions: require_escalated' 'Steps crosses the Keychain boundary for Claude review'
  contains "$skills_root/steps/references/runtime-cards.md" 'Claude implementation is a lane assignment, not a hidden agent call' 'Steps keeps Claude implementation in the declared lane'

  if [ -x "$codex_claude_review_launcher" ]; then
    pass 'Codex Claude review launcher is executable'
  else
    fail 'Codex Claude review launcher is executable'
  fi
  contains "$codex_claude_review_launcher" 'claude_bin="/Users/anthony/.local/bin/claude"' 'Review launcher pins the native Claude executable'
  contains "$codex_claude_review_launcher" "PATH='/usr/bin:/bin:/usr/sbin:/sbin'" 'Review launcher uses only the trusted system PATH'
  contains "$codex_claude_review_launcher" '/private/tmp/codex-claude-review.*' 'Review launcher requires a narrow isolated root'
  contains "$codex_claude_review_launcher" 'shasum -a 256 -c MANIFEST.sha256' 'Review launcher verifies the isolated payload manifest'
  contains "$codex_claude_review_launcher" 'manifest does not enumerate every payload file exactly once' 'Review launcher rejects unlisted payload files'
  contains "$codex_claude_review_launcher" '--safe-mode --strict-mcp-config' 'Review launcher disables Claude customizations'
  contains "$codex_claude_review_launcher" '--disable-slash-commands --tools "" --no-session-persistence' 'Review launcher disables model-visible tools'
  contains "$codex_claude_review_launcher" '--output-format json' 'Review launcher requests structured Claude output'
  contains "$codex_claude_review_launcher" '--json-schema "$review_schema"' 'Review launcher requires schema-constrained output'
  contains "$codex_claude_review_launcher" 'NO_MATERIAL_FINDINGS' 'Review launcher validates an allowed verdict'
  contains "$codex_claude_review_launcher" "(.structured_output.review | type) == \"string\"" 'Review launcher validates review text'
  contains "$codex_claude_review_launcher" "(.structured_output.review | gsub(\"[[:space:]]\"; \"\") | length)" 'Review launcher rejects empty review text'
  contains "$codex_claude_review_launcher" '/private/tmp/codex-claude-review-result.*' 'Review launcher requires a durable owner-only result path'
  contains "$codex_claude_review_launcher" 'Claude review diagnostic:' 'Review launcher preserves failure diagnostics'
  contains "$codex_claude_review_launcher" 'result file appeared before the atomic write' 'Review launcher rechecks the new result path before rename'

  if [ -x "$codex_claude_agent_launcher" ]; then
    pass 'Codex Claude agent launcher is executable'
  else
    fail 'Codex Claude agent launcher is executable'
  fi
  contains "$codex_claude_agent_launcher" 'claude_bin="/Users/anthony/.local/bin/claude"' 'Agent launcher pins the native Claude executable'
  contains "$codex_claude_agent_launcher" "PATH='/usr/bin:/bin:/usr/sbin:/sbin'" 'Agent launcher uses only the trusted system PATH'
  contains "$codex_claude_agent_launcher" '/Users/anthony/Projects/*' 'Agent launcher requires one project root'
  contains "$codex_claude_agent_launcher" '--restricted --safe-mode --strict-mcp-config' 'Agent launcher confines file tools and disables customizations'
  contains "$codex_claude_agent_launcher" '--tools "Read,Glob,Grep"' 'Agent launcher allows only read-only file tools'
  contains "$codex_claude_agent_launcher" '--disallowedTools "Bash,Edit,Write,WebFetch,WebSearch,NotebookEdit"' 'Agent launcher blocks commands, writes, and web access'
  contains "$codex_claude_agent_launcher" 'symlink whose target escapes the approved root' 'Agent launcher rejects symlink escapes'
  contains "$codex_claude_agent_launcher" '--system-prompt "$agent_system_prompt"' 'Agent launcher treats repository instructions as inert'
  contains "$codex_claude_agent_launcher" '--output-format json' 'Agent launcher requests structured Claude output'
  contains "$codex_claude_agent_launcher" "gsub(\"[[:space:]]\"; \"\") | length" 'Agent launcher rejects an empty result'
  contains "$codex_claude_agent_launcher" '/private/tmp/codex-claude-agent-result.*' 'Agent launcher requires a durable owner-only result path'
  contains "$codex_claude_agent_launcher" 'Claude agent diagnostic:' 'Agent launcher preserves failure diagnostics'
  contains "$codex_claude_agent_launcher" 'result file appeared before the atomic write' 'Agent launcher rechecks the new result path before rename'

  forbidden='Automatic Codex fan-out supersedes|selects that topology automatically inside an approved section|automatic fan-out.*no keyword|retry in a fresh thread with a sharpened work order and a new canary'
  if grep -Eiqs -- "$forbidden"       "$config_root/policy/CODEX-ADAPTER.md"       "$config_root/policy/CLAUDE-ADAPTER.md"       "$config_root/policy/AGY-ADAPTER.md"       "$skills_root/steps/SKILL.md"       "$skills_root/lane-handoff/SKILL.md"       "$skills_root/parallel-runner/SKILL.md"       "$skills_root/lane-handoff/CODEX-HANDOFF.md"       "$skills_root/steps/references/routing.md"       "$skills_root/finish-and-verify/SKILL.md"; then
    fail 'Usage guardrails contain no automatic fan-out or retry rule'
  else
    pass 'Usage guardrails contain no automatic fan-out or retry rule'
  fi
}
repo_check() {
  repo="$1"
  label="$2"
  if ! git -C "$repo" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    fail "$label is a Git repository"
    return
  fi
  remote="$(git -C "$repo" remote get-url origin 2>/dev/null || true)"
  case "$remote" in
    *github.com/lovelaceaml-hub/*) pass "$label has the expected private-account remote" ;;
    *) fail "$label remote belongs to lovelaceaml-hub" ;;
  esac
  if [ -n "$(git -C "$repo" status --porcelain 2>/dev/null)" ]; then
    fail "$label has uncommitted work"
  else
    pass "$label working tree is clean"
  fi
  if [ "${AI_OS_SKIP_REMOTE_CHECKS:-0}" != 1 ]; then
    gh_bin="/Users/anthony/.local/bin/gh"
    [ -x "$gh_bin" ] || gh_bin="$(command -v gh 2>/dev/null || true)"
    visibility=""
    repo_slug="${remote##*github.com/}"
    repo_slug="${repo_slug%.git}"
    if [ -n "$gh_bin" ] && [ -n "$repo_slug" ]; then
      visibility="$($gh_bin repo view "$repo_slug" --json visibility --jq .visibility 2>/dev/null || true)"
    fi
    if [ "$visibility" = PRIVATE ]; then
      pass "$label GitHub repository is private"
    elif [ -n "$visibility" ]; then
      fail "$label GitHub repository is private"
    else
      warn "$label GitHub privacy could not be verified online"
    fi
  fi
}

printf 'Anthony AI Operating System audit\n'
printf 'Run: %s\n\n' "$(date '+%Y-%m-%d %H:%M:%S %Z')"

if [ "$policy_present" -eq 0 ]; then
  info 'global policy intentionally absent (fresh start)'
fi

# Since 2026-09-30 one shared file holds the global instructions, and every
# runtime reads it through a link (decisions: docs/DECISIONS-instructions-restart-2026-09-30.md).
shared_instructions="$config_root/INSTRUCTIONS.md"
if [ -f "$shared_instructions" ]; then
  pass 'Shared instructions file exists (INSTRUCTIONS.md)'
  for instructions_link in "$config_root/CLAUDE.md" "$codex_home/AGENTS.md" "$gemini_home/GEMINI.md"; do
    if [ -L "$instructions_link" ] && [ "$(realpath "$instructions_link" 2>/dev/null)" = "$(realpath "$shared_instructions")" ]; then
      pass "$instructions_link links to INSTRUCTIONS.md"
    else
      fail "$instructions_link links to INSTRUCTIONS.md"
    fi
  done
  if LC_ALL=C grep -q $'\xe2\x80\x94\|\xe2\x80\x93' "$shared_instructions"; then
    fail 'INSTRUCTIONS.md contains no em or en dashes'
  else
    pass 'INSTRUCTIONS.md contains no em or en dashes'
  fi
else
  fail 'Shared instructions file exists (INSTRUCTIONS.md)'
fi

if [ "${AI_OS_CODEX_ONLY:-0}" = 1 ]; then
  run_codex_orchestration_checks
  printf '\nSummary: %d failure(s), %d warning(s).\n' "$failures" "$warnings"
  [ "$failures" -eq 0 ] || exit 1
  [ "$warnings" -eq 0 ] || exit 2
  exit 0
fi

policy_contains "$config_root/CLAUDE.md" '@policy/SHARED-INSTRUCTIONS.md' 'Claude imports the shared policy'
policy_contains "$config_root/CLAUDE.md" '@policy/CLAUDE-ADAPTER.md' 'Claude imports only its native adapter'
policy_contains "$config_root/policy/SHARED-INSTRUCTIONS.md" '## Plans, lanes and reviews' 'Shared policy declares agent lanes'
policy_contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'Codex is default writer' 'Shared policy defaults implementation to Codex'
policy_contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'docs/HANDOFF.md' 'Shared policy uses the slim project documentation contract'
contains "$skills_root/lane-handoff/SKILL.md" 'Implemented-by: <runtime/model>' 'Shared policy requires provenance trailers'
contains "$skills_root/steps/SKILL.md" 'routine completions stay controller-only unless the plan or Anthony says otherwise' 'Shared policy keeps routine completion review controller-only'
contains "$skills_root/finish-and-verify/SKILL.md" "inside the work's authorized privacy, data, provider, and permission boundary" 'Shared completion review preserves authorization boundaries'
contains "$skills_root/lane-handoff/SKILL.md" 'Interim commits follow their declared controller, independent, or deferred review tier' 'Shared completion gate preserves interim section commits'
policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'read the closest project `AGENTS.md`' 'Codex reads the repository contract on entry'
policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Delegate disjoint capsules or use `coordinator_terra` only when Anthony explicitly asks' 'Codex routes helpers only when explicitly authorized'
policy_contains "$config_root/policy/CODEX-ADAPTER.md" "native \`/review\`" 'Codex uses native review'
policy_contains "$config_root/policy/CODEX-ADAPTER.md" 'Never interpolate brief text into a shell command or argument' 'Codex adapter defines the safe isolated Opus review bridge'
policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'handoff defaults to the Codex lane' 'Claude hands implementation to Codex by default'
policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'project-scoped `bypassPermissions`' 'Claude adapter records the accepted Desktop permission trade'
policy_contains "$config_root/policy/CLAUDE-ADAPTER.md" 'ADHD `SessionStart` hook remains deferred' 'Claude adapter keeps the ADHD hook deferred'
policy_contains "$config_root/policy/AGY-ADAPTER.md" 'backup implementation runtime' 'Antigravity is explicitly the backup runtime'
contains "$skills_root/project-lifecycle/SKILL.md" '## Keep one per-repository contract' 'Project lifecycle defines the repository contract'
contains "$skills_root/project-lifecycle/SKILL.md" 'contains exactly `@AGENTS.md`' 'Project lifecycle keeps Claude instructions as a thin import'
contains "$skills_root/project-lifecycle/SKILL.md" 'a numbered plan with a `## Build log`' 'Project lifecycle requires plan provenance'
contains "$skills_root/project-lifecycle/SKILL.md" 'Report any exact blocker and leave completion pending' 'Project lifecycle blocks false completion when review is missing'

if [ "$policy_present" -eq 1 ]; then
  if "$config_root/scripts/render-adapters.sh" --check >/dev/null 2>&1; then
    pass 'Generated Codex and Antigravity adapters match their sources'
  else
    fail 'Generated Codex and Antigravity adapters match their sources'
  fi

  link_points_to "$codex_home/AGENTS.md" "$expected_codex" 'Codex global adapter link'
  link_points_to "$workspace/.agents/AGENTS.md" "$expected_codex" 'Workspace adapter link'
  link_points_to "$gemini_home/GEMINI.md" "$expected_agy" 'Antigravity global adapter link'
  # ~/AGENTS.md is on Codex's home-directory walk; a stale real file here once
  # contradicted the PHI-safe backup rule. It must stay a symlink to the
  # generated Codex policy, never a file with its own instructions.
  home_agents="${AI_OS_HOME_AGENTS:-/Users/anthony/AGENTS.md}"
  link_points_to "$home_agents" "$expected_codex" 'Home-directory AGENTS.md is a link to the generated Codex policy'
fi

if /usr/bin/python3 -m json.tool "$config_root/settings.json" >/dev/null 2>&1; then
  pass 'Claude settings JSON is valid'
else
  fail 'Claude settings JSON is valid'
fi
contains "$config_root/settings.json" '"defaultMode": "auto"' 'Claude defaults to Auto mode'
contains "$config_root/settings.json" '"$defaults"' 'Claude Auto mode retains built-in protections'
if grep -Fq 'bypassPermissions' "$config_root/settings.json"; then
  fail 'Claude host settings do not use bypassPermissions'
else
  pass 'Claude host settings do not use bypassPermissions'
fi

local_settings="$config_root/settings.local.json"
if [ -f "$local_settings" ]; then
  if [ "$(stat -f '%Lp' "$local_settings" 2>/dev/null || true)" = 600 ]; then
    pass 'Claude local settings are owner-readable only'
  else
    fail 'Claude local settings are owner-readable only'
  fi
  if grep -Eq 'ZOOM_(ACCOUNT_ID|CLIENT_ID|CLIENT_SECRET)=|Bash\((cp|sqlite3):\*\)|Bash\(launchctl (load|unload|list):\*\)' "$local_settings"; then
    fail 'Claude local settings contain no embedded Zoom credentials or broad legacy allows'
  else
    pass 'Claude local settings contain no embedded Zoom credentials or broad legacy allows'
  fi
fi

run_codex_orchestration_checks

codex_config="$codex_home/config.toml"
# The default model line in config.toml is NOT a reviewed setting and must not
# be asserted. Confirmed by Anthony on 2026-08-06: switching the model in the
# Codex app rewrites config.toml. Observed twice in one night (luna -> sol ->
# gpt-5.3-codex-spark). Pinning an exact value here just fails every time he
# uses the picker normally, which is how a real warning gets ignored.
#
# What is durable is the 100-agent hybrid role contract: each named role carries
# its own model, effort, and sandbox, while the picker does not touch those files.
# The orchestration checks above validate every canonical role's exact model,
# effort, sandbox, source equality, and the retired Sol executor boundary.

# The picker is his to change, but the whole design assumes the GPT-6 family
# (moved from 5.6 on 2026-09-23 at Anthony's request). A drop to an older
# generation is worth saying out loud, as a WARN, not a failure, because it
# is a legitimate thing for him to choose.
codex_default_model="$(grep -E '^[[:space:]]*model[[:space:]]*=' "$codex_config" 2>/dev/null | head -1 | sed 's/.*"\(.*\)".*/\1/')"
case "$codex_default_model" in
  gpt-6-*|gpt-6.[0-9]*-*) pass "Codex default model is in the GPT-6 family ($codex_default_model)" ;;
  '')      warn 'Codex default model could not be read from config.toml' ;;
  *)       warn "Codex default model is $codex_default_model, outside the GPT-6 family the agent roles assume" ;;
esac
for trusted_project in \
  "/Users/anthony/Projects/church-data-backup" \
  "/Users/anthony/Projects/academy-quiz-app" \
  "/Users/anthony/Projects/app-design-system" \
  "/Users/anthony/Projects/watchman" \
  "/Users/anthony/Projects/preaching"; do
  contains "$codex_config" "[projects.\"$trusted_project\"]" "Codex trusts $trusted_project"
done
# Reviewed 2026-08-26: the trust list had drifted to 27 roots, 12 of them dead
# scratchpads and one a blanket "/Users/anthony/Projects". Those were pruned and
# the remaining real project roots approved. Two invariants are now enforced
# separately, because they fail for different reasons and need different fixes:
# no blanket parent root, and no entry pointing at a path that no longer exists.
# Reviewed 2026-09-23: Anthony approved adding ai-usage-dashboard, worship-duty-app,
# mothers-love and the NEW NEW NEW REPORTS repository, and pruning the blanket
# roots and old Codex chat folders again.
# Reviewed 2026-09-30: one-off Codex chat folders pruned again; mothers-love-world/studio,
# the Straight Reports ChatGPT folder and its ChatGPT project approved as live roots.
expected_trust_roots="$(printf '%s\n' \
  "/Users/anthony/Projects/church-data-backup" \
  "/Users/anthony/Projects/academy-quiz-app" \
  "/Users/anthony/Projects/app-design-system" \
  "/Users/anthony/Projects/watchman" \
  "/Users/anthony/Projects/preaching" \
  "/Users/anthony/Projects/personal-flow" \
  "/Users/anthony/Projects/preaching-rooms-s7" \
  "/Users/anthony/Projects/personal-plaud" \
  "/Users/anthony/Projects/codex-workflow" \
  "/Users/anthony/Projects/NEW OPTIMUMEDICINE" \
  "/Users/anthony/.claude" \
  "/Users/anthony/.claude/skills" \
  "/Users/anthony/Projects/ai-usage-dashboard" \
  "/Users/anthony/Projects/worship-duty-app" \
  "/Users/anthony/Projects/mothers-love" \
  "/Users/anthony/Projects/mothers-love-world/studio" \
  "/Users/anthony/Documents/ChatGPT/Straight Reports" \
  "/Users/anthony/.codex/.chatgpt-projects/g-p-6ab5d4a7ab28819189d64c4be4891daa" \
  "/Users/anthony/Projects/NEW OPTIMUMEDICINE/NEW NEW NEW REPORTS" | sort)"
actual_trust_roots="$(grep -E '^\[projects\.\".*\"\]$' "$codex_config" | sed -e 's/^\[projects\.\"//' -e 's/\"\]$//' | sort)"
if [ "$actual_trust_roots" = "$expected_trust_roots" ]; then
  pass 'Codex trust list is exactly the approved project roots'
else
  warn 'Codex trust list has drifted from the approved project roots'
fi

blanket_trust_roots="$(printf '%s\n' "$actual_trust_roots" | grep -c -x -E '/Users/anthony/Projects|/Users/anthony|/|/Users/anthony/Documents' || true)"
if [ "$blanket_trust_roots" -eq 0 ]; then
  pass 'Codex trust list has no blanket parent root'
else
  fail 'Codex trust list has a blanket parent root'
fi

stale_trust_roots=0
while IFS= read -r trust_root; do
  [ -n "$trust_root" ] || continue
  [ -e "$trust_root" ] || stale_trust_roots=$((stale_trust_roots + 1))
done <<EOF
$actual_trust_roots
EOF
if [ "$stale_trust_roots" -eq 0 ]; then
  pass 'Codex trust list has no entries for deleted paths'
else
  warn "Codex trust list has $stale_trust_roots entr(ies) pointing at deleted paths"
fi
contains "$codex_config" '/Users/anthony/.nvm/versions/node/v24.15.0/bin/node' 'Codex Plaud MCP uses the pinned Node runtime'
contains "$codex_config" '@plaud-ai/mcp/dist/index.js' 'Codex Plaud MCP points to the expected server'

asset_cli="/Users/anthony/.local/bin/21st"
asset_auth="/Users/anthony/.config/21st/auth.json"
if [ -x "$asset_cli" ]; then
  pass 'Shared 21st asset-search CLI is installed'
else
  fail 'Shared 21st asset-search CLI is installed'
fi
if [ -f "$asset_auth" ] && [ "$(stat -f '%Lp' "$asset_auth" 2>/dev/null || true)" = 600 ]; then
  pass 'Shared 21st login is present and owner-readable only'
else
  fail 'Shared 21st login is present and owner-readable only'
fi
contains "$skills_root/build-polished-apps/SKILL.md" 'external-asset-system.md' 'Shared polished-app skill loads the external asset system'
contains "$skills_root/build-polished-apps/assets/external-assets/source-catalog.json" '"externalWrites": "explicit-request-only"' 'External asset catalog keeps writes explicit-request-only'
contains "$skills_root/build-polished-apps/SKILL.md" 'complete clickable phone and desktop journey' 'Shared policy requires clickable phone and desktop design evidence'
policy_contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'that link comes before any explanation' 'Shared policy leads local-file actions with a clickable link'
contains "$skills_root/build-polished-apps/SKILL.md" 'fidelity, accessibility, function, and performance gates' 'Shared policy blocks false interface completion'
contains "$skills_root/build-polished-apps/SKILL.md" 'HOSTING-DECISION.md' 'Shared polished-app skill loads the hosting decision contract'
contains "$skills_root/build-polished-apps/SKILL.md" 'performance:verify' 'Shared polished-app skill loads the production performance gate'
contains "$skills_root/build-polished-apps/SKILL.md" 'at least five direct item links' 'Shared polished-app skill requires organized reference choices'

if [ -d "$gemini_home/config/skills" ]; then
  pass 'Antigravity shared skills directory exists'
else
  fail 'Antigravity shared skills directory exists'
fi
for skill in "$skills_root"/*; do
  [ -f "$skill/SKILL.md" ] || continue
  name="$(basename "$skill")"
  link_points_to "$workspace/.agents/skills/$name" "$skill" "Workspace skill link: $name"
  if installer_managed_skill "$name"; then
    pass "Global Codex skill copy is installer-managed: $name"
  else
    link_points_to "$global_skills/$name" "$skill" "Global Codex skill link: $name"
  fi
  if [ -d "$workspace/plaud-workflow/.agents/skills" ]; then
    link_points_to "$workspace/plaud-workflow/.agents/skills/$name" "$skill" "Plaud workspace skill link: $name"
  fi
  link_points_to "$gemini_home/config/skills/$name" "$skill" "Antigravity skill link: $name"
done

# Real directories sitting in a mirrored skills folder are unmanaged copies:
# they drift silently and the claude-skills repo never backs them up.
# Google's own bundled skills live only in the Antigravity folder, so that
# folder is exempt; the Codex-side workspace folders should be pure symlinks.
for mirror in "$workspace/.agents/skills" "$global_skills"; do
  [ -d "$mirror" ] || continue
  for entry in "$mirror"/*; do
    [ -d "$entry" ] || continue
    [ -L "$entry" ] && continue
    installer_managed_skill "$(basename "$entry")" && continue
    warn "Unmanaged skill copy (real directory, not a symlink): $entry"
  done
done

# The review date must exist and be reasonably fresh. (The old check pinned the
# exact July date, which made REFRESHING the docs fail the audit — inverted.)
research_doc="$config_root/docs/RESEARCH-SOURCES.md"
verified_line="$(grep -m1 'Last verified:' "$research_doc" 2>/dev/null || true)"
if [ -z "$verified_line" ]; then
  fail 'Official-source review date is recorded'
else
  pass 'Official-source review date is recorded'
  verified_date="${verified_line#*Last verified: }"
  verified_epoch="$(date -j -f '%B %d, %Y' "$verified_date" '+%s' 2>/dev/null || true)"
  if [ -z "$verified_epoch" ]; then
    warn "Official-source review date could not be parsed: $verified_date"
  elif [ "$(( $(date '+%s') - verified_epoch ))" -gt $((90 * 86400)) ]; then
    warn "Official-source review is older than 90 days ($verified_date)"
  fi
fi
for guide in USER-MANUAL.md SETUP-GUIDE.md CREATION-GUIDE.md QUICK-START.md PROMPT-LIBRARY.md TROUBLESHOOTING.md RESEARCH-SOURCES.md; do
  if [ -s "$config_root/docs/$guide" ]; then
    pass "Documentation exists: $guide"
  else
    fail "Documentation exists: $guide"
  fi
done

source_agent="$config_root/launchd/com.anthony.ai-system-audit.plist"
if [ -f "$launch_agent" ] && cmp -s "$source_agent" "$launch_agent"; then
  pass 'Monthly audit LaunchAgent is installed and current'
else
  fail 'Monthly audit LaunchAgent is installed and current'
fi
if [ "${AI_OS_SKIP_LAUNCHCTL:-0}" != 1 ]; then
  if launchctl print "gui/$(id -u)/com.anthony.ai-system-audit" >/dev/null 2>&1; then
    pass 'Monthly audit LaunchAgent is loaded'
  else
    fail 'Monthly audit LaunchAgent is loaded'
  fi
fi

# Every model named in the routing table must still exist. A routing rule
# pointing at a retired model fails SILENTLY -- the dispatch runs on something
# else, or not at all. This check exists because the steps skill named Gemini
# 3.6 Flash as the balanced Antigravity tier while 3.7 Flash was the live
# model, and it was caught by eye rather than by anything automated.
#
# Process substitution, not a pipe: a piped `while` runs in a subshell and the
# failure/warning counters would be lost.
routing_table="$skills_root/steps/references/routing.md"
routing_check="$config_root/scripts/check-routing-models.py"
if [ ! -f "$routing_table" ]; then
  fail 'Routing table is present'
elif [ ! -f "$routing_check" ]; then
  warn 'Routing model-name check script is missing'
else
  pass 'Routing table is present'
  while IFS="$(printf '\t')" read -r level message; do
    [ -z "$level" ] && continue
    case "$level" in
      pass) pass "$message" ;;
      warn) warn "$message" ;;
      *)    fail "$message" ;;
    esac
  done < <(/usr/bin/python3 "$routing_check" "$routing_table" 2>/dev/null)
fi

repo_check "$config_root" 'claude-config'
repo_check "$skills_root" 'claude-skills'
repo_check "$workspace" 'projects-index'

printf '\nSummary: %d failure(s), %d warning(s).\n' "$failures" "$warnings"
if [ "$failures" -gt 0 ]; then
  exit 1
fi
if [ "$warnings" -gt 0 ]; then
  exit 2
fi
exit 0
