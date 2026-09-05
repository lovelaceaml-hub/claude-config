#!/bin/bash
# new-run-tree.sh - create a record tree for a parallel plan run.
#
# Usage:
#   new-run-tree.sh <project-docs-dir> <plan-id> <plan-path>
#
# Creates <project-docs-dir>/runs/<plan-id>/{lanes,research,decisions,logs,board}
# and an INDEX.md that links the plan file and lists every lane parsed from
# the plan's "### Lane N: Title" headers. Idempotent: running it twice on the
# same inputs leaves the tree byte-identical the second time (existing files
# are left untouched, so timestamps are not regenerated).
#
# bash 3.2 compatible (macOS default). No dependencies beyond coreutils,
# grep, sed, awk.

set -eu

if [ "$#" -ne 3 ]; then
  echo "Usage: $0 <project-docs-dir> <plan-id> <plan-path>" >&2
  exit 1
fi

PROJECT_DOCS_DIR=$1
PLAN_ID=$2
PLAN_PATH=$3

if [ ! -f "$PLAN_PATH" ]; then
  echo "new-run-tree.sh: plan file not found: $PLAN_PATH" >&2
  exit 1
fi

RUN_DIR="$PROJECT_DOCS_DIR/runs/$PLAN_ID"
LANES_DIR="$RUN_DIR/lanes"
RESEARCH_DIR="$RUN_DIR/research"
DECISIONS_DIR="$RUN_DIR/decisions"
LOGS_DIR="$RUN_DIR/logs"
BOARD_DIR="$RUN_DIR/board"

mkdir -p "$LANES_DIR" "$RESEARCH_DIR" "$DECISIONS_DIR" "$LOGS_DIR" "$BOARD_DIR"

# UTC timestamp in the form 2026-09-05T02:30Z, used only when a file does
# not already exist.
now_utc() {
  date -u +"%Y-%m-%dT%H:%MZ"
}

# Extract "### Lane N: Title" headers from the plan file. Prints two
# tab-separated fields per line: the lane number and the title text.
# Matches headers such as:
#   ### Lane 0: Attack this plan (read-only, runs alongside everything)
#   ### Lane 6: Integration (sequential, last; Fable)
extract_lanes() {
  grep -E '^### Lane [0-9]+:' "$PLAN_PATH" | while IFS= read -r line; do
    # Strip the leading "### Lane " marker.
    rest=${line#'### Lane '}
    num=$(printf '%s' "$rest" | sed -E 's/^([0-9]+):.*/\1/')
    title=$(printf '%s' "$rest" | sed -E 's/^[0-9]+:[[:space:]]*//')
    printf '%s\t%s\n' "$num" "$title"
  done
}

LANE_LIST_FILE=$(mktemp)
trap 'rm -f "$LANE_LIST_FILE"' EXIT
extract_lanes > "$LANE_LIST_FILE"

if [ ! -s "$LANE_LIST_FILE" ]; then
  echo "new-run-tree.sh: no '### Lane N: Title' headers found in $PLAN_PATH" >&2
  exit 1
fi

# Seed one lanes/L<N>.md per lane, skipping any file that already exists so
# re-runs are idempotent (no timestamp regeneration on existing files).
while IFS="$(printf '\t')" read -r num title; do
  [ -z "$num" ] && continue
  lane_id="L$num"
  lane_file="$LANES_DIR/$lane_id.md"
  if [ -f "$lane_file" ]; then
    continue
  fi
  ts=$(now_utc)
  cat > "$lane_file" <<EOF
---
lane: $lane_id
title: $title
state: planned
model: pending
runner: pending
worktree: pending
review: pending
depends_on: pending
updated: $ts
---

# $lane_id: $title

## Work order

(helper appends the work order it received)

## Result

(helper appends its result summary, changed files, verification evidence, limitations)

## Review

(coordinator appends)
EOF
done < "$LANE_LIST_FILE"

# Build INDEX.md only if it does not already exist, so re-runs are
# byte-identical.
INDEX_FILE="$RUN_DIR/INDEX.md"
if [ ! -f "$INDEX_FILE" ]; then
  ts=$(now_utc)

  # Derive a plain-text run title from the plan-id (dashes to spaces, title
  # case is not attempted; keep it simple and deterministic).
  RUN_TITLE=$PLAN_ID

  {
    echo "# Run: $RUN_TITLE"
    echo
    echo "Plan ID: $PLAN_ID"
    echo "Plan file: $PLAN_PATH"
    echo "Runner: pending"
    echo "Started: $ts"
    echo "Coordinator: pending"
    echo
    echo "## Baselines"
    echo
    echo "| Repo | Path | Branch | Baseline HEAD |"
    echo "|---|---|---|---|"
    echo "| pending | pending | pending | pending |"
    echo
    echo "## Lanes"
    echo
    echo "| Lane | Title | State | Model | Worktree | Review | Depends on |"
    echo "|---|---|---|---|---|---|---|"
    while IFS="$(printf '\t')" read -r num title; do
      [ -z "$num" ] && continue
      echo "| L$num | $title | planned | pending | pending | pending | pending |"
    done < "$LANE_LIST_FILE"
    echo
    echo "## Folders"
    echo
    echo "- lanes/: one file per lane (work order, result, review). Front matter fields: lane, title, state, model, runner, worktree, review, depends_on, updated."
    echo "- research/: attacker output and critique briefs."
    echo "- decisions/: decisions log and integration rulings."
    echo "- logs/: coordinator events, one file per event."
    echo "- board/: rule diagram page and generated lane board."
    echo
    echo "## Artifacts"
    echo
    echo "- Rule diagram: pending"
    echo "- Lane board: pending"
    echo
    while IFS="$(printf '\t')" read -r num title; do
      [ -z "$num" ] && continue
      printf '<!-- lane: L%s state: planned model: pending worktree: pending review: pending updated: %s -->\n' "$num" "$ts"
    done < "$LANE_LIST_FILE"
  } > "$INDEX_FILE"
fi

echo "Run tree ready at $RUN_DIR"
