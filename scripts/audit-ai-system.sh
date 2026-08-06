#!/bin/bash
# Read-only health check for Anthony's Claude + Codex operating system.

set -uo pipefail

config_root="${AI_OS_CONFIG_ROOT:-/Users/anthony/.claude}"
skills_root="${AI_OS_SKILLS_ROOT:-$config_root/skills}"
workspace="${AI_OS_WORKSPACE:-/Users/anthony/Projects}"
codex_home="${AI_OS_CODEX_HOME:-/Users/anthony/.codex}"
launch_agent="${AI_OS_LAUNCH_AGENT:-/Users/anthony/Library/LaunchAgents/com.anthony.ai-system-audit.plist}"
global_skills="${AI_OS_GLOBAL_SKILLS_ROOT:-/Users/anthony/.agents/skills}"
expected_codex="$config_root/policy/CODEX-AGENTS.generated.md"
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

contains "$config_root/CLAUDE.md" '@policy/SHARED-INSTRUCTIONS.md' 'Claude imports the shared policy'
contains "$config_root/CLAUDE.md" '@policy/CLAUDE-ADAPTER.md' 'Claude imports only its native adapter'

if "$config_root/scripts/render-adapters.sh" --check >/dev/null 2>&1; then
  pass 'Generated Codex adapter matches its sources'
else
  fail 'Generated Codex adapter matches its sources'
fi

link_points_to "$codex_home/AGENTS.md" "$expected_codex" 'Codex global adapter link'
link_points_to "$workspace/.agents/AGENTS.md" "$expected_codex" 'Workspace adapter link'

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

codex_config="$codex_home/config.toml"
# Baseline changed from sol to luna on 2026-08-06. Anthony's Selective
# Sol-Luna-Terra workflow (docs/PLAN-selective-sol-luna-terra.md, implemented
# and Terra-reviewed 2026-08-03) makes Luna the primary implementation runtime;
# Sol is a read-only consultant summoned on risk (~/.codex/agents/planner_sol.toml)
# and executor_sol.toml is deliberately disabled. Expecting sol here made the
# audit fight the design it was meant to protect.
contains "$codex_config" 'model = "gpt-5.6-luna"' 'Codex model matches the reviewed baseline'
contains "$codex_config" 'model_reasoning_effort = "max"' 'Codex reasoning effort matches the reviewed baseline'
contains "$codex_config" '[features.multi_agent_v2]' 'Codex Multi-Agent V2 routing configuration is present'
contains "$codex_config" 'hide_spawn_agent_metadata = false' 'Codex exposes sub-agent model routing'
contains "$codex_config" 'tool_namespace = "agents"' 'Codex uses the compatible multi-agent tool namespace'
contains "$codex_config" '[projects."/Users/anthony/Projects"]' 'Codex trusts Anthony Projects'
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

for skill in "$skills_root"/*; do
  [ -f "$skill/SKILL.md" ] || continue
  name="$(basename "$skill")"
  link_points_to "$workspace/.agents/skills/$name" "$skill" "Workspace skill link: $name"
  link_points_to "$global_skills/$name" "$skill" "Global Codex skill link: $name"
  if [ -d "$workspace/plaud-workflow/.agents/skills" ]; then
    link_points_to "$workspace/plaud-workflow/.agents/skills/$name" "$skill" "Plaud workspace skill link: $name"
  fi
done

contains "$config_root/docs/RESEARCH-SOURCES.md" 'Last verified: July 17, 2026' 'Official-source review date is recorded'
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
