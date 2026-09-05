#!/bin/bash
# new-run-tree.sh - create a record tree for a parallel plan run.
#
# Usage:
#   new-run-tree.sh <project-docs-dir> <plan-id> <plan-path>
#
# Creates <project-docs-dir>/runs/<plan-id>/{lanes,research,decisions,logs,board}
# and an INDEX.md that links the plan file and lists every unit of work
# parsed from the plan's headers. Idempotent: running it twice on the same
# inputs leaves the tree byte-identical the second time (existing files are
# left untouched, so timestamps are not regenerated).
#
# Recognized headers, one unit of work per matching line, at heading
# level 2, 3, or 4 (## through ####):
#   ## or ### or #### Lane <id>: Title       -> lane id L<id>
#   ## or ### or #### Section <id>: Title    -> lane id S<id>
#   ## or ### or #### Step <id>: Title       -> lane id ST<id>
#   ## or ### or #### Phase <id>: Title      -> lane id P<id>
# A plan that mixes heading levels (for example a "## Section 1" whose
# children are "### Lane A" headers) has every matching header at every
# recognized level picked up; nesting is not otherwise interpreted. The
# separator after the id may be a colon, a plain hyphen run, an en dash,
# or an em dash (the steps skill uses an em dash form such as
# "### Section 4 [em dash] Wire the booking form"). Ids may be
# alphanumeric (for example A2), not only numeric. If a plan has no
# header matching any of these four keywords at any of these three
# levels, nothing is created and the script exits 1 with a clear
# message, so a Steps or Full project plan never leaves behind empty
# folders it cannot fill in.
#
# Re-running against a plan whose record tree already has an INDEX.md:
# lane files for any newly discovered header are still seeded, but
# INDEX.md itself is never rewritten. If INDEX.md is missing a table row
# or a comment block for a lane the plan now has, this prints a warning
# naming that lane to stderr and still exits 0; update INDEX.md by hand
# or regenerate the run tree.
#
# bash 3.2 compatible (macOS default). No dependencies beyond coreutils,
# grep, sed, awk. This script's own source never contains a literal em
# dash or en dash character; both are built at runtime from their UTF-8
# byte escapes so the separator can still be matched.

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

# UTC timestamp in the form 2026-09-05T02:30Z, used only when a file does
# not already exist.
now_utc() {
  date -u +"%Y-%m-%dT%H:%MZ"
}

# Built from UTF-8 byte escapes rather than typed as literal glyphs, so
# this file's own source never contains an em dash or en dash character.
EM_DASH=$(printf '\xe2\x80\x94')
EN_DASH=$(printf '\xe2\x80\x93')

# Maps a header keyword to the lane id prefix it produces.
map_prefix() {
  case "$1" in
    Lane) printf 'L' ;;
    Section) printf 'S' ;;
    Step) printf 'ST' ;;
    Phase) printf 'P' ;;
    *) printf '' ;;
  esac
}

# Extracts every "## or ### or #### Lane|Section|Step|Phase <id><sep>
# Title" header from the plan file (any of the three heading levels,
# every matching header taken regardless of level) and prints three
# tab-separated fields per line: keyword, id, title. <sep> may be a
# colon or a run of hyphen/en dash/em dash characters. Never matches on
# partial keywords (a plan heading such as "### Sectional notes" is not
# a header this script understands).
#
# The id is only the run of letters and digits immediately after the
# keyword, for example "3" in "Phase 3 (steps 1-2): Title" or "7" in
# "Lane 7: Title", never anything past that run. Anything between the id
# and the separator is dropped, unless it is a parenthesized aside
# ("(steps 1-2)" above), which is kept and prefixed onto the title
# instead ("(steps 1-2) Title"). This keeps a hyphen inside such an
# aside from being mistaken for the id/title separator, and keeps the
# generated lane id and filename to plain letters and digits.
extract_headers() {
  awk -v emd="$EM_DASH" -v end="$EN_DASH" '
    /^(##|###|####)[ \t]+(Lane|Section|Step|Phase)[ \t]+[A-Za-z0-9]+/ {
      line = $0
      sub(/^#+[ \t]+/, "", line)
      sp = index(line, " ")
      if (sp == 0) { next }
      keyword = substr(line, 1, sp - 1)
      rest = substr(line, sp + 1)
      # Drop any leading spaces/tabs before the id.
      sub(/^[ \t]+/, "", rest)
      n = length(rest)

      # The id is only the run of letters and digits right here, never
      # anything past it (so "3 (steps 1-2)" yields id "3", not
      # "3 (steps 1").
      idlen = 0
      while (idlen < n) {
        c = substr(rest, idlen + 1, 1)
        if (c ~ /[A-Za-z0-9]/) { idlen++ } else { break }
      }
      id = substr(rest, 1, idlen)
      if (id == "") { next }
      pos = idlen + 1

      while (pos <= n) {
        c = substr(rest, pos, 1)
        if (c == " " || c == "\t") { pos++ } else { break }
      }

      # A parenthesized aside right after the id (before the separator)
      # is kept and folded into the title instead of the id; anything
      # else between the id and the separator is simply dropped.
      extra = ""
      if (pos <= n && substr(rest, pos, 1) == "(") {
        depth = 0
        j = pos
        while (j <= n) {
          c = substr(rest, j, 1)
          if (c == "(") { depth++ }
          else if (c == ")") {
            depth--
            if (depth == 0) { j++; break }
          }
          j++
        }
        extra = substr(rest, pos, j - pos)
        pos = j
        while (pos <= n) {
          c = substr(rest, pos, 1)
          if (c == " " || c == "\t") { pos++ } else { break }
        }
      }

      tail = substr(rest, pos)

      colon_pos = index(tail, ":")
      dash_pos = index(tail, "-")
      en_pos = index(tail, end)
      em_pos = index(tail, emd)

      best_pos = 0
      best_len = 0
      if (colon_pos > 0 && (best_pos == 0 || colon_pos < best_pos)) { best_pos = colon_pos; best_len = 1 }
      if (dash_pos > 0 && (best_pos == 0 || dash_pos < best_pos)) { best_pos = dash_pos; best_len = 1 }
      if (en_pos > 0 && (best_pos == 0 || en_pos < best_pos)) { best_pos = en_pos; best_len = length(end) }
      if (em_pos > 0 && (best_pos == 0 || em_pos < best_pos)) { best_pos = em_pos; best_len = length(emd) }

      if (best_pos == 0) { next }

      # A hyphen separator may repeat (a run of one or more).
      if (best_len == 1 && substr(tail, best_pos, 1) == "-") {
        extend = best_pos + 1
        while (substr(tail, extend, 1) == "-") extend++
        best_len = extend - best_pos
      }

      title_body = substr(tail, best_pos + best_len)
      gsub(/^[ \t]+/, "", title_body)
      gsub(/[ \t]+$/, "", title_body)

      if (extra != "") {
        title = extra " " title_body
      } else {
        title = title_body
      }
      gsub(/[ \t]+$/, "", title)

      if (id == "" || title == "") { next }

      printf "%s\t%s\t%s\n", keyword, id, title
    }
  ' "$PLAN_PATH"
}

HEADER_LIST_FILE=$(mktemp)
trap 'rm -f "$HEADER_LIST_FILE"' EXIT
extract_headers > "$HEADER_LIST_FILE"

if [ ! -s "$HEADER_LIST_FILE" ]; then
  echo "new-run-tree.sh: no recognized headers (## or ### or #### Lane|Section|Step|Phase <id>: Title, or with a hyphen/en dash/em dash separator) found in $PLAN_PATH" >&2
  exit 1
fi

# Only create anything once we know the plan has at least one header this
# script understands.
mkdir -p "$LANES_DIR" "$RESEARCH_DIR" "$DECISIONS_DIR" "$LOGS_DIR" "$BOARD_DIR"

# Seed one lanes/<lane-id>.md per header, skipping any file that already
# exists so re-runs are idempotent (no timestamp regeneration on existing
# files).
while IFS="$(printf '\t')" read -r keyword id title; do
  [ -z "$keyword" ] && continue
  prefix=$(map_prefix "$keyword")
  lane_id="$prefix$id"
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
done < "$HEADER_LIST_FILE"

# Build INDEX.md only if it does not already exist, so re-runs are
# byte-identical.
INDEX_FILE="$RUN_DIR/INDEX.md"
if [ ! -f "$INDEX_FILE" ]; then
  ts=$(now_utc)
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
    while IFS="$(printf '\t')" read -r keyword id title; do
      [ -z "$keyword" ] && continue
      prefix=$(map_prefix "$keyword")
      lane_id="$prefix$id"
      # A literal "|" in the title would break this markdown table row,
      # so it is replaced with "/" here only; the raw title (pipe intact)
      # is what gets written into the lane file's own front matter and
      # heading below.
      table_title=$(printf '%s' "$title" | tr '|' '/')
      echo "| $lane_id | $table_title | planned | pending | pending | pending | pending |"
    done < "$HEADER_LIST_FILE"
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
    while IFS="$(printf '\t')" read -r keyword id title; do
      [ -z "$keyword" ] && continue
      prefix=$(map_prefix "$keyword")
      lane_id="$prefix$id"
      printf '<!-- lane: %s state: planned model: pending worktree: pending review: pending updated: %s -->\n' "$lane_id" "$ts"
    done < "$HEADER_LIST_FILE"
  } > "$INDEX_FILE"
else
  # INDEX.md already exists: never rewrite it, but warn (and still exit
  # 0) if a header the plan now has is missing either its table row or
  # its comment block, so a plan that gained a unit does not go stale
  # silently.
  missing_lanes=""
  while IFS="$(printf '	')" read -r keyword id title; do
    [ -z "$keyword" ] && continue
    prefix=$(map_prefix "$keyword")
    lane_id="$prefix$id"
    has_row=0
    has_comment=0
    grep -qF "| $lane_id |" "$INDEX_FILE" && has_row=1 || true
    grep -qF "<!-- lane: $lane_id " "$INDEX_FILE" && has_comment=1 || true
    if [ "$has_row" -eq 0 ] || [ "$has_comment" -eq 0 ]; then
      missing_lanes="$missing_lanes $lane_id"
    fi
  done < "$HEADER_LIST_FILE"
  if [ -n "$missing_lanes" ]; then
    echo "new-run-tree.sh: warning:$missing_lanes not listed in $INDEX_FILE (missing a table row or a comment block); INDEX.md was not modified. Update it by hand or regenerate the run tree." >&2
  fi
fi

echo "Run tree ready at $RUN_DIR"
