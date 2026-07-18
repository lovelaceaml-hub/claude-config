#!/bin/bash
# Run the read-only audit, store the latest local report, and notify only on failure.

set -uo pipefail

config_root="/Users/anthony/.claude"
report_dir="$config_root/audit-reports"
report="$report_dir/latest.txt"
temporary="$report.tmp"
heartbeat="/Users/anthony/Automation/heartbeats.jsonl"

mkdir -p "$report_dir" "/Users/anthony/Automation/logs"

set +e
"$config_root/scripts/audit-ai-system.sh" > "$temporary" 2>&1
status=$?
set -e
mv "$temporary" "$report"

timestamp="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
if [ "$status" -eq 0 ]; then
  state="ok"
else
  state="attention"
fi
printf '{"timestamp":"%s","job":"ai-system-audit","status":"%s"}\n' "$timestamp" "$state" >> "$heartbeat"

cat "$report"

if [ "$status" -ne 0 ] && command -v osascript >/dev/null 2>&1; then
  osascript -e 'display notification "The Claude + Codex system audit found something to review." with title "AI Operating System"' >/dev/null 2>&1 || true
fi

exit "$status"
