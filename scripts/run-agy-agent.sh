#!/bin/bash
# Hand a bounded task to Gemini through the Antigravity CLI (agy), for Claude Code and Codex.
#
# Usage:
#   run-agy-agent.sh [options] PROJECT_DIR TASK
#   run-agy-agent.sh [options] PROJECT_DIR - < task.txt      (task read from stdin)
#
# Options:
#   --model M            model to pass to agy (default gemini-4-hydrogen-medium)
#   --approved-model M   compatibility alias for --model
#   --mode M             plan (default, read-only guidance) or accept-edits
#   --timeout T          agy print timeout, such as 300s (default 300s)
#   --conversation ID    continue an earlier agy conversation (the project context is not repeated)
#   --raw                print agy's full JSON instead of the trimmed result
#
# Output: one JSON object on stdout: {status, conversation_id, response, duration_seconds, total_tokens}.
# Exit 0 only when agy reports SUCCESS with a non-empty response. Diagnostics go to stderr.
# Prefer passing credentials through the service or program that uses them.

set -euo pipefail
umask 077

agy_bin="/Users/anthony/.local/bin/agy"
jq_bin="/usr/bin/jq"

fail() {
  printf 'agy handoff stopped: %s\n' "$1" >&2
  exit 1
}

model="gemini-4-hydrogen-medium"
mode="plan"
timeout="300s"
conversation=""
raw=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --model|--approved-model) [ "$#" -ge 2 ] || fail '--model needs a value.'; model="$2"; shift 2 ;;
    --mode) [ "$#" -ge 2 ] || fail '--mode needs a value.'; mode="$2"; shift 2 ;;
    --timeout) [ "$#" -ge 2 ] || fail '--timeout needs a value.'; timeout="$2"; shift 2 ;;
    --conversation) [ "$#" -ge 2 ] || fail '--conversation needs an id.'; conversation="$2"; shift 2 ;;
    --raw) raw=1; shift ;;
    -h|--help) sed -n '2,22p' "$0"; exit 0 ;;
    --) shift; break ;;
    -*) [ "$1" = "-" ] && break; fail "unknown option $1." ;;
    *) break ;;
  esac
done

[ "$#" -eq 2 ] || fail 'expected PROJECT_DIR and TASK (or - to read the task from stdin).'
project_dir="$1"
task="$2"
if [ "$task" = "-" ]; then
  task="$(cat)"
fi
[ -n "$(printf '%s' "$task" | tr -d '[:space:]')" ] || fail 'the task is empty.'

case "$mode" in
  plan|accept-edits) ;;
  *) fail 'mode must be plan or accept-edits.' ;;
esac

case "$timeout" in
  *[0-9]s|*[0-9]m) ;;
  *) fail 'timeout must look like 300s or 5m (never 0, which waits forever).' ;;
esac
case "$timeout" in 0s|0m) fail 'timeout must be finite.' ;; esac

if [ -n "$conversation" ]; then
  printf '%s' "$conversation" | grep -Eq '^[0-9a-fA-F-]{8,64}$' || fail 'conversation id looks wrong.'
fi

[ -x "$agy_bin" ] || fail "agy is not installed at $agy_bin."
[ -x "$jq_bin" ] || fail 'jq is unavailable.'
[ -d "$project_dir" ] || fail 'project folder does not exist.'
project_dir="$(cd "$project_dir" && pwd -P)"
# Build the prompt. A new conversation starts by reading the project's own instructions and status.
if [ -z "$conversation" ]; then
  context_list=""
  for rel in CLAUDE.md AGENTS.md docs/HANDOFF.md; do
    if [ -f "$project_dir/$rel" ]; then
      context_list="${context_list}- ${project_dir}/${rel}
"
    fi
  done
  if [ -n "$context_list" ]; then
    context_block="Use these project files for context and follow Anthony’s current direction for this task:
${context_list}"
  else
    context_block="This project has no CLAUDE.md, AGENTS.md or docs/HANDOFF.md; look for a README before starting."
  fi
  if [ "$mode" = "plan" ]; then
    mode_rule="This is a READ-ONLY task: do not create, edit, move or delete any file, and do not run commands that change anything."
  else
    mode_rule="You may edit in ${project_dir} within the assigned scope. Carry any approved Git steps from the task brief."
  fi
  prompt="You are a bounded helper working for Claude Code or Codex on Anthony's Mac. Project folder: ${project_dir}

${context_block}
Helper rules:
- ${mode_rule}
- Follow the assigned scope. If a requested action needs a capability outside this helper mode, tell the lead which action and let it continue through a supported route.
- Prefer the provider secret store or Keychain and follow the owning project's data procedures.
- Prefer focused checks. The lead can pass through Anthony's direct request or plain approval for a specific full suite.
- Use plain language and skip long dashes.
- Say clearly what you checked and what you could not check. If something is uncertain, say it is unverified.

Task:
${task}"
else
  prompt="$task"
fi

out_file="$(mktemp "${TMPDIR:-/private/tmp}/agy-handoff-out.XXXXXX")"
err_file="$(mktemp "${TMPDIR:-/private/tmp}/agy-handoff-err.XXXXXX")"
trap 'rm -f "$out_file" "$err_file"' EXIT HUP INT TERM

agy_args=(--model "$model" --mode "$mode" --print-timeout "$timeout" --output-format json)
[ -n "$conversation" ] && agy_args+=(--conversation "$conversation")

set +e
(cd "$project_dir" && nice -n 19 "$agy_bin" "${agy_args[@]}" -p="$prompt") >"$out_file" 2>"$err_file"
agy_status=$?
set -e

if ! "$jq_bin" -e 'type == "object"' "$out_file" >/dev/null 2>&1; then
  sed -n '1,40p' "$err_file" >&2
  fail "agy returned no JSON (exit $agy_status)."
fi

if [ "$raw" -eq 1 ]; then
  cat "$out_file"
else
  "$jq_bin" '{status, conversation_id, response, error, duration_seconds, total_tokens: .usage.total_tokens} | with_entries(select(.value != null))' "$out_file"
fi

if ! "$jq_bin" -e '.status == "SUCCESS" and ((.response // "") | gsub("[[:space:]]"; "") | length) > 0' "$out_file" >/dev/null; then
  fail "agy did not finish cleanly (status $("$jq_bin" -r '.status // "none"' "$out_file"), exit $agy_status)."
fi
