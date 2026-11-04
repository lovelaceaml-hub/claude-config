#!/bin/bash
# fleet-health.sh -- reads scripts/fleet-manifest.json, checks each loaded
# job's real evidence (a heartbeat line or a log file's mtime), and writes
# one status object per job to a JSON file plus one line per job to stdout.
#
# Usage:
#   bash fleet-health.sh --manifest <path> [--status-out <path>]
#     [--ping-state <path>] [--notify-script <path>] [--notify-dry-run]
#     [--now <ISO8601>]
#
# Defaults (the settled paths; override for tests so nothing outside a
# scratch directory or scripts/fixtures/fleet-health/ is ever written):
#   --status-out  /Users/anthony/Automation/fleet-status.json
#   --ping-state  /Users/anthony/Automation/fleet-ping-state.json
#   --notify-script /Users/anthony/Projects/scripts/orchestrator_notify.sh
#
# Exit code is 0 for every per-job outcome -- that state lives in the status
# file, not the exit code. The one exception (ruling 1) is a missing or
# unparseable manifest, which exits nonzero because there is nothing to
# write a status file about. --notify-dry-run adds --dry-run to the
# orchestrator_notify.sh call, so a job past its staleness limit only ever
# logs "would send" instead of reaching the real channel; production
# installs (the LaunchAgent) omit it.
#
# The ping fires at most once per job per calendar day (tracked in the
# ping-state file), title "Fleet: <label> stale" (or "Fleet: <label> failing"
# for failing jobs), a generic body with no paths and no patient-adjacent
# identifiers.
set -uo pipefail

exec python3 - "$@" <<'PYEOF'
import argparse
import json
import os
import subprocess
import sys
from datetime import datetime, timezone

DEFAULT_STATUS_OUT = "/Users/anthony/Automation/fleet-status.json"
DEFAULT_PING_STATE = "/Users/anthony/Automation/fleet-ping-state.json"
DEFAULT_NOTIFY_SCRIPT = "/Users/anthony/Projects/scripts/orchestrator_notify.sh"

VALID_STATES = ("ok", "stale", "failing", "attention", "missing-evidence", "unloaded")


def parse_ts(raw):
    """Parse every timestamp shape the fleet's own heartbeat writers use.

    Same approach as Projects/watchman/watchman.py's parse_ts: normalise a
    trailing Z to +00:00 and hand the rest to datetime.fromisoformat, which
    covers 'YYYY-MM-DD HH:MM:SS' (fromisoformat accepts a space separator),
    'YYYY-MM-DDTHH:MM:SS', 'YYYY-MM-DDTHH:MM:SSZ' and
    'YYYY-MM-DDTHH:MM:SS.ssssssZ'.
    """
    if not raw:
        return None
    text = raw.strip().replace("Z", "+00:00")
    try:
        dt = datetime.fromisoformat(text)
    except ValueError:
        return None
    if dt.tzinfo is None:
        # Plan 2026-09-10-stale-fleet-jobs (Q1 = A): a heartbeat time with
        # no zone is this Mac's local zone, not UTC.
        dt = dt.astimezone()
    return dt.astimezone(timezone.utc)


def minutes_between(earlier, later):
    return (later - earlier).total_seconds() / 60.0


def launchd_running(label):
    """True when `launchctl list <label>` reports a live PID for this job.

    Ruling 2 (decisions/2026-09-10T15-45Z-L0-rulings.md): for the continuous
    KeepAlive services that only write their log at startup, log_mtime says
    nothing about current health, so this evidence kind asks launchd
    directly. The launchctl binary is overridable via FLEET_HEALTH_LAUNCHCTL
    so tests can point at a fake launchctl script under
    fixtures/fleet-health/ instead of the real one. Any failure (label not
    loaded, launchctl missing, timeout) means "not running", never a crash.
    """
    launchctl_bin = os.environ.get("FLEET_HEALTH_LAUNCHCTL", "launchctl")
    try:
        result = subprocess.run(
            [launchctl_bin, "list", label], capture_output=True, text=True, timeout=10
        )
    except (OSError, subprocess.SubprocessError):
        return False
    if result.returncode != 0:
        return False
    # `launchctl list <label>` prints a plist-ish block; a live job's "PID"
    # key holds a positive integer. Absent, 0, or unparseable means the job
    # is currently not running (e.g. between KeepAlive restarts).
    for line in result.stdout.splitlines():
        line = line.strip()
        if not line.startswith('"PID"'):
            continue
        digits = "".join(ch for ch in line if ch.isdigit())
        if digits and int(digits) > 0:
            return True
    return False


def newest_heartbeat(path, job):
    """Newest {ts, ok, is_attention} for `job` in the heartbeat ledger at `path`.

    Normalises the record shapes seen across this fleet's writers:
    - 'ok' is read directly when present;
    - if 'ok' is absent, ok is derived from status == 'ok';
    - attention is recognized when ok:true plus status:attention, or when
      an older or zoneless line has no ok key but status:attention (Q3).
    Malformed lines are skipped, not fatal: a health check must not die on
    one bad line.
    """
    best = None
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as fh:
            for line in fh:
                line = line.strip()
                if not line:
                    continue
                try:
                    rec = json.loads(line)
                except json.JSONDecodeError:
                    continue
                if rec.get("job") != job:
                    continue
                ts = parse_ts(rec.get("ts") or rec.get("timestamp") or "")
                if ts is None:
                    continue
                has_ok = "ok" in rec
                raw_ok = rec.get("ok")
                status = rec.get("status")
                is_attention = (status == "attention" and (raw_ok is True or not has_ok))
                if has_ok:
                    ok = bool(raw_ok)
                elif is_attention:
                    ok = True
                else:
                    ok = (status == "ok")
                if best is None or ts > best[0]:
                    best = (ts, ok, is_attention)
    except FileNotFoundError:
        return None
    return best


def evaluate_job(entry, now):
    label = entry["label"]
    loaded = entry.get("loaded", True)
    evidence = entry.get("evidence", {})
    kind = evidence.get("kind")
    stale_after = entry.get("stale_after_minutes")

    if not loaded:
        return {
            "label": label,
            "state": "unloaded",
            "last_evidence_time": None,
            "minutes_since": None,
        }

    if kind == "manual":
        return {
            "label": label,
            "state": "ok",
            "last_evidence_time": None,
            "minutes_since": None,
        }

    if kind == "log_mtime":
        path = evidence.get("path", "")
        try:
            mtime = os.path.getmtime(path)
        except OSError:
            return {
                "label": label,
                "state": "missing-evidence",
                "last_evidence_time": None,
                "minutes_since": None,
            }
        last = datetime.fromtimestamp(mtime, tz=timezone.utc)
        minutes_since = minutes_between(last, now)
        state = "ok" if (stale_after is not None and minutes_since <= stale_after) else "stale"
        return {
            "label": label,
            "state": state,
            "last_evidence_time": last.isoformat(),
            "minutes_since": round(minutes_since, 1),
        }

    if kind == "heartbeat":
        path = evidence.get("path", "")
        job = evidence.get("job", "")
        found = newest_heartbeat(path, job)
        if found is None:
            return {
                "label": label,
                "state": "missing-evidence",
                "last_evidence_time": None,
                "minutes_since": None,
            }
        ts, ok, is_attention = found
        minutes_since = minutes_between(ts, now)
        if not ok:
            state = "failing"
        elif stale_after is not None and minutes_since > stale_after:
            state = "stale"
        elif is_attention:
            state = "attention"
        else:
            state = "ok"
        return {
            "label": label,
            "state": state,
            "last_evidence_time": ts.isoformat(),
            "minutes_since": round(minutes_since, 1),
        }

    if kind == "launchd_running":
        state = "ok" if launchd_running(label) else "stale"
        return {
            "label": label,
            "state": state,
            "last_evidence_time": None,
            "minutes_since": None,
        }

    # Unknown evidence kind: never silently call it healthy.
    return {
        "label": label,
        "state": "missing-evidence",
        "last_evidence_time": None,
        "minutes_since": None,
    }


def load_json(path, default):
    try:
        with open(path, "r", encoding="utf-8") as fh:
            return json.load(fh)
    except (FileNotFoundError, json.JSONDecodeError):
        return default


def send_ping(notify_script, label, state, dry_run):
    title = "Fleet: {} {}".format(label, "failing" if state == "failing" else "stale")
    if state == "failing":
        message = "This job reported a failing heartbeat. Check the fleet status file."
    else:
        message = "This job's evidence has not been seen within its staleness window. Check the fleet status file."
    cmd = ["bash", notify_script, "failure", "--title", title, "--message", message]
    if dry_run:
        cmd.append("--dry-run")
    try:
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
        return result.returncode, (result.stdout + result.stderr)
    except (OSError, subprocess.SubprocessError) as exc:
        return 1, str(exc)


def main():
    ap = argparse.ArgumentParser(description="Fleet health check")
    ap.add_argument("--manifest", required=True)
    ap.add_argument("--status-out", default=DEFAULT_STATUS_OUT)
    ap.add_argument("--ping-state", default=DEFAULT_PING_STATE)
    ap.add_argument("--notify-script", default=DEFAULT_NOTIFY_SCRIPT)
    ap.add_argument("--notify-dry-run", action="store_true")
    ap.add_argument("--no-ping", action="store_true")
    ap.add_argument("--now", default=None, help="Override now, ISO8601, for deterministic tests")
    args = ap.parse_args()

    if args.now:
        now = parse_ts(args.now)
        if now is None:
            print("fleet-health: could not parse --now value: {}".format(args.now), file=sys.stderr)
            sys.exit(2)
    else:
        now = datetime.now(timezone.utc)

    try:
        with open(args.manifest, "r", encoding="utf-8") as fh:
            manifest = json.load(fh)
    except (FileNotFoundError, json.JSONDecodeError) as exc:
        # Ruling 1 (decisions/2026-09-10T15-45Z-L0-rulings.md): a missing or
        # unparseable manifest is the one case this checker cannot record in
        # its own status file, so it must not exit 0 and look silently fine.
        print("fleet-health: could not read manifest {}: {}".format(args.manifest, exc), file=sys.stderr)
        sys.exit(1)

    jobs = manifest.get("jobs", [])
    results = [evaluate_job(entry, now) for entry in jobs]

    today = now.strftime("%Y-%m-%d")
    ping_state = load_json(args.ping_state, {})
    pingable_kinds = {"log_mtime", "heartbeat", "launchd_running"}
    entry_by_label = {e["label"]: e for e in jobs}

    for r in results:
        if r["state"] not in ("stale", "failing", "missing-evidence"):
            continue
        entry = entry_by_label.get(r["label"], {})
        if not entry.get("loaded", True):
            continue
        if entry.get("evidence", {}).get("kind") not in pingable_kinds:
            continue
        if args.no_ping:
            continue
        last_ping_day = ping_state.get(r["label"])
        if last_ping_day == today:
            continue
        rc, _out = send_ping(args.notify_script, r["label"], r["state"], args.notify_dry_run)
        if rc == 0:
            # Only a call that actually completed (dry-run or real) counts as
            # today's ping. A failed attempt (bad config, timeout) leaves the
            # state unset so the next run (later today or the next scheduled
            # one) retries instead of silently going quiet for the day.
            ping_state[r["label"]] = today
        else:
            print(
                "fleet-health: ping for {} exited {} (not recorded, will retry)".format(r["label"], rc),
                file=sys.stderr,
            )

    os.makedirs(os.path.dirname(os.path.abspath(args.ping_state)) or ".", exist_ok=True)
    with open(args.ping_state, "w", encoding="utf-8") as fh:
        json.dump(ping_state, fh, indent=2, sort_keys=True)
        fh.write("\n")

    status_doc = {
        "generated_at": now.isoformat(),
        "jobs": results,
    }
    os.makedirs(os.path.dirname(os.path.abspath(args.status_out)) or ".", exist_ok=True)
    with open(args.status_out, "w", encoding="utf-8") as fh:
        json.dump(status_doc, fh, indent=2)
        fh.write("\n")

    for r in results:
        extra = ""
        if r["minutes_since"] is not None:
            extra = " (last evidence {} min ago)".format(r["minutes_since"])
        print("{}: {}{}".format(r["label"], r["state"], extra))

    sys.exit(0)


if __name__ == "__main__":
    main()
PYEOF
