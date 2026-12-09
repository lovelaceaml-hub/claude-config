#!/bin/bash
# Read-only checks for the current shared-instructions and runtime setup.

set -uo pipefail

config_root="${AI_OS_CONFIG_ROOT:-/Users/anthony/.claude}"
skills_root="${AI_OS_SKILLS_ROOT:-$config_root/skills}"
workspace="${AI_OS_WORKSPACE:-/Users/anthony/Projects}"
agent_config="${AI_OS_AGENT_CONFIG:-$workspace/agent-config}"
codex_home="${AI_OS_CODEX_HOME:-/Users/anthony/.codex}"
gemini_home="${AI_OS_GEMINI_HOME:-/Users/anthony/.gemini}"
copilot_home="${AI_OS_COPILOT_HOME:-/Users/anthony/.copilot}"
global_skills="${AI_OS_GLOBAL_SKILLS_ROOT:-/Users/anthony/.agents/skills}"
launch_agent="${AI_OS_LAUNCH_AGENT:-/Users/anthony/Library/LaunchAgents/com.anthony.ai-system-audit.plist}"
failures=0
warnings=0

pass() { printf 'PASS  %s\n' "$1"; }
fail() { printf 'FAIL  %s\n' "$1"; failures=$((failures + 1)); }
warn() { printf 'WARN  %s\n' "$1"; warnings=$((warnings + 1)); }

link_points_to() {
  link="$1"
  target="$2"
  label="$3"
  link_real="$(realpath "$link" 2>/dev/null || true)"
  target_real="$(realpath "$target" 2>/dev/null || true)"
  if [ -L "$link" ] && [ -e "$link" ] && [ -n "$link_real" ] && [ -n "$target_real" ] && [ "$link_real" = "$target_real" ]; then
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
    https://github.com/lovelaceaml-hub/*|git@github.com:lovelaceaml-hub/*) pass "$label has the expected private-account remote" ;;
    *) fail "$label remote belongs to lovelaceaml-hub" ;;
  esac
  status="$(git -C "$repo" status --porcelain 2>/dev/null)" || {
    fail "$label Git status is readable"
    return
  }
  if [ -n "$status" ]; then
    fail "$label has uncommitted work"
  else
    pass "$label working tree is clean"
  fi
  if [ "${AI_OS_SKIP_REMOTE_CHECKS:-0}" != 1 ]; then
    gh_bin="/Users/anthony/.local/bin/gh"
    [ -x "$gh_bin" ] || gh_bin="$(command -v gh 2>/dev/null || true)"
    visibility=""
    repo_slug="${remote#https://github.com/}"
    repo_slug="${repo_slug#git@github.com:}"
    repo_slug="${repo_slug%.git}"
    if [ -n "$gh_bin" ] && [ -n "$repo_slug" ]; then
      visibility="$("$gh_bin" repo view "$repo_slug" --json visibility --jq .visibility 2>/dev/null || true)"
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

instructions="$config_root/INSTRUCTIONS.md"
if [ -s "$instructions" ]; then
  pass 'Shared instructions file exists'
else
  fail 'Shared instructions file exists'
fi

if LC_ALL=C grep -q $'\xe2\x80\x94\|\xe2\x80\x93' "$instructions" 2>/dev/null; then
  fail 'Shared instructions avoid long dashes'
else
  pass 'Shared instructions avoid long dashes'
fi

for instructions_link in \
  "$config_root/AGENTS.md" \
  "$config_root/CLAUDE.md" \
  "$codex_home/AGENTS.md" \
  "$gemini_home/GEMINI.md" \
  "$copilot_home/copilot-instructions.md"; do
  link_points_to "$instructions_link" "$instructions" "$instructions_link links to INSTRUCTIONS.md"
done

link_points_to "$global_skills" "$skills_root" 'Global skills path links to the canonical skills folder'
if [ -s "$skills_root/anthony-mac-environment/SKILL.md" ]; then
  pass 'Active Mac environment skill exists'
else
  fail 'Active Mac environment skill exists'
fi

if /usr/bin/python3 -m json.tool "$config_root/settings.json" >/dev/null 2>&1; then
  pass 'Claude settings JSON is valid'
else
  fail 'Claude settings JSON is valid'
fi
if python3 - "$config_root/settings.json" <<'PY'
import json
import sys

with open(sys.argv[1], encoding="utf-8") as source:
    settings = json.load(source)
if settings.get("permissions", {}).get("defaultMode") != "auto":
    raise SystemExit(1)
if "*" in settings.get("permissions", {}).get("allow", []):
    raise SystemExit(1)
if settings.get("autoMode", {}).get("soft_deny") != []:
    raise SystemExit(1)
PY
then
  pass 'Claude uses Auto mode with no soft-denied rules or wildcard permissions'
else
  fail 'Claude uses Auto mode with no soft-denied rules or wildcard permissions'
fi

local_settings="$config_root/settings.local.json"
if [ -f "$local_settings" ]; then
  # GNU stat first: BSD stat rejects -c with no output; GNU stat -f would print file-system details instead.
  if [ "$(stat -c '%a' "$local_settings" 2>/dev/null || stat -f '%Lp' "$local_settings" 2>/dev/null || true)" = 600 ]; then
    pass 'Claude local settings are owner-readable only'
  else
    fail 'Claude local settings are owner-readable only'
  fi
  if grep -Eq 'ZOOM_(ACCOUNT_ID|CLIENT_ID|CLIENT_SECRET)=|Bash\((cp|sqlite3):\*\)|Bash\(launchctl (load|unload|list):\*\)' "$local_settings"; then
    fail 'Claude local settings contain no embedded credentials or broad legacy allows'
  else
    pass 'Claude local settings contain no embedded credentials or broad legacy allows'
  fi
fi

codex_config="$codex_home/config.toml"
if python3 - "$codex_config" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as source:
    tomllib.load(source)
PY
then
  pass 'Codex configuration TOML is valid'
else
  fail 'Codex configuration TOML is valid'
fi

if python3 - "$codex_config" <<'PY'
import sys
import tomllib

with open(sys.argv[1], "rb") as source:
    config = tomllib.load(source)
roots = config.get("projects", {})
blanket = {"/", "/Users/anthony", "/Users/anthony/Projects", "/Users/anthony/Documents"}
raise SystemExit(1 if blanket.intersection(roots) else 0)
PY
then
  pass 'Codex trust list has no blanket parent roots'
else
  fail 'Codex trust list has no blanket parent roots'
fi

if python3 - "$codex_config" <<'PY'
import pathlib
import sys
import tomllib

with open(sys.argv[1], "rb") as source:
    config = tomllib.load(source)
missing = [root for root in config.get("projects", {}) if not pathlib.Path(root).exists()]
if missing:
    print(f"Codex trust list has {len(missing)} path(s) that no longer exist")
    raise SystemExit(1)
PY
then
  pass 'Codex trust list contains only existing paths'
else
  fail 'Codex trust list contains only existing paths'
fi

if [ -f "$workspace/AGENTS.md" ] && grep -Fq '~/.claude/INSTRUCTIONS.md' "$workspace/AGENTS.md"; then
  pass 'Projects index points to the shared instructions'
else
  fail 'Projects index points to the shared instructions'
fi
if cmp -s "$instructions" "$agent_config/rules/INSTRUCTIONS.md"; then
  pass 'agent-config instruction copy matches the shared source'
else
  fail 'agent-config instruction copy matches the shared source'
fi

source_agent="$config_root/launchd/com.anthony.ai-system-audit.plist"
if [ -f "$source_agent" ] && cmp -s "$source_agent" "$launch_agent"; then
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
repo_check "$agent_config" 'agent-config'

printf '\nSummary: %d failure(s), %d warning(s).\n' "$failures" "$warnings"
if [ "$failures" -gt 0 ]; then
  exit 1
fi
if [ "$warnings" -gt 0 ]; then
  exit 2
fi
exit 0
