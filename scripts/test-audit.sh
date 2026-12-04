#!/bin/bash
# Exercise the current system audit against temporary passing and failing setups.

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
agent_config="$fixture/agent-config"
launch_agent="$fixture/installed-agent.plist"

mkdir -p "$config/scripts" "$config/launchd" "$skills/anthony-mac-environment" \
  "$workspace" "$agent_config/rules" "$codex" "$gemini" "$copilot"
cp "$source_root/scripts/audit-ai-system.sh" "$config/scripts/audit-ai-system.sh"
cp "$source_root/INSTRUCTIONS.md" "$config/INSTRUCTIONS.md"
cp "$config/INSTRUCTIONS.md" "$agent_config/rules/INSTRUCTIONS.md"
ln -s INSTRUCTIONS.md "$config/AGENTS.md"
ln -s INSTRUCTIONS.md "$config/CLAUDE.md"
cp "$source_root/launchd/com.anthony.ai-system-audit.plist" \
  "$config/launchd/com.anthony.ai-system-audit.plist"
cp "$config/launchd/com.anthony.ai-system-audit.plist" "$launch_agent"
cp "$source_root/settings.json" "$config/settings.json"
printf '{"permissions":{"defaultMode":"auto","allow":[]},"autoMode":{"soft_deny":[]}}\n' \
  > "$config/settings.json"
printf '{"allow":[]}\n' > "$config/settings.local.json"
chmod 600 "$config/settings.local.json"
printf 'name: Anthony Mac Environment\n' > "$skills/anthony-mac-environment/SKILL.md"
printf 'model = "gpt-6.2-codex"\n' > "$codex/config.toml"
printf '# Projects\n\nShared defaults live in `~/.claude/INSTRUCTIONS.md`.\n' > "$workspace/AGENTS.md"
ln -s "$config/INSTRUCTIONS.md" "$codex/AGENTS.md"
ln -s "$config/INSTRUCTIONS.md" "$gemini/GEMINI.md"
ln -s "$config/INSTRUCTIONS.md" "$copilot/copilot-instructions.md"
ln -s "$skills" "$fixture/global-skills"

make_repo() {
  repo="$1"
  git -C "$repo" init -q
  git -C "$repo" config user.email fixture@example.invalid
  git -C "$repo" config user.name Fixture
  git -C "$repo" remote add origin "https://github.com/lovelaceaml-hub/fixture.git"
  printf 'fixture\n' > "$repo/README.md"
  git -C "$repo" add -A
  git -C "$repo" commit -q -m 'Create audit fixture'
}

printf 'agent-config\n' > "$agent_config/README.md"
make_repo "$config"
make_repo "$skills"
make_repo "$workspace"
make_repo "$agent_config"

run_audit() {
  AI_OS_CONFIG_ROOT="$config" \
  AI_OS_SKILLS_ROOT="$skills" \
  AI_OS_WORKSPACE="$workspace" \
  AI_OS_AGENT_CONFIG="$agent_config" \
  AI_OS_CODEX_HOME="$codex" \
  AI_OS_GEMINI_HOME="$gemini" \
  AI_OS_COPILOT_HOME="$copilot" \
  AI_OS_GLOBAL_SKILLS_ROOT="$fixture/global-skills" \
  AI_OS_LAUNCH_AGENT="$launch_agent" \
  AI_OS_SKIP_REMOTE_CHECKS=1 \
  AI_OS_SKIP_LAUNCHCTL=1 \
  "$config/scripts/audit-ai-system.sh"
}

if ! run_audit > "$fixture/pass.out" 2>&1; then
  cat "$fixture/pass.out" >&2
  echo 'Healthy audit fixture failed.' >&2
  exit 1
fi

unlink "$codex/AGENTS.md"
if run_audit > "$fixture/fail.out" 2>&1; then
  echo 'Audit failed to detect a broken Codex instructions link.' >&2
  exit 1
fi
if ! grep -q 'FAIL  .*links to INSTRUCTIONS.md' "$fixture/fail.out"; then
  cat "$fixture/fail.out" >&2
  echo 'Audit reported a failure for the wrong reason.' >&2
  exit 1
fi
ln -s "$config/INSTRUCTIONS.md" "$codex/AGENTS.md"

cp "$codex/config.toml" "$fixture/config.toml.good"
printf '\n[projects."/Users/anthony/Projects"]\ntrust_level = "trusted"\n' >> "$codex/config.toml"
if run_audit > "$fixture/fail.out" 2>&1; then
  echo 'Audit failed to detect a blanket Codex trust root.' >&2
  exit 1
fi
if ! grep -q 'FAIL  Codex trust list has no blanket parent roots' "$fixture/fail.out"; then
  cat "$fixture/fail.out" >&2
  echo 'Audit reported a failure for the wrong reason.' >&2
  exit 1
fi
cp "$fixture/config.toml.good" "$codex/config.toml"

printf '{"permissions":{"defaultMode":"auto","allow":["Read","*"]},"autoMode":{"soft_deny":[]}}\n' \
  > "$config/settings.json"
if run_audit > "$fixture/fail.out" 2>&1; then
  echo 'Audit failed to detect wildcard Claude permissions.' >&2
  exit 1
fi
if ! grep -q 'FAIL  Claude uses Auto mode' "$fixture/fail.out"; then
  cat "$fixture/fail.out" >&2
  echo 'Audit reported a failure for the wrong reason.' >&2
  exit 1
fi

echo 'Current audit fixture tests passed.'
