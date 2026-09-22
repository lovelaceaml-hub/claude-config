#!/bin/bash
# Run the read-only audit, store the latest local report, run the audit
# harness self-test (scripts/test-audit.sh, decision 10: "the monthly audit
# job also runs test-audit.sh once Lane 2 lands, so the harness cannot rot
# unnoticed again"), and notify only on failure of either.

set -uo pipefail

config_root="${AUDIT_CONFIG_ROOT:-/Users/anthony/.claude}"
report_dir="${AUDIT_REPORT_DIR:-$config_root/audit-reports}"
report="$report_dir/latest.txt"
temporary="$report.tmp"
heartbeat="${AUDIT_HEARTBEAT_FILE:-/Users/anthony/Automation/heartbeats.jsonl}"

# Dry run: --dry-run or MONTHLY_AUDIT_DRY_RUN=1 prints both heartbeat lines
# to stdout instead of appending to $heartbeat, and skips the real
# notification, so this flag alone makes the whole script side effect free
# on /Users/anthony/Automation/ and never fires a real ping.
dry_run=0
for arg in "$@"; do
  if [ "$arg" = "--dry-run" ]; then
    dry_run=1
  fi
done
if [ "${MONTHLY_AUDIT_DRY_RUN:-0}" = "1" ]; then
  dry_run=1
fi

if [ "$dry_run" -eq 1 ]; then
  mkdir -p "$report_dir"
else
  mkdir -p "$report_dir" "/Users/anthony/Automation/logs"
fi

set +e
"$config_root/scripts/audit-ai-system.sh" > "$temporary" 2>&1
status=$?
set -e
mv "$temporary" "$report"

timestamp="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
if grep -q 'Summary:' "$report" 2>/dev/null; then
  ok_bool="true"
  if [ "$status" -eq 0 ]; then
    state="ok"
  else
    state="attention"
  fi
else
  ok_bool="false"
  state="attention"
fi
audit_line="$(printf '{"timestamp":"%s","job":"ai-system-audit","status":"%s","ok":%s}' "$timestamp" "$state" "$ok_bool")"

set +e
bash "$config_root/scripts/test-audit.sh" >/dev/null 2>&1
harness_status=$?
set -e

harness_timestamp="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
if [ "$harness_status" -eq 0 ]; then
  harness_state="ok"
  harness_ok_bool="true"
else
  harness_state="attention"
  harness_ok_bool="false"
fi
harness_line="$(printf '{"timestamp":"%s","job":"ai-system-audit-harness","status":"%s","ok":%s}' "$harness_timestamp" "$harness_state" "$harness_ok_bool")"

if [ "$dry_run" -eq 1 ]; then
  printf '%s\n' "$audit_line"
  printf '%s\n' "$harness_line"
else
  printf '%s\n' "$audit_line" >> "$heartbeat"
  printf '%s\n' "$harness_line" >> "$heartbeat"
fi

cat "$report"

if [ "$status" -ne 0 ] || [ "$harness_status" -ne 0 ]; then
  if [ "$status" -ne 0 ] && [ "$harness_status" -ne 0 ]; then
    notify_message="The Claude + Codex system audit found something to review, and the audit harness self-test also failed."
  elif [ "$status" -ne 0 ]; then
    notify_message="The Claude + Codex system audit found something to review."
  else
    notify_message="The audit harness self-test (scripts/test-audit.sh) failed; the audit itself passed."
  fi
  if [ "$dry_run" -eq 1 ]; then
    printf 'dry-run: would notify: %s\n' "$notify_message"
  elif command -v osascript >/dev/null 2>&1; then
    osascript -e "display notification \"$notify_message\" with title \"AI Operating System\"" >/dev/null 2>&1 || true
  fi
fi

overall_status="$status"
if [ "$harness_status" -ne 0 ] && [ "$status" -eq 0 ]; then
  overall_status="$harness_status"
fi

exit "$overall_status"
