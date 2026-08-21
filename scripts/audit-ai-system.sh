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
failures=0
warnings=0

pass() { printf 'PASS  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }
warn() { printf 'WARN  %s\n' "$1"; warnings=$((warnings + 1)); }

contains() {
  file="$1"
  text="$2"
  label="$3"
  if [ -f "$file" ] && grep -Fq "$text" "$file"; then
    pass "$label"
  else
    fail "$label"
  fi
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

  check_codex_role_contract executor_luna gpt-5.6-luna max workspace-write
  check_codex_role_contract coordinator_terra gpt-5.6-terra high workspace-write
  check_codex_role_contract capacity_probe_luna gpt-5.6-luna low read-only
  check_codex_role_contract planner_sol gpt-5.6-sol max read-only
  check_codex_role_contract reviewer_terra gpt-5.6-terra high read-only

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

  if [ -f "$codex_agents/executor_sol.toml" ]; then
    fail 'Codex executor_sol is retired (an active executor_sol.toml is present)'
  else
    pass 'Codex executor_sol is retired'
  fi

  contains "$config_root/policy/CODEX-ADAPTER.md" 'Sol is the sole Codex root/controller' 'Codex adapter keeps Sol as sole root'
  contains "$config_root/policy/CODEX-ADAPTER.md" 'Automatic Codex fan-out supersedes' 'Codex adapter enables automatic task-shaped fan-out'
  contains "$config_root/policy/CODEX-ADAPTER.md" 'Backpressure is `100 → 50 → 24 → 12`' 'Codex adapter defines capacity backpressure'
  contains "$skills_root/steps/SKILL.md" 'Codex is the explicit exception described in its runtime card' 'Steps keeps the Codex automatic-fan-out exception'
  contains "$skills_root/steps/SKILL.md" '**Automatic fan-out:** no keyword or separate opt-in is required' 'Codex runtime card removes manual fan-out opt-in'
  contains "$skills_root/steps/CODEX-HANDOFF.md" 'Codex has no keyword and does not require a separate opt-in' 'Codex Steps companion matches automatic fan-out'
  legacy_scan_missing=0
  for legacy_surface in "$config_root/policy/CODEX-ADAPTER.md" "$skills_root/steps/SKILL.md" "$skills_root/steps/CODEX-HANDOFF.md"; do
    [ -f "$legacy_surface" ] || legacy_scan_missing=1
  done
  if [ "$legacy_scan_missing" -ne 0 ]; then
    fail 'Active Codex routing contains no contradictory legacy rule'
  elif grep -Eiq 'routine work Luna-only|manual fan-out opt-in|recommend it the same way, and let Anthony say yes|same way Codex.s full fan-out' "$config_root/policy/CODEX-ADAPTER.md" "$skills_root/steps/SKILL.md" "$skills_root/steps/CODEX-HANDOFF.md"; then
    fail 'Active Codex routing contains no contradictory legacy rule'
  else
    pass 'Active Codex routing contains no contradictory legacy rule'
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

if [ "${AI_OS_CODEX_ONLY:-0}" = 1 ]; then
  run_codex_orchestration_checks
  printf '\nSummary: %d failure(s), %d warning(s).\n' "$failures" "$warnings"
  [ "$failures" -eq 0 ] || exit 1
  [ "$warnings" -eq 0 ] || exit 2
  exit 0
fi

contains "$config_root/CLAUDE.md" '@policy/SHARED-INSTRUCTIONS.md' 'Claude imports the shared policy'
contains "$config_root/CLAUDE.md" '@policy/CLAUDE-ADAPTER.md' 'Claude imports only its native adapter'
contains "$config_root/policy/SHARED-INSTRUCTIONS.md" '## Agent lanes' 'Shared policy declares agent lanes'
contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'Codex is the default' 'Shared policy defaults implementation to Codex'
contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'docs/HANDOFF.md' 'Shared policy uses the slim project documentation contract'
contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'Implemented-by: <runtime/model>' 'Shared policy requires provenance trailers'
contains "$config_root/policy/CODEX-ADAPTER.md" 'read the closest project `AGENTS.md`' 'Codex reads the repository contract on entry'
contains "$config_root/policy/CODEX-ADAPTER.md" 'tuned `executor_luna` role' 'Codex routes bounded implementation to executor_luna'
contains "$config_root/policy/CODEX-ADAPTER.md" "native \`/review\`" 'Codex uses native review'
contains "$config_root/policy/CODEX-ADAPTER.md" 'claude -p --model opus' 'Codex adapter defines the Opus review bridge'
contains "$config_root/policy/CLAUDE-ADAPTER.md" 'handoff defaults to the Codex lane' 'Claude hands implementation to Codex by default'
contains "$config_root/policy/CLAUDE-ADAPTER.md" 'project-scoped `bypassPermissions`' 'Claude adapter records the accepted Desktop permission trade'
contains "$config_root/policy/CLAUDE-ADAPTER.md" 'ADHD `SessionStart` hook remains deferred' 'Claude adapter keeps the ADHD hook deferred'
contains "$config_root/policy/AGY-ADAPTER.md" 'backup implementation runtime' 'Antigravity is explicitly the backup runtime'
contains "$skills_root/project-lifecycle/SKILL.md" '## Keep one per-repository contract' 'Project lifecycle defines the repository contract'
contains "$skills_root/project-lifecycle/SKILL.md" 'contains exactly `@AGENTS.md`' 'Project lifecycle keeps Claude instructions as a thin import'
contains "$skills_root/project-lifecycle/SKILL.md" 'a numbered plan with a `## Build log`' 'Project lifecycle requires plan provenance'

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

# The picker is his to change, but the whole design assumes the 5.6 family.
# A drop to an older generation is worth saying out loud — as a WARN, not a
# failure, because it is a legitimate thing for him to choose.
codex_default_model="$(grep -E '^[[:space:]]*model[[:space:]]*=' "$codex_config" 2>/dev/null | head -1 | sed 's/.*"\(.*\)".*/\1/')"
case "$codex_default_model" in
  gpt-5.6-*) pass "Codex default model is in the 5.6 family ($codex_default_model)" ;;
  '')        warn 'Codex default model could not be read from config.toml' ;;
  *)         warn "Codex default model is $codex_default_model, outside the 5.6 family the agent roles assume" ;;
esac
for trusted_project in \
  "/Users/anthony/Projects/church-data-backup" \
  "/Users/anthony/Projects/academy-quiz-app" \
  "/Users/anthony/Projects/app-design-system" \
  "/Users/anthony/Projects/watchman" \
  "/Users/anthony/Projects/preaching"; do
  contains "$codex_config" "[projects.\"$trusted_project\"]" "Codex trusts $trusted_project"
done
expected_trust_roots="$(printf '%s\n' \
  "/Users/anthony/Projects/church-data-backup" \
  "/Users/anthony/Projects/academy-quiz-app" \
  "/Users/anthony/Projects/app-design-system" \
  "/Users/anthony/Projects/watchman" \
  "/Users/anthony/Projects/preaching" | sort)"
actual_trust_roots="$(grep -E '^\[projects\.\".*\"\]$' "$codex_config" | sed -e 's/^\[projects\.\"//' -e 's/\"\]$//' | sort)"
if [ "$actual_trust_roots" = "$expected_trust_roots" ]; then
  pass 'Codex trust list is exactly the five approved project roots'
else
  fail 'Codex trust list is exactly the five approved project roots'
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
contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'complete clickable phone/desktop journey' 'Shared policy requires clickable phone and desktop design evidence'
contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'make that link the first thing he sees' 'Shared policy leads local-file actions with a clickable link'
contains "$config_root/policy/SHARED-INSTRUCTIONS.md" 'fidelity, accessibility, function, and performance gates' 'Shared policy blocks false interface completion'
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
  link_points_to "$global_skills/$name" "$skill" "Global Codex skill link: $name"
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
