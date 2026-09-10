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
assert_state "$HB_STATUS" "com.fixture.failed-heartbeat" "stale" "ok:false latest heartbeat is treated as not ok"
assert_state "$HB_STATUS" "com.fixture.format-b-heartbeat" "ok" "timestamp/status heartbeat shape (ai-system-audit style) parses"
assert_state "$HB_STATUS" "com.fixture.format-b-failed-heartbeat" "stale" "status:failed without an ok key is treated as not ok"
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
# Group 2b: ruling 4 (decisions/2026-09-10T15-45Z-L0-rulings.md) -- a
# zoneless heartbeat time is UTC, not this machine's local zone. Chosen so
# the two interpretations disagree on the verdict, not just the sign of
# minutes_since: interpreted as UTC the evidence is 60 minutes before "now"
# (stale, since the limit is 30); misread as this machine's local zone it
# would land hours in the future relative to "now", which always satisfies
# "minutes_since <= stale_after" and would wrongly read as ok.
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
bash "$FLEET_HEALTH" --manifest "$ZONELESS_MANIFEST" --status-out "$ZONELESS_STATUS" \
	--ping-state "$WORK/ping-zoneless.json" --no-ping --now "2026-01-01T13:00:00Z" \
	>"$WORK/zoneless.stdout" 2>"$WORK/zoneless.stderr"
assert_state "$ZONELESS_STATUS" "com.fixture.zoneless-heartbeat" "stale" "zoneless heartbeat time is assumed UTC, not local"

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

# ---------------------------------------------------------------------------
# Result
# ---------------------------------------------------------------------------
echo
echo "test-fleet-health.sh: $PASS passed, $FAIL failed"
if [ "$FAIL" -gt 0 ]; then
	exit 1
fi
exit 0
