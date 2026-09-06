#!/bin/bash
# verify-all.sh - runs the standing verification suite for a repo: npm
# test, node --check over collector/dashboard/tests, sqlite quick_check
# when data/usage.db exists, and the em/en dash check over new and changed
# text (git status untracked files plus added lines of the diff against a
# given baseline). Prints one PASS or FAIL summary line with a matching
# exit code.
#
# Usage:
#   verify-all.sh <repo-root> --baseline <sha> [--lane-planner]
#   verify-all.sh --check
#
# --baseline <sha> is required (Lane 4 addendum 2h, 2026-09-06, plan
# critique ruling): without a baseline there is nothing to diff new or
# changed text against, so a missing baseline is a FAIL with a non-zero
# exit rather than a silently skipped dash check. --lane-planner adds a
# GET-only curl check against http://127.0.0.1:8990/lane-planner expecting
# HTTP 200 (override with VERIFY_ALL_LANE_PLANNER_URL, used by --check's
# own self-test so it never depends on the real collector).
#
# The dash check (Lane 4 addendum 2i): a FAIL line is printed per hit,
# naming the file, the line number in the new/working-tree text, and the
# line's own text; the PASS line states plainly that it only ever covers
# new and changed text (untracked files in full, plus lines the diff
# against the baseline actually added), never the whole repository.
#
# Bash 3.2 (macOS's shipped bash): no associative arrays, no `mapfile`, no
# other bash-4-only feature. This file's own source never contains a
# literal em dash or en dash character; both are built at runtime from
# UTF-8 byte escapes, matching new-run-tree.sh's own convention:
#   EM_DASH=$(printf '\xe2\x80\x94')
#   EN_DASH=$(printf '\xe2\x80\x93')

set -u

EM_DASH=$(printf '\xe2\x80\x94')
EN_DASH=$(printf '\xe2\x80\x93')

LANE_PLANNER_URL="${VERIFY_ALL_LANE_PLANNER_URL:-http://127.0.0.1:8990/lane-planner}"

PASS_COUNT=0
FAIL_COUNT=0

usage() {
  echo "Usage: verify-all.sh <repo-root> --baseline <sha> [--lane-planner]" >&2
  echo "       verify-all.sh --check" >&2
}

record_pass() {
  PASS_COUNT=$((PASS_COUNT + 1))
  echo "[PASS] $1"
}

record_fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  echo "[FAIL] $1"
}

# ---------------------------------------------------------------------
# Baseline and repo-root validation (round 4 completion review finding
# H2): the dash check's own diff call silences stderr, so a baseline sha
# that does not resolve in the repo, or a repo root that is not a git
# work tree at all, previously made "git diff" print nothing, which
# find_dash_hits then read as a clean scan and printed PASS. Both cases
# are checked once, up front, before any check runs, and are hard
# failures naming the problem, never a vacuous PASS.
# ---------------------------------------------------------------------

verify_repo_and_baseline() {
  local root="$1"
  local baseline="$2"

  if ! git -C "$root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "[FAIL] repo root is not a git work tree: $root"
    return 1
  fi

  if ! git -C "$root" rev-parse --verify --quiet "${baseline}^{commit}" >/dev/null 2>&1; then
    echo "[FAIL] baseline $baseline does not resolve in $root"
    return 1
  fi

  return 0
}

# ---------------------------------------------------------------------
# Individual checks
# ---------------------------------------------------------------------

check_npm_test() {
  local root="$1"
  if [ ! -f "$root/package.json" ]; then
    record_pass "npm test: no package.json at $root; skipped"
    return
  fi
  if ! grep -q '"test"' "$root/package.json"; then
    record_pass "npm test: package.json has no test script; skipped"
    return
  fi
  local out
  out=$(mktemp)
  if (cd "$root" && npm test) >"$out" 2>&1; then
    record_pass "npm test"
  else
    record_fail "npm test"
    sed 's/^/    /' "$out"
  fi
  rm -f "$out"
}

check_node_syntax() {
  local root="$1"
  local dirs=()
  local d
  for d in collector dashboard tests; do
    if [ -d "$root/$d" ]; then
      dirs+=("$root/$d")
    fi
  done
  if [ "${#dirs[@]}" -eq 0 ]; then
    record_pass "node --check: no collector, dashboard, or tests directory at $root; skipped"
    return
  fi

  local ok=1
  local f
  local out
  out=$(mktemp)
  while IFS= read -r f; do
    [ -z "$f" ] && continue
    if ! node --check "$f" >"$out" 2>&1; then
      ok=0
      record_fail "node --check: $f"
      sed 's/^/    /' "$out"
    fi
  done < <(find "${dirs[@]}" \( -name '*.js' -o -name '*.mjs' \) -not -path '*/node_modules/*' 2>/dev/null)
  rm -f "$out"

  if [ "$ok" -eq 1 ]; then
    record_pass "node --check over collector, dashboard, and tests"
  fi
}

check_sqlite() {
  local root="$1"
  local db="$root/data/usage.db"
  if [ ! -f "$db" ]; then
    record_pass "sqlite quick_check: no data/usage.db at $root; skipped"
    return
  fi
  if ! command -v sqlite3 >/dev/null 2>&1; then
    record_fail "sqlite quick_check: sqlite3 binary not found on PATH"
    return
  fi
  local result
  result=$(sqlite3 "$db" 'PRAGMA quick_check;' 2>&1)
  if [ "$result" = "ok" ]; then
    record_pass "sqlite quick_check: $db"
  else
    record_fail "sqlite quick_check: $db"
    echo "    $result"
  fi
}

# Prints one "file:lineno:text" line per em dash or en dash hit across
# untracked files (scanned in full) and lines the diff against baseline
# actually added (parsed from unified diff hunks so the reported line
# number is the real line number in the new/working-tree text). Nothing is
# printed for a clean scan.
find_dash_hits() {
  local root="$1"
  local baseline="$2"
  local f untracked

  untracked=$(cd "$root" && git status --porcelain=v1 --untracked-files=all 2>/dev/null | grep '^?? ' | sed 's/^?? //')
  if [ -n "$untracked" ]; then
    while IFS= read -r f; do
      [ -z "$f" ] && continue
      (cd "$root" && LC_ALL=C grep -InHF -e "$EM_DASH" -e "$EN_DASH" -- "$f" 2>/dev/null)
    done <<EOF
$untracked
EOF
  fi

  (cd "$root" && git diff "$baseline" -- . 2>/dev/null) | LC_ALL=C awk -v em="$EM_DASH" -v en="$EN_DASH" '
    /^\+\+\+ / {
      f = $0
      sub(/^\+\+\+ /, "", f)
      sub(/^[ab]\//, "", f)
      currfile = f
      next
    }
    /^@@/ {
      match($0, /\+[0-9]+/)
      lineno = substr($0, RSTART + 1, RLENGTH - 1) + 0
      next
    }
    /^\+/ {
      content = substr($0, 2)
      if (index(content, em) > 0 || index(content, en) > 0) {
        printf "%s:%d:%s\n", currfile, lineno, content
      }
      lineno++
      next
    }
    /^ / { lineno++; next }
  '
}

check_dash() {
  local root="$1"
  local baseline="$2"
  local hits
  hits=$(find_dash_hits "$root" "$baseline")
  if [ -n "$hits" ]; then
    record_fail "dash check: em dash or en dash found in new or changed text"
    echo "$hits" | while IFS= read -r line; do
      echo "    $line"
    done
  else
    record_pass "dash check: no em dash or en dash in new or changed text (untracked files plus lines added since $baseline; never the whole repository)"
  fi
}

check_lane_planner() {
  local code
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$LANE_PLANNER_URL" 2>/dev/null)
  if [ "$code" = "200" ]; then
    record_pass "lane-planner: GET $LANE_PLANNER_URL returned 200"
  else
    record_fail "lane-planner: GET $LANE_PLANNER_URL returned ${code:-no response} (expected 200)"
  fi
}

# ---------------------------------------------------------------------
# --check: self-test against a scratch repo built at runtime (a nested
# .git directory is never checked into fixtures/, since that would itself
# look like a submodule/gitlink to this repo's own git) plus static
# fixtures for the syntax-broken and corrupt-db cases.
# ---------------------------------------------------------------------

CHECK_RESULTS_PASS=0
CHECK_RESULTS_FAIL=0

check_record() {
  if [ "$2" -eq 0 ]; then
    CHECK_RESULTS_PASS=$((CHECK_RESULTS_PASS + 1))
    echo "[PASS] $1"
  else
    CHECK_RESULTS_FAIL=$((CHECK_RESULTS_FAIL + 1))
    echo "[FAIL] $1"
  fi
}

run_self_check() {
  local script_dir
  script_dir="$(cd "$(dirname "$0")" && pwd)"
  local fixture_dir="$script_dir/fixtures/verify-all"
  local tmp_dir
  tmp_dir=$(mktemp -d)

  # --- build a scratch git repo from the clean seed fixture -------------
  local repo="$tmp_dir/repo"
  cp -R "$fixture_dir/seed-repo" "$repo"
  (cd "$repo" && git init -q && git config user.email t@example.com && git config user.name Test && git add -A && git commit -q -m baseline)
  local baseline
  baseline=$(cd "$repo" && git rev-parse HEAD)

  # --- missing --baseline is a FAIL with non-zero exit (addendum 2h) ----
  "$script_dir/verify-all.sh" "$repo" >/tmp/verify-all-check-missing-baseline.$$ 2>&1
  local missing_baseline_status=$?
  check_record "missing --baseline exits non-zero" "$([ "$missing_baseline_status" -ne 0 ] && echo 0 || echo 1)"
  check_record "missing --baseline prints a FAIL line" "$(grep -q '^FAIL' /tmp/verify-all-check-missing-baseline.$$ && echo 0 || echo 1)"
  rm -f /tmp/verify-all-check-missing-baseline.$$

  # --- H2 (round 4 completion review): an unresolvable baseline is a FAIL
  # naming the baseline, never a vacuous PASS from a silenced-stderr diff --
  local bad_baseline="deadbeefdeadbeefdeadbeefdeadbeefdeadbeef"
  local bad_baseline_out
  bad_baseline_out=$(mktemp)
  "$script_dir/verify-all.sh" "$repo" --baseline "$bad_baseline" >"$bad_baseline_out" 2>&1
  local bad_baseline_status=$?
  check_record "an unresolvable baseline fails verify-all" "$([ "$bad_baseline_status" -ne 0 ] && echo 0 || echo 1)"
  check_record "the failure names the unresolvable baseline sha" "$(grep -q "$bad_baseline" "$bad_baseline_out" && echo 0 || echo 1)"
  check_record "the failure says the baseline does not resolve" "$(grep -q 'does not resolve' "$bad_baseline_out" && echo 0 || echo 1)"
  rm -f "$bad_baseline_out"

  # --- H2: a repo root that is not a git work tree at all is also a FAIL,
  # never a vacuous PASS ---------------------------------------------------
  local non_git_root
  non_git_root=$(mktemp -d)
  local non_git_out
  non_git_out=$(mktemp)
  "$script_dir/verify-all.sh" "$non_git_root" --baseline "$baseline" >"$non_git_out" 2>&1
  local non_git_status=$?
  check_record "a repo root that is not a git work tree fails verify-all" "$([ "$non_git_status" -ne 0 ] && echo 0 || echo 1)"
  check_record "the failure says the repo root is not a git work tree" "$(grep -q 'not a git work tree' "$non_git_out" && echo 0 || echo 1)"
  rm -rf "$non_git_root"
  rm -f "$non_git_out"

  # --- a clean repo (no dashes, valid syntax, no sqlite file) passes ----
  local clean_out
  clean_out=$(mktemp)
  "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" >"$clean_out" 2>&1
  local clean_status=$?
  check_record "a clean repo against its own baseline exits 0" "$clean_status"
  check_record "a clean repo prints a PASS summary line" "$(grep -q '^PASS' "$clean_out" && echo 0 || echo 1)"
  check_record "the PASS line states it covers new and changed text only" "$(grep -q 'new and changed text' "$clean_out" && echo 0 || echo 1)"
  rm -f "$clean_out"

  # --- a planted em dash in an untracked new file is caught, with file,
  # line number, and line text (addendum 2i) ------------------------------
  printf 'const note = "reads badly %s here";\n' "$EM_DASH" > "$repo/collector/dash-em.js"
  local em_out
  em_out=$(mktemp)
  "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" >"$em_out" 2>&1
  local em_status=$?
  check_record "a planted em dash in an untracked file fails verify-all" "$([ "$em_status" -ne 0 ] && echo 0 || echo 1)"
  check_record "the failure names the dash check" "$(grep -q 'dash check' "$em_out" && echo 0 || echo 1)"
  check_record "the failure line names the file" "$(grep -q 'collector/dash-em.js' "$em_out" && echo 0 || echo 1)"
  check_record "the failure line names line 1" "$(grep -q 'collector/dash-em.js:1:' "$em_out" && echo 0 || echo 1)"
  check_record "the failure line carries the offending line's own text" "$(grep -q 'reads badly' "$em_out" && echo 0 || echo 1)"
  rm -f "$repo/collector/dash-em.js" "$em_out"

  # --- a planted en dash on an added line of a tracked, modified file is
  # also caught (the diff-parsing path, not the untracked-file path) -----
  printf '\nconst added = "pages 12%s14";\n' "$EN_DASH" >> "$repo/collector/index.js"
  local en_out
  en_out=$(mktemp)
  "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" >"$en_out" 2>&1
  local en_status=$?
  check_record "a planted en dash on an added diff line fails verify-all" "$([ "$en_status" -ne 0 ] && echo 0 || echo 1)"
  check_record "the failure names the modified file" "$(grep -q 'collector/index.js' "$en_out" && echo 0 || echo 1)"
  check_record "the failure line carries the offending line's own text" "$(grep -q 'pages 12' "$en_out" && echo 0 || echo 1)"
  (cd "$repo" && git checkout -q -- collector/index.js)
  rm -f "$en_out"

  # --- H2 (round 4 completion review): a planted em dash on an added line
  # of a tracked, modified file fails with the real baseline (the same
  # diff-parsing path as the en dash case above, proven separately for the
  # em dash character since that is the character this finding names) ----
  printf '\nconst added = "pages 12%s14";\n' "$EM_DASH" >> "$repo/dashboard/app.js"
  local em_tracked_out
  em_tracked_out=$(mktemp)
  "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" >"$em_tracked_out" 2>&1
  local em_tracked_status=$?
  check_record "a planted em dash in a tracked, modified file fails verify-all with the real baseline" "$([ "$em_tracked_status" -ne 0 ] && echo 0 || echo 1)"
  check_record "the failure names the modified file" "$(grep -q 'dashboard/app.js' "$em_tracked_out" && echo 0 || echo 1)"
  check_record "the failure line carries the offending line's own text" "$(grep -q 'pages 12' "$em_tracked_out" && echo 0 || echo 1)"
  (cd "$repo" && git checkout -q -- dashboard/app.js)
  rm -f "$em_tracked_out"

  # --- node --check catches a real syntax error -------------------------
  cp "$fixture_dir/broken-syntax.js" "$repo/collector/broken.js"
  local broken_out
  broken_out=$(mktemp)
  "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" >"$broken_out" 2>&1
  local broken_status=$?
  check_record "a real syntax error fails verify-all" "$([ "$broken_status" -ne 0 ] && echo 0 || echo 1)"
  check_record "the failure names node --check" "$(grep -q 'node --check' "$broken_out" && echo 0 || echo 1)"
  rm -f "$repo/collector/broken.js" "$broken_out"

  # --- sqlite quick_check: a valid db passes, a corrupt one fails --------
  if command -v sqlite3 >/dev/null 2>&1; then
    mkdir -p "$repo/data"
    sqlite3 "$repo/data/usage.db" 'CREATE TABLE t (x INTEGER); INSERT INTO t VALUES (1);' >/dev/null 2>&1
    local db_ok_out
    db_ok_out=$(mktemp)
    "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" >"$db_ok_out" 2>&1
    check_record "a valid sqlite db passes quick_check" "$(grep -q 'sqlite quick_check' "$db_ok_out" && grep -q '^PASS' "$db_ok_out" && echo 0 || echo 1)"
    rm -f "$db_ok_out"

    printf 'this is not a sqlite database file at all, just garbage bytes' > "$repo/data/usage.db"
    local db_bad_out
    db_bad_out=$(mktemp)
    "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" >"$db_bad_out" 2>&1
    local db_bad_status=$?
    check_record "a corrupt sqlite db fails verify-all" "$([ "$db_bad_status" -ne 0 ] && echo 0 || echo 1)"
    check_record "the failure names sqlite quick_check" "$(grep -q 'sqlite quick_check' "$db_bad_out" && echo 0 || echo 1)"
    rm -f "$db_bad_out"
    rm -rf "$repo/data"
  else
    echo "[SKIP] sqlite quick_check cases (sqlite3 not installed on this machine)"
  fi

  # --- --lane-planner: a stand-in local server proves both the pass and
  # the fail path, so this never depends on the real collector -----------
  local server_js
  server_js=$(mktemp)
  cat > "$server_js" <<'JSEOF'
const http = require('http');
const server = http.createServer((req, res) => {
  res.writeHead(200);
  res.end('ok');
});
server.listen(0, '127.0.0.1', () => {
  process.stdout.write(String(server.address().port));
});
JSEOF
  local port_file
  port_file=$(mktemp)
  node "$server_js" > "$port_file" 2>/dev/null &
  local server_pid=$!
  disown "$server_pid" 2>/dev/null
  local port=""
  local attempt
  for attempt in 1 2 3 4 5 6 7 8 9 10; do
    port=$(cat "$port_file" 2>/dev/null)
    [ -n "$port" ] && break
    sleep 0.1
  done

  if [ -n "$port" ]; then
    local lp_ok_out
    lp_ok_out=$(mktemp)
    VERIFY_ALL_LANE_PLANNER_URL="http://127.0.0.1:$port/lane-planner" "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" --lane-planner >"$lp_ok_out" 2>&1
    check_record "--lane-planner passes against a stand-in server returning 200" "$(grep -q '^PASS' "$lp_ok_out" && echo 0 || echo 1)"
    rm -f "$lp_ok_out"
  else
    echo "[FAIL] --lane-planner stand-in server never reported its port"
    CHECK_RESULTS_FAIL=$((CHECK_RESULTS_FAIL + 1))
  fi
  kill "$server_pid" >/dev/null 2>&1

  local lp_bad_out
  lp_bad_out=$(mktemp)
  VERIFY_ALL_LANE_PLANNER_URL="http://127.0.0.1:1/lane-planner" "$script_dir/verify-all.sh" "$repo" --baseline "$baseline" --lane-planner >"$lp_bad_out" 2>&1
  local lp_bad_status=$?
  check_record "--lane-planner fails when nothing answers" "$([ "$lp_bad_status" -ne 0 ] && echo 0 || echo 1)"
  rm -f "$lp_bad_out" "$server_js" "$port_file"

  rm -rf "$tmp_dir"

  echo ""
  if [ "$CHECK_RESULTS_FAIL" -eq 0 ]; then
    echo "verify-all.sh --check: OK ($CHECK_RESULTS_PASS assertions passed)"
    return 0
  else
    echo "verify-all.sh --check: $CHECK_RESULTS_FAIL of $((CHECK_RESULTS_PASS + CHECK_RESULTS_FAIL)) assertions failed"
    return 1
  fi
}

# ---------------------------------------------------------------------
# CLI entry point
# ---------------------------------------------------------------------

main() {
  if [ "${1:-}" = "--check" ]; then
    run_self_check
    exit $?
  fi

  local repo_root="${1:-}"
  if [ -z "$repo_root" ]; then
    usage
    exit 1
  fi
  shift

  local baseline=""
  local lane_planner=0
  while [ $# -gt 0 ]; do
    case "$1" in
      --baseline)
        baseline="${2:-}"
        shift 2
        ;;
      --lane-planner)
        lane_planner=1
        shift
        ;;
      *)
        echo "verify-all.sh: unrecognized argument: $1" >&2
        usage
        exit 1
        ;;
    esac
  done

  if [ ! -d "$repo_root" ]; then
    echo "FAIL: repo-root not found: $repo_root"
    exit 1
  fi

  # Lane 4 addendum 2h: --baseline is required. A missing baseline is a
  # FAIL with a non-zero exit, not a silently skipped dash check.
  if [ -z "$baseline" ]; then
    echo "FAIL: --baseline <sha> is required; nothing to diff new or changed text against"
    exit 1
  fi

  # Round 4 completion review finding H2: a baseline that does not
  # resolve in this repo, or a repo root that is not a git work tree,
  # must fail here rather than let the dash check's silenced-stderr diff
  # read as a clean scan.
  if ! verify_repo_and_baseline "$repo_root" "$baseline"; then
    echo "FAIL: verify-all: baseline or repo root invalid (repo $repo_root, baseline $baseline)"
    exit 1
  fi

  check_npm_test "$repo_root"
  check_node_syntax "$repo_root"
  check_sqlite "$repo_root"
  check_dash "$repo_root" "$baseline"
  if [ "$lane_planner" -eq 1 ]; then
    check_lane_planner
  fi

  local total=$((PASS_COUNT + FAIL_COUNT))
  if [ "$FAIL_COUNT" -eq 0 ]; then
    echo "PASS: verify-all: $PASS_COUNT of $total checks passed (repo $repo_root, baseline $baseline; dash check covers new and changed text only)"
    exit 0
  else
    echo "FAIL: verify-all: $FAIL_COUNT of $total checks failed (repo $repo_root, baseline $baseline)"
    exit 1
  fi
}

main "$@"
