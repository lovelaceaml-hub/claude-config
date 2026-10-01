#!/bin/bash
# test-fleet-health.sh -- behavior tests for fleet-health.sh, driven entirely
# against fixtures under fixtures/fleet-health/ and a scratch mktemp
# directory. Never touches the live fleet, the real heartbeat file, or the
# real notify channel (every notify call in here is --notify-dry-run against
# a fixture ntfy config, with ORCH_NOTIFY_CONFIG and ORCH_NOTIFY_LOG pointed
# at scratch paths so the real notify-log.txt in the Projects repo is never
# touched).
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
FLEET_HEALTH="$SCRIPT_DIR/fleet-health.sh"
FIXTURES_DIR="$SCRIPT_DIR/fixtures/fleet-health"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT INT TERM

PASS=0
FAIL=0

ok() { PASS=$((PASS + 1)); echo "ok   - $1"; }
bad() { FAIL=$((FAIL + 1)); echo "FAIL - $1"; }

# state_of <status-file> <label> -- prints the state field for one job.
state_of() {
	python3 -c "
import json, sys
with open(sys.argv[1]) as fh:
    doc = json.load(fh)
for j in doc['jobs']:
    if j['label'] == sys.argv[2]:
        print(j['state'])
        break
else:
    print('MISSING-FROM-STATUS')
" "$1" "$2"
}

assert_state() {
	local status_file="$1" label="$2" want="$3" case_name="$4"
	local got
	got=$(state_of "$status_file" "$label")
	if [ "$got" = "$want" ]; then
		ok "$case_name (got $got)"
	else
		bad "$case_name (want $want, got $got)"
	fi
}

# ---------------------------------------------------------------------------
# Group 1: heartbeat evidence, unloaded, and manual -- fixed clock, fixed
# fixture heartbeat timestamps, fully deterministic regardless of wall time.
# ---------------------------------------------------------------------------
HB_MANIFEST="$WORK/manifest-heartbeat.json"
cat >"$HB_MANIFEST" <<JSON
{
  "jobs": [
    {
      "label": "com.fixture.healthy-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-healthy-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.stale-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-stale-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.failed-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-failed-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.format-b-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-format-b"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.format-b-failed-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-format-b-failed"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.attention-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-attention-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.zoneless-attention-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-zoneless-attention-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.family.budget.cloud-backup",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "family-budget-backup"},
      "cadence_minutes": 1440,
      "stale_after_minutes": 1800
    },
    {
      "label": "com.fixture.old-and-failing",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-old-failed-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.missing-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-does-not-exist"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.unloaded",
      "loaded": false,
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-stale-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.manual",
      "evidence": {"kind": "manual", "path": "$FIXTURES_DIR/logs/does-not-exist.log"},
      "stale_after_minutes": null
    }
  ]
}
JSON

HB_STATUS="$WORK/status-hb.json"
HB_PING_STATE="$WORK/ping-hb.json"
bash "$FLEET_HEALTH" --manifest "$HB_MANIFEST" --status-out "$HB_STATUS" \
	--ping-state "$HB_PING_STATE" --no-ping --now "2026-01-01T12:05:00Z" \
	>"$WORK/hb.stdout" 2>"$WORK/hb.stderr"
HB_RC=$?

if [ "$HB_RC" -eq 0 ]; then
	ok "fleet-health.sh exits 0 on the heartbeat fixture manifest"
else
	bad "fleet-health.sh exited $HB_RC on the heartbeat fixture manifest"
fi

assert_state "$HB_STATUS" "com.fixture.healthy-heartbeat" "ok" "healthy heartbeat job"
assert_state "$HB_STATUS" "com.fixture.stale-heartbeat" "stale" "stale heartbeat job"
assert_state "$HB_STATUS" "com.fixture.failed-heartbeat" "failing" "ok:false latest heartbeat is treated as failing (Q2)"
assert_state "$HB_STATUS" "com.fixture.format-b-heartbeat" "ok" "timestamp/status heartbeat shape (ai-system-audit style) parses"
assert_state "$HB_STATUS" "com.fixture.format-b-failed-heartbeat" "failing" "status:failed without an ok key is treated as failing (Q2)"
assert_state "$HB_STATUS" "com.fixture.old-and-failing" "failing" "a heartbeat that is both far outside its staleness window and ok:false reads failing, not stale (Q2 precedence)"
assert_state "$HB_STATUS" "com.fixture.attention-heartbeat" "attention" "ok:true plus status:attention reads as attention with no ping (Q3)"
assert_state "$HB_STATUS" "com.fixture.zoneless-attention-heartbeat" "attention" "zoneless status:attention with no ok key reads as attention (Q3)"
assert_state "$HB_STATUS" "com.family.budget.cloud-backup" "ok" "com.family.budget.cloud-backup reads ok from fresh ok:true heartbeat (Item 4)"
assert_state "$HB_STATUS" "com.fixture.missing-heartbeat" "missing-evidence" "no heartbeat line for this job"
assert_state "$HB_STATUS" "com.fixture.unloaded" "unloaded" "unloaded job never flagged, even pointed at stale evidence"
assert_state "$HB_STATUS" "com.fixture.manual" "ok" "manual evidence kind is always ok"

# ---------------------------------------------------------------------------
# Group 2: log_mtime evidence -- real wall clock, mtimes set with touch -t
# relative to right now, so this is independent of the machine's timezone.
# ---------------------------------------------------------------------------
FIVE_MIN_AGO=$(date -v-5M +%Y%m%d%H%M.%S)
THREE_DAYS_AGO=$(date -v-3d +%Y%m%d%H%M.%S)
touch -t "$FIVE_MIN_AGO" "$FIXTURES_DIR/logs/healthy.log"
touch -t "$THREE_DAYS_AGO" "$FIXTURES_DIR/logs/stale.log"

LOG_MANIFEST="$WORK/manifest-logs.json"
cat >"$LOG_MANIFEST" <<JSON
{
  "jobs": [
    {
      "label": "com.fixture.healthy-log",
      "evidence": {"kind": "log_mtime", "path": "$FIXTURES_DIR/logs/healthy.log"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.stale-log",
      "evidence": {"kind": "log_mtime", "path": "$FIXTURES_DIR/logs/stale.log"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.missing-log",
      "evidence": {"kind": "log_mtime", "path": "$FIXTURES_DIR/logs/does-not-exist.log"},
      "stale_after_minutes": 60
    }
  ]
}
JSON

LOG_STATUS="$WORK/status-logs.json"
LOG_PING_STATE="$WORK/ping-logs.json"
bash "$FLEET_HEALTH" --manifest "$LOG_MANIFEST" --status-out "$LOG_STATUS" \
	--ping-state "$LOG_PING_STATE" --no-ping \
	>"$WORK/logs.stdout" 2>"$WORK/logs.stderr"
LOG_RC=$?

if [ "$LOG_RC" -eq 0 ]; then
	ok "fleet-health.sh exits 0 on the log_mtime fixture manifest"
else
	bad "fleet-health.sh exited $LOG_RC on the log_mtime fixture manifest"
fi

assert_state "$LOG_STATUS" "com.fixture.healthy-log" "ok" "healthy log-mtime job"
assert_state "$LOG_STATUS" "com.fixture.stale-log" "stale" "stale log-mtime job"
assert_state "$LOG_STATUS" "com.fixture.missing-log" "missing-evidence" "missing evidence file (log_mtime)"

# ---------------------------------------------------------------------------
# Group 2b: Plan 2026-09-10-stale-fleet-jobs (Q1 = A) -- a zoneless heartbeat
# time is this Mac's local zone, not UTC. Under TZ=America/Los_Angeles,
# 2026-01-01 12:00:00 is 12:00 PST (20:00 UTC). When now is 20:04 UTC, the
# heartbeat is 4 minutes old and reads ok.
# ---------------------------------------------------------------------------
ZONELESS_MANIFEST="$WORK/manifest-zoneless.json"
cat >"$ZONELESS_MANIFEST" <<JSON
{
  "jobs": [
    {
      "label": "com.fixture.zoneless-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-zoneless-heartbeat"},
      "stale_after_minutes": 30
    }
  ]
}
JSON
ZONELESS_STATUS="$WORK/status-zoneless.json"
TZ=America/Los_Angeles bash "$FLEET_HEALTH" --manifest "$ZONELESS_MANIFEST" --status-out "$ZONELESS_STATUS" \
	--ping-state "$WORK/ping-zoneless.json" --no-ping --now "2026-01-01T20:04:00Z" \
	>"$WORK/zoneless.stdout" 2>"$WORK/zoneless.stderr"
assert_state "$ZONELESS_STATUS" "com.fixture.zoneless-heartbeat" "ok" "local zoneless heartbeat 4 minutes old reads ok under TZ=America/Los_Angeles (Q1=A)"

# ---------------------------------------------------------------------------
# Group 2c: ruling 2 (decisions/2026-09-10T15-45Z-L0-rulings.md) -- the
# launchd_running evidence kind for continuous KeepAlive jobs whose log only
# writes at startup. State comes only from `launchctl list <label>`
# reporting a live PID, via the injectable FLEET_HEALTH_LAUNCHCTL, never
# from a log file's mtime -- each fixture job below points at a log with the
# opposite mtime of what its expected state would suggest, to prove the log
# is genuinely ignored.
# ---------------------------------------------------------------------------
LAUNCHD_STOPPED_MANIFEST="$WORK/manifest-launchd-stopped.json"
cat >"$LAUNCHD_STOPPED_MANIFEST" <<JSON
{
  "jobs": [
    {
      "label": "com.fixture.launchd-stopped-fresh-log",
      "evidence": {"kind": "launchd_running", "path": "$FIXTURES_DIR/logs/healthy.log"}
    }
  ]
}
JSON
LAUNCHD_STOPPED_STATUS="$WORK/status-launchd-stopped.json"
FLEET_HEALTH_LAUNCHCTL="$FIXTURES_DIR/fake-launchctl-stopped" \
	bash "$FLEET_HEALTH" --manifest "$LAUNCHD_STOPPED_MANIFEST" --status-out "$LAUNCHD_STOPPED_STATUS" \
	--ping-state "$WORK/ping-launchd-stopped.json" --no-ping \
	>"$WORK/launchd-stopped.stdout" 2>"$WORK/launchd-stopped.stderr"
assert_state "$LAUNCHD_STOPPED_STATUS" "com.fixture.launchd-stopped-fresh-log" "stale" "launchd_running: stopped job is stale even with a fresh log"

LAUNCHD_RUNNING_MANIFEST="$WORK/manifest-launchd-running.json"
cat >"$LAUNCHD_RUNNING_MANIFEST" <<JSON
{
  "jobs": [
    {
      "label": "com.fixture.launchd-running-quiet-log",
      "evidence": {"kind": "launchd_running", "path": "$FIXTURES_DIR/logs/stale.log"}
    }
  ]
}
JSON
LAUNCHD_RUNNING_STATUS="$WORK/status-launchd-running.json"
FLEET_HEALTH_LAUNCHCTL="$FIXTURES_DIR/fake-launchctl-running" \
	bash "$FLEET_HEALTH" --manifest "$LAUNCHD_RUNNING_MANIFEST" --status-out "$LAUNCHD_RUNNING_STATUS" \
	--ping-state "$WORK/ping-launchd-running.json" --no-ping \
	>"$WORK/launchd-running.stdout" 2>"$WORK/launchd-running.stderr"
assert_state "$LAUNCHD_RUNNING_STATUS" "com.fixture.launchd-running-quiet-log" "ok" "launchd_running: running job is ok even with a quiet log"

# ---------------------------------------------------------------------------
# Group 3: the ping fires once per job per calendar day, and never for an
# unloaded job. Real orchestrator_notify.sh, --notify-dry-run (never reaches
# the real channel -- confirmed in its own source, the dry-run branch returns
# before any curl call), with ORCH_NOTIFY_CONFIG pointed at a fixture config
# and ORCH_NOTIFY_LOG pointed at a scratch file so the real
# Projects/docs/orchestrator-reports/notify-log.txt is never touched.
# ---------------------------------------------------------------------------
NOTIFY_SCRIPT="/Users/anthony/Projects/scripts/orchestrator_notify.sh"
NOTIFY_LOG_SCRATCH="$WORK/notify-log.txt"
PING_MANIFEST="$WORK/manifest-ping.json"
cat >"$PING_MANIFEST" <<JSON
{
  "jobs": [
    {
      "label": "com.fixture.stale-log",
      "evidence": {"kind": "log_mtime", "path": "$FIXTURES_DIR/logs/stale.log"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.unloaded-stale",
      "loaded": false,
      "evidence": {"kind": "log_mtime", "path": "$FIXTURES_DIR/logs/stale.log"},
      "stale_after_minutes": 60
    }
  ]
}
JSON

PING_STATUS="$WORK/status-ping.json"
PING_STATE="$WORK/ping-state.json"

run_ping_check() {
	# bash 3.2 (macOS default) treats "${arr[@]}" on an empty array as an
	# unbound variable under `set -u`. "${arr[@]+"${arr[@]}"}" is the
	# nounset-safe idiom for "expand only if the array is non-empty".
	local now_arg=("$@")
	ORCH_NOTIFY_CONFIG="$FIXTURES_DIR/notify-config.json" ORCH_NOTIFY_LOG="$NOTIFY_LOG_SCRATCH" \
		bash "$FLEET_HEALTH" --manifest "$PING_MANIFEST" --status-out "$PING_STATUS" \
		--ping-state "$PING_STATE" --notify-script "$NOTIFY_SCRIPT" --notify-dry-run \
		"${now_arg[@]+"${now_arg[@]}"}" >"$WORK/ping.stdout" 2>"$WORK/ping.stderr"
}

line_count() {
	[ -f "$1" ] && grep -c . "$1" 2>/dev/null || echo 0
}

if [ -f "$NOTIFY_LOG_SCRATCH" ]; then rm -f "$NOTIFY_LOG_SCRATCH"; fi
run_ping_check
N1=$(line_count "$NOTIFY_LOG_SCRATCH")
if [ "$N1" -eq 1 ]; then
	ok "stale job pings once on the first run of the day ($N1 dry-run notify line)"
else
	bad "expected exactly 1 notify line after the first run, got $N1"
fi

run_ping_check
N2=$(line_count "$NOTIFY_LOG_SCRATCH")
if [ "$N2" -eq 1 ]; then
	ok "ping fires once per job per calendar day (still $N2 notify line after a second same-day run)"
else
	bad "expected still 1 notify line after a same-day repeat run, got $N2"
fi

TOMORROW=$(date -u -v+1d +%Y-%m-%dT12:00:00Z)
run_ping_check --now "$TOMORROW"
N3=$(line_count "$NOTIFY_LOG_SCRATCH")
if [ "$N3" -eq 2 ]; then
	ok "ping fires again on a new calendar day ($N3 notify lines total)"
else
	bad "expected 2 notify lines after a next-day run, got $N3"
fi

if grep -q "com.fixture.unloaded-stale" "$PING_STATE" 2>/dev/null; then
	bad "unloaded job was pinged (found in ping-state file)"
else
	ok "unloaded job is never pinged, even when its evidence is stale"
fi

if grep -q "com.fixture.unloaded-stale" "$NOTIFY_LOG_SCRATCH" 2>/dev/null; then
	bad "unloaded job's label reached the notify script"
else
	ok "unloaded job's label never reached the notify script"
fi

# ---------------------------------------------------------------------------
# Group 3b: ping titles separate failing from stale (Q2), and attention
# jobs never fire a ping (Q3).
# ---------------------------------------------------------------------------
PING_FAIL_MANIFEST="$WORK/manifest-ping-fail.json"
cat >"$PING_FAIL_MANIFEST" <<JSON
{
  "jobs": [
    {
      "label": "com.fixture.failing-heartbeat",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-failed-heartbeat"},
      "stale_after_minutes": 60
    },
    {
      "label": "com.fixture.attention-no-ping",
      "evidence": {"kind": "heartbeat", "path": "$FIXTURES_DIR/heartbeats.jsonl", "job": "fixture-attention-heartbeat"},
      "stale_after_minutes": 60
    }
  ]
}
JSON
PING_FAIL_STATUS="$WORK/status-ping-fail.json"
PING_FAIL_STATE="$WORK/ping-fail-state.json"
NOTIFY_LOG_FAIL="$WORK/notify-log-fail.txt"
rm -f "$NOTIFY_LOG_FAIL"

# The real notify script's dry-run log records only a timestamp, a kind and a
# severity, never the title, so a title assertion cannot be made against it.
# Use a stub that records the exact argument vector it was called with, which
# is what this group is actually asserting on.
ARGV_NOTIFY="$WORK/argv-notify.sh"
cat >"$ARGV_NOTIFY" <<'STUB'
#!/bin/bash
printf '%s\n' "$*" >>"$ORCH_NOTIFY_LOG"
STUB
chmod +x "$ARGV_NOTIFY"

ORCH_NOTIFY_CONFIG="$FIXTURES_DIR/notify-config.json" ORCH_NOTIFY_LOG="$NOTIFY_LOG_FAIL" \
	bash "$FLEET_HEALTH" --manifest "$PING_FAIL_MANIFEST" --status-out "$PING_FAIL_STATUS" \
	--ping-state "$PING_FAIL_STATE" --notify-script "$ARGV_NOTIFY" --notify-dry-run \
	--now "2026-01-01T12:05:00Z" >"$WORK/ping-fail.stdout" 2>"$WORK/ping-fail.stderr"

if grep -q "Fleet: com.fixture.failing-heartbeat failing" "$NOTIFY_LOG_FAIL" 2>/dev/null; then
	ok "failing job pings with exact title 'Fleet: <label> failing' (Q2)"
else
	bad "expected ping with title 'Fleet: com.fixture.failing-heartbeat failing' in notify log"
fi

if grep -q "com.fixture.attention-no-ping" "$NOTIFY_LOG_FAIL" 2>/dev/null; then
	bad "attention job triggered a ping (should have no ping per Q3)"
else
	ok "attention job triggers no ping (Q3)"
fi


# ---------------------------------------------------------------------------
# Group 4: ruling 1 (decisions/2026-09-10T15-45Z-L0-rulings.md) -- a missing
# or unparseable manifest exits nonzero. Every other case (tested above)
# still exits 0, state in the file.
# ---------------------------------------------------------------------------
MISSING_MANIFEST_STATUS="$WORK/status-missing-manifest.json"
bash "$FLEET_HEALTH" --manifest "$WORK/does-not-exist-manifest.json" \
	--status-out "$MISSING_MANIFEST_STATUS" --ping-state "$WORK/ping-missing-manifest.json" --no-ping \
	>"$WORK/missing-manifest.stdout" 2>"$WORK/missing-manifest.stderr"
MISSING_MANIFEST_RC=$?
if [ "$MISSING_MANIFEST_RC" -ne 0 ]; then
	ok "fleet-health.sh exits nonzero when the manifest is missing (got $MISSING_MANIFEST_RC)"
else
	bad "fleet-health.sh exited 0 on a missing manifest"
fi
if [ -f "$MISSING_MANIFEST_STATUS" ]; then
	bad "fleet-health.sh wrote a status file for a missing manifest"
else
	ok "no status file written for a missing manifest"
fi

UNPARSEABLE_MANIFEST="$WORK/manifest-unparseable.json"
printf '{ this is not valid json' >"$UNPARSEABLE_MANIFEST"
UNPARSEABLE_STATUS="$WORK/status-unparseable-manifest.json"
bash "$FLEET_HEALTH" --manifest "$UNPARSEABLE_MANIFEST" --status-out "$UNPARSEABLE_STATUS" \
	--ping-state "$WORK/ping-unparseable-manifest.json" --no-ping \
	>"$WORK/unparseable-manifest.stdout" 2>"$WORK/unparseable-manifest.stderr"
UNPARSEABLE_RC=$?
if [ "$UNPARSEABLE_RC" -ne 0 ]; then
	ok "fleet-health.sh exits nonzero when the manifest is unparseable (got $UNPARSEABLE_RC)"
else
	bad "fleet-health.sh exited 0 on an unparseable manifest"
fi

# ---------------------------------------------------------------------------
# Group 5: daily-brief-collect.sh's ## Fleet block (rulings 1 and 11).
# fleet_block <status-file-or-missing-path> <day> runs the real brief script
# and prints only its "## Fleet" section (header through the blank line
# that ends it), for exact comparison against a literal expected block.
# ---------------------------------------------------------------------------
DAILY_BRIEF="$SCRIPT_DIR/daily-brief-collect.sh"
BRIEF_DAY="2026-01-02"

fleet_block() {
	FLEET_STATUS_FILE="$1" bash "$DAILY_BRIEF" "$BRIEF_DAY" 2>"$WORK/brief.stderr" \
		| awk '/^## Fleet$/{f=1} f{print; if ($0 == "") exit}'
}

# -- absent status file: one line, no byte-identical-when-absent anymore
# (ruling 1 supersedes that earlier requirement; see the Corrections note).
ABSENT_BLOCK=$(fleet_block "$WORK/does-not-exist-fleet-status.json")
EXPECTED_ABSENT_BLOCK="## Fleet
* fleet-health has never run, or its status file is absent."
if [ "$ABSENT_BLOCK" = "$EXPECTED_ABSENT_BLOCK" ]; then
	ok "Fleet block: absent status file prints the one-line exception, exact match"
else
	bad "Fleet block (absent status file) did not match exactly. Got:
$ABSENT_BLOCK"
fi

# -- stale checker: generated_at more than 26 hours old (real wall clock,
# since daily-brief-collect.sh has no --now override; 30 hours ago is safely
# past the 26 hour line without being flaky against the run's own duration).
STALE_CHECKER_STATUS="$WORK/status-stale-checker.json"
STALE_CHECKER_GENERATED_AT=$(date -u -v-30H +%Y-%m-%dT%H:%M:%SZ)
cat >"$STALE_CHECKER_STATUS" <<JSON
{
  "generated_at": "$STALE_CHECKER_GENERATED_AT",
  "jobs": [
    {"label": "com.fixture.brief-ok", "state": "ok", "last_evidence_time": null, "minutes_since": null}
  ]
}
JSON
STALE_CHECKER_BLOCK=$(fleet_block "$STALE_CHECKER_STATUS")
EXPECTED_STALE_CHECKER_BLOCK="## Fleet
* fleet-health has not run since $STALE_CHECKER_GENERATED_AT
* All 1 fleet job ok."
if [ "$STALE_CHECKER_BLOCK" = "$EXPECTED_STALE_CHECKER_BLOCK" ]; then
	ok "Fleet block: stale checker (generated_at over 26h old) prints the checker-silence line, exact match"
else
	bad "Fleet block (stale checker) did not match exactly. Got:
$STALE_CHECKER_BLOCK"
fi

# -- ruling 11 exact-output: all-ok summary line, no per-job noise.
HEALTHY_BRIEF_STATUS="$WORK/status-brief-healthy.json"
FRESH_GENERATED_AT=$(date -u +%Y-%m-%dT%H:%M:%SZ)
cat >"$HEALTHY_BRIEF_STATUS" <<JSON
{
  "generated_at": "$FRESH_GENERATED_AT",
  "jobs": [
    {"label": "com.fixture.brief-ok-1", "state": "ok", "last_evidence_time": null, "minutes_since": null},
    {"label": "com.fixture.brief-ok-2", "state": "ok", "last_evidence_time": null, "minutes_since": null},
    {"label": "com.fixture.brief-unloaded", "state": "unloaded", "last_evidence_time": null, "minutes_since": null}
  ]
}
JSON
HEALTHY_BRIEF_BLOCK=$(fleet_block "$HEALTHY_BRIEF_STATUS")
EXPECTED_HEALTHY_BRIEF_BLOCK="## Fleet
* All 2 fleet jobs ok."
if [ "$HEALTHY_BRIEF_BLOCK" = "$EXPECTED_HEALTHY_BRIEF_BLOCK" ]; then
	ok "Fleet block: all-ok fixture prints exactly one summary line (ruling 11), exact match"
else
	bad "Fleet block (all-ok) did not match exactly. Got:
$HEALTHY_BRIEF_BLOCK"
fi

# -- ruling 11 exact-output: exceptions only, one line per not-ok job.
MIXED_BRIEF_STATUS="$WORK/status-brief-mixed.json"
cat >"$MIXED_BRIEF_STATUS" <<JSON
{
  "generated_at": "$FRESH_GENERATED_AT",
  "jobs": [
    {"label": "com.fixture.brief-ok", "state": "ok", "last_evidence_time": null, "minutes_since": null},
    {"label": "com.fixture.brief-stale", "state": "stale", "last_evidence_time": null, "minutes_since": null},
    {"label": "com.fixture.brief-unloaded", "state": "unloaded", "last_evidence_time": null, "minutes_since": null}
  ]
}
JSON
MIXED_BRIEF_BLOCK=$(fleet_block "$MIXED_BRIEF_STATUS")
EXPECTED_MIXED_BRIEF_BLOCK="## Fleet
* com.fixture.brief-stale: stale"
if [ "$MIXED_BRIEF_BLOCK" = "$EXPECTED_MIXED_BRIEF_BLOCK" ]; then
	ok "Fleet block: mixed-state fixture prints exceptions only (ruling 11), exact match"
else
	bad "Fleet block (mixed state) did not match exactly. Got:
$MIXED_BRIEF_BLOCK"
fi

# -- daily brief with failing and attention states (Q2 and Q3)
FAILING_BRIEF_STATUS="$WORK/status-brief-failing.json"
cat >"$FAILING_BRIEF_STATUS" <<JSON
{
  "generated_at": "$FRESH_GENERATED_AT",
  "jobs": [
    {"label": "com.fixture.brief-ok", "state": "ok", "last_evidence_time": null, "minutes_since": null},
    {"label": "com.fixture.brief-failing", "state": "failing", "last_evidence_time": null, "minutes_since": null},
    {"label": "com.fixture.brief-attention", "state": "attention", "last_evidence_time": null, "minutes_since": null},
    {"label": "com.fixture.brief-unloaded", "state": "unloaded", "last_evidence_time": null, "minutes_since": null}
  ]
}
JSON
FAILING_BRIEF_BLOCK=$(fleet_block "$FAILING_BRIEF_STATUS")
EXPECTED_FAILING_BRIEF_BLOCK="## Fleet
* com.fixture.brief-failing: failing
* com.fixture.brief-attention: attention"
if [ "$FAILING_BRIEF_BLOCK" = "$EXPECTED_FAILING_BRIEF_BLOCK" ]; then
	ok "Fleet block: failing and attention states print as exceptions (Q2 and Q3), exact match"
else
	bad "Fleet block (failing/attention state) did not match exactly. Got:
$FAILING_BRIEF_BLOCK"
fi

# ---------------------------------------------------------------------------
# Group 6: Manifest validation test (critic objection response, item 5)
# Parses scripts/fleet-manifest.json and fails loudly on invalid JSON or any
# missing required key, preventing unnoticed breakage from future edits.
# ---------------------------------------------------------------------------
MANIFEST_FILE="$SCRIPT_DIR/fleet-manifest.json"
MANIFEST_VAL_OUTPUT=$(python3 -c "
import json, sys

path = sys.argv[1]
try:
    with open(path, 'r', encoding='utf-8') as fh:
        doc = json.load(fh)
except Exception as exc:
    print('INVALID_JSON: {}'.format(exc))
    sys.exit(1)

jobs = doc.get('jobs')
if not isinstance(jobs, list) or len(jobs) == 0:
    print('MISSING_JOBS_LIST')
    sys.exit(1)

required_keys = {'label', 'evidence', 'cadence_minutes', 'stale_after_minutes', 'owner_note'}
valid_kinds = {'heartbeat', 'log_mtime', 'launchd_running', 'manual'}
labels = set()

for idx, job in enumerate(jobs):
    if not isinstance(job, dict):
        print('JOB_NOT_DICT at index {}'.format(idx))
        sys.exit(1)
    missing = required_keys - set(job.keys())
    if missing:
        print('JOB_MISSING_KEYS at index {}: {}'.format(idx, sorted(missing)))
        sys.exit(1)
    label = job['label']
    if not isinstance(label, str) or not label.strip():
        print('INVALID_LABEL at index {}'.format(idx))
        sys.exit(1)
    if label in labels:
        print('DUPLICATE_LABEL: {}'.format(label))
        sys.exit(1)
    labels.add(label)
    ev = job['evidence']
    if not isinstance(ev, dict):
        print('INVALID_EVIDENCE_DICT for {}'.format(label))
        sys.exit(1)
    kind = ev.get('kind')
    if kind not in valid_kinds:
        print('INVALID_EVIDENCE_KIND for {}: {}'.format(label, kind))
        sys.exit(1)
    if kind == 'heartbeat':
        if not ev.get('path') or not ev.get('job'):
            print('INCOMPLETE_HEARTBEAT_EVIDENCE for {}'.format(label))
            sys.exit(1)
    elif kind == 'log_mtime':
        if not ev.get('path'):
            print('INCOMPLETE_LOG_MTIME_EVIDENCE for {}'.format(label))
            sys.exit(1)

if 'com.anthony.church-data-backup' not in labels:
    print('MISSING_REQUIRED_ENTRY: com.anthony.church-data-backup')
    sys.exit(1)

print('VALID:{} jobs checked'.format(len(jobs)))
" "$MANIFEST_FILE" 2>&1)
MANIFEST_VAL_RC=$?

if [ "$MANIFEST_VAL_RC" -eq 0 ]; then
	ok "fleet-manifest.json schema validation passed ($MANIFEST_VAL_OUTPUT)"
else
	bad "fleet-manifest.json schema validation failed: $MANIFEST_VAL_OUTPUT"
fi

# ---------------------------------------------------------------------------
# Group 7: run-monthly-audit.sh behavior under MONTHLY_AUDIT_DRY_RUN=1 (Q3)
# Tests that when the audit report contains a Summary: line, ok:true is
# written with status:ok (exit 0) or status:attention (exit != 0), and that
# the harness line keeps its current meaning.
# ---------------------------------------------------------------------------
MONTHLY_AUDIT="$SCRIPT_DIR/run-monthly-audit.sh"
AUDIT_TEST_DIR="$WORK/audit-mock"
mkdir -p "$AUDIT_TEST_DIR/scripts" "$AUDIT_TEST_DIR/audit-reports"

# Mock harness script (always passes)
cat >"$AUDIT_TEST_DIR/scripts/test-audit.sh" <<'SH'
#!/bin/bash
exit 0
SH
chmod +x "$AUDIT_TEST_DIR/scripts/test-audit.sh"

# Case A: audit report contains Summary: and audit exits 1 (attention)
cat >"$AUDIT_TEST_DIR/scripts/audit-ai-system.sh" <<'SH'
#!/bin/bash
echo "Checks found 2 items to review"
echo "Summary: attention required"
exit 1
SH
chmod +x "$AUDIT_TEST_DIR/scripts/audit-ai-system.sh"

AUDIT_OUT_A=$(MONTHLY_AUDIT_DRY_RUN=1 AUDIT_CONFIG_ROOT="$AUDIT_TEST_DIR" \
	AUDIT_REPORT_DIR="$AUDIT_TEST_DIR/audit-reports" \
	bash "$MONTHLY_AUDIT" 2>"$WORK/audit-a.stderr" || true)

HB_LINE_A=$(printf '%s\n' "$AUDIT_OUT_A" | grep '"job":"ai-system-audit"' | head -1)
OK_A=$(python3 -c "import json, sys; d=json.loads(sys.argv[1]); print(d.get('ok'), d.get('status'))" "$HB_LINE_A" 2>/dev/null || echo "parse_error")

if [ "$OK_A" = "True attention" ]; then
	ok "run-monthly-audit writes ok:true and status:attention when Summary: is present and exit!=0 (Q3)"
else
	bad "expected 'True attention', got '$OK_A' from line: $HB_LINE_A"
fi

# Case B: audit report contains Summary: and audit exits 0 (clean ok)
cat >"$AUDIT_TEST_DIR/scripts/audit-ai-system.sh" <<'SH'
#!/bin/bash
echo "All audit checks passed cleanly"
echo "Summary: all ok"
exit 0
SH
chmod +x "$AUDIT_TEST_DIR/scripts/audit-ai-system.sh"

AUDIT_OUT_B=$(MONTHLY_AUDIT_DRY_RUN=1 AUDIT_CONFIG_ROOT="$AUDIT_TEST_DIR" \
	AUDIT_REPORT_DIR="$AUDIT_TEST_DIR/audit-reports" \
	bash "$MONTHLY_AUDIT" 2>"$WORK/audit-b.stderr" || true)

HB_LINE_B=$(printf '%s\n' "$AUDIT_OUT_B" | grep '"job":"ai-system-audit"' | head -1)
OK_B=$(python3 -c "import json, sys; d=json.loads(sys.argv[1]); print(d.get('ok'), d.get('status'))" "$HB_LINE_B" 2>/dev/null || echo "parse_error")

if [ "$OK_B" = "True ok" ]; then
	ok "run-monthly-audit writes ok:true and status:ok when Summary: is present and exit==0 (Q3)"
else
	bad "expected 'True ok', got '$OK_B' from line: $HB_LINE_B"
fi

# Case C: audit aborts before Summary: line (crash / incomplete) -> ok:false
cat >"$AUDIT_TEST_DIR/scripts/audit-ai-system.sh" <<'SH'
#!/bin/bash
echo "Fatal crash before summary"
exit 2
SH
chmod +x "$AUDIT_TEST_DIR/scripts/audit-ai-system.sh"

AUDIT_OUT_C=$(MONTHLY_AUDIT_DRY_RUN=1 AUDIT_CONFIG_ROOT="$AUDIT_TEST_DIR" \
	AUDIT_REPORT_DIR="$AUDIT_TEST_DIR/audit-reports" \
	bash "$MONTHLY_AUDIT" 2>"$WORK/audit-c.stderr" || true)

HB_LINE_C=$(printf '%s\n' "$AUDIT_OUT_C" | grep '"job":"ai-system-audit"' | head -1)
OK_C=$(python3 -c "import json, sys; d=json.loads(sys.argv[1]); print(d.get('ok'))" "$HB_LINE_C" 2>/dev/null || echo "parse_error")

if [ "$OK_C" = "False" ]; then
	ok "run-monthly-audit writes ok:false when Summary: line is missing (Q3)"
else
	bad "expected ok:false when Summary is missing, got '$OK_C' from line: $HB_LINE_C"
fi


# ---------------------------------------------------------------------------
# Result
# ---------------------------------------------------------------------------
echo
echo "test-fleet-health.sh: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
	exit 1
fi
exit 0
