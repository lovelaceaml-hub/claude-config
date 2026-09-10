#!/bin/bash
# daily-brief-collect.sh -- the zero-AI fact sheet behind Anthony's Morning Brief.
#
# WHAT IT IS
#   Prints a plain-text fact sheet for one day: what got committed, what you and
#   Claude actually worked on, what was left unsaved, and what is still waiting on
#   you. No AI, no network, no writes. Safe to run by hand at any time.
#
#   Usage:  bash ~/.claude/scripts/daily-brief-collect.sh [YYYY-MM-DD]
#   Default date is yesterday. All windows are LOCAL midnight to midnight.
#
# TWO HARD RULES, NOT PREFERENCES
#
#   1. READ ONLY. Every git command here is a read command, and each one is run
#      with --no-optional-locks so it cannot take .git/index.lock or rewrite the
#      index out from under a backup that is running at the same time. The only
#      file this script writes is its own mktemp scratch file, removed on exit.
#
#   2. THE JOB IS COUNT-ONLY. Anthony's medical-billing work holds real patient
#      data, and this fact sheet becomes a document that gets read, archived, and
#      pushed to GitHub. So the job never appears here as anything but a number.
#      That is enforced in two independent layers, because one was not enough:
#
#        Layer 1 -- is_job_path(). Any path with a job folder anywhere in it is
#        treated as the job. Case-insensitively, because this disk is
#        case-insensitive and "optimumedicine", "OptimuMedicine" and
#        "NEW OPTIMUMEDICINE" are all real directories that all resolve; and
#        loosely around the separators, so "OptimuMedicine-archive", "NEW-
#        OPTIMUMEDICINE" and "2.OptimuMedicine" cannot slip past on punctuation.
#
#        Layer 2 -- scrub(). Every line of free text this script did not write
#        itself -- commit subjects, session titles, plan titles, build-log lines,
#        the Watchman's report, handoff headings -- is passed through a filter
#        that replaces any line mentioning the job with a withheld marker.
#
#      Layer 1 alone missed real cases in review: a session that STARTS in
#      ~/Projects and later moves into the job folder, a commit subject in an
#      unrelated repo that names a job document, a plan file whose title is about
#      the job. Layer 2 is what catches those. Neither layer is decoration.
#
# WHY SESSIONS GET FILTERED
#   Several apps on this Mac drive Claude themselves, and their runs land in
#   ~/.claude/projects looking exactly like your chats. The personal-plaud app
#   sends every recording through Claude one prompt at a time, so its titles are
#   the CONTENTS of your recordings, not your work -- that is a leak as well as
#   noise. The Room's agents greet each other in scratch directories. Those get
#   filtered out, and the count of what was filtered is printed so nothing is
#   dropped silently.

set -uo pipefail

VERSION="2"

# --- Layer 2: what counts as the job, by wording ----------------------------
# Matched against LOWERCASED free text. Deliberately over-broad: a redacted line
# announces itself, a leaked one does not.
#
# NOTE ON \b -- DO NOT PUT ONE HERE. This pattern reaches awk through `-v`,
# which processes backslash escapes, so `\b` arrives as a literal backspace
# byte (0x08) and the term silently never matches. Review caught exactly that:
# `\bphi\b` and `\bicd\b` were dead, and "PHI was exposed in the report" printed
# unredacted. Terms needing a word boundary go in JOB_BOUNDED, which gets an
# explicit character-class boundary instead.
JOB_FREE='optimu|optum|hipaa|patient|recoupment|mastersheet|superbill|jasper|clearinghouse|ac report|ac export|revenue cycle|claims department|medical billing|explanation of benefits'
JOB_BOUNDED='phi|icd|cpt|npi|eob|a/r|aging|denials?|payers?|remit|billing|claims?|copay|deductible'
JOB_TEXT_RE="($JOB_FREE)|(^|[^a-z0-9])($JOB_BOUNDED)([^a-z0-9]|\$)"

WITHHELD='[a line about your work was withheld here on purpose]'

# Repos whose ONE-SHOT Claude sessions are the app talking to itself, not you.
# (personal-plaud runs 18 models against its own repo directory.)
AI_PIPELINE_REPOS=("personal-plaud")

# Directory fragments that are scratch space for robots, never your work.
SCRATCH_FRAGMENTS=("the-room/data/scratch" "the-room-teamtest-" "the-room-data-scratch-" "/T/the-room-")

# Session titles that are automation chatter.
ROBOT_TITLE_RE='^(Greet the room|Acknowledge session|Auto-pull new Plaud recordings|Scheduled room setup)'

# ---------------------------------------------------------------------------
# Date handling (BSD date -- this is macOS)
# ---------------------------------------------------------------------------
DAY="${1:-$(date -v-1d +%Y-%m-%d)}"
if ! [[ "$DAY" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
	echo "Give the day as YYYY-MM-DD (or no argument at all for yesterday). Got: $DAY" >&2
	exit 2
fi
NEXT=$(date -j -v+1d -f '%Y-%m-%d' "$DAY" '+%Y-%m-%d' 2>/dev/null) || {
	echo "That is not a real date: $DAY" >&2
	exit 2
}
PRETTY=$(date -j -f '%Y-%m-%d' "$DAY" '+%A, %B %-d, %Y')
DAY_EPOCH=$(date -j -f '%Y-%m-%d' "$DAY" '+%s')
FROM="$DAY 00:00:00"
TO="$NEXT 00:00:00"

TMP_OUT=$(mktemp -t dailybrief) || {
	echo "Could not make a scratch file. Nothing was collected." >&2
	exit 3
}
trap 'rm -f "$TMP_OUT"' EXIT INT TERM

have_jq=1
command -v jq >/dev/null 2>&1 || have_jq=0

# g -- every git read in this script goes through here, so the read-only and
# no-locking guarantees are made in exactly one place.
g() { git --no-optional-locks "$@"; }

# nlines -- count non-empty lines on stdin, always printing a bare integer.
# (`grep -c` exits 1 on zero matches, which turns a `|| echo 0` fallback into
# the two-line string "0\n0" and then into an "integer expression expected"
# error later. This avoids that whole class of bug.)
nlines() { grep -c . 2>/dev/null || true; }

# plural <n> <singular> <plural> -- so the brief never says "1 commits".
plural() { if [ "$1" -eq 1 ]; then echo "$2"; else echo "$3"; fi; }

# scrub -- LAYER 2. A filter: any line mentioning the job is replaced, not
# dropped, so the redaction is visible rather than silent.
scrub() {
	awk -v re="$JOB_TEXT_RE" -v mark="$WITHHELD" '{
		if (tolower($0) ~ re) {
			match($0, /^[ \t]*/)
			print substr($0, 1, RLENGTH) mark
		} else { print }
	}'
}

# Captured once so is_job_path can restore nocasematch without a subshell.
NOCASE_RESTORE=$(shopt -p nocasematch)

# is_job_path <path> -- LAYER 1. True if any component of the path is the job.
# Pure shell on purpose: this is called for every directory in every session
# transcript, and a `tr | grep` pipeline here cost minutes of wall clock.
# `nocasematch` is what makes it case-insensitive, which matters because this
# disk is case-insensitive and both `OptimuMedicine` and `optimumedicine`
# resolve to the same real folder.
is_job_path() {
	local r=1
	[ -n "${1:-}" ] || return 1
	shopt -s nocasematch
	if [[ "$1" =~ (^|/)((new|old)[[:space:]_-]*)?optimu[[:space:]_-]*medicine[^/]*(/|$) ]] ||
		[[ "$1" =~ (^|/)2\.[[:space:]]*optimu[[:space:]_-]*medicine[^/]*(/|$) ]] ||
		[[ "$1" =~ (^|/)om(/|$) ]]; then
		r=0
	fi
	# Put nocasematch back exactly as the caller had it, without forking a
	# subshell -- this runs once per distinct directory in every transcript.
	$NOCASE_RESTORE
	return "$r"
}

# pretty_name <repo path> -- the name Anthony uses, not the repo slug.
pretty_name() {
	local b
	b=$(basename "$1")
	case "$b" in
	preaching) echo "Preaching Partner" ;;
	personal-plaud) echo "Personal Plaud" ;;
	personal-flow) echo "Personal Flow" ;;
	worship-duty-app) echo "Worship Duty" ;;
	morning-prayer-app) echo "Morning Prayer" ;;
	academy-quiz-app) echo "Academy Quiz" ;;
	study-room-scheduler) echo "Study Rooms" ;;
	bible-study-contact-tracker) echo "Bible Study Tracker" ;;
	church-data-backup) echo "Church Data Backup" ;;
	ai-usage-dashboard) echo "AI Usage Dashboard" ;;
	waple-to-apple-music) echo "WAPLE to Apple Music" ;;
	website-to-word) echo "Website to Word" ;;
	video-transcriber) echo "Video Transcriber" ;;
	watchman) echo "The Watchman" ;;
	the-room) echo "The Room" ;;
	season-map) echo "Season Map" ;;
	speakers-forge) echo "Speaker's Forge" ;;
	exhibition-tours) echo "Exhibition Tours" ;;
	education-recaps) echo "Education Recaps" ;;
	file-organizer) echo "File Organizer" ;;
	email-cleaner) echo "Email Cleaner" ;;
	claude-chat-archive) echo "Chat Archive" ;;
	lv-mission-app) echo "LV Mission" ;;
	lv-zion-service) echo "LV Zion Service" ;;
	monetization-plan) echo "Monetization Plan" ;;
	new-song-app) echo "New Song (retired)" ;;
	wm-groupme-prayer-post) echo "GroupMe Prayer Post" ;;
	wm-preaching-signal-poll) echo "Signal Preaching Poll" ;;
	church-announcements) echo "Church Announcements" ;;
	song-ingest) echo "Song Ingest" ;;
	*) echo "$b" ;;
	esac
}

# ---------------------------------------------------------------------------
# Which repos to look at
# ---------------------------------------------------------------------------
REPOS=()
for d in "$HOME"/Projects/*/ "$HOME/tools/church-announcements" "$HOME/tools/song-ingest"; do
	d="${d%/}"
	[ -d "$d/.git" ] || continue
	case "$(basename "$d")" in the-room-teamtest-*) continue ;; esac
	REPOS+=("$d")
done
SUPERREPO="$HOME/Projects" # the index repo -- harvested separately, never counted per-project

echo "=== MORNING BRIEF FACT SHEET (collector v$VERSION) ==="
echo "Day covered : $PRETTY  [$DAY 00:00 to $NEXT 00:00, local time]"
echo "Collected at: $(date '+%Y-%m-%d %H:%M %Z')"
echo "Repos looked at: ${#REPOS[@]} project repos, plus the ~/Projects index repo (counted separately)"
echo "Anywhere you see \"$WITHHELD\", that is the job-folder filter doing its job. It is not an error."
[ "$have_jq" -eq 1 ] || echo "WARNING: jq is not installed -- section 3 (session titles) will be empty."
echo

# ---------------------------------------------------------------------------
# 1. Commits per project
# ---------------------------------------------------------------------------
echo "--- 1. COMMITS BY PROJECT ---"
ACTIVE_REPOS=()
active_count=0
job_commits=0
for r in ${REPOS[@]+"${REPOS[@]}"}; do
	subjects=$(g -C "$r" log --all --no-merges --since="$FROM" --until="$TO" --format='%h %s' 2>/dev/null)
	[ -n "$subjects" ] || continue
	n=$(printf '%s\n' "$subjects" | nlines)
	ACTIVE_REPOS+=("$r")
	name=$(pretty_name "$r")
	if is_job_path "$r"; then
		# Count only, and folded into one job total below. No name, no subject.
		job_commits=$((job_commits + n))
		continue
	fi
	active_count=$((active_count + 1))
	echo "* $name ($n $(plural "$n" commit commits))"
	printf '%s\n' "$subjects" | scrub | sed 's/^/    /'
done
if [ "$active_count" -eq 0 ]; then
	echo "(no project repo had a commit on $DAY)"
fi
echo
echo "Projects with commits: $active_count"
echo

# ---------------------------------------------------------------------------
# 2. Headlines from the index repo (plain-language, written for humans)
# ---------------------------------------------------------------------------
echo "--- 2. HEADLINES (from the ~/Projects index repo -- excluded from the counts above) ---"
super_all=$(g -C "$SUPERREPO" log --all --no-merges --since="$FROM" --until="$TO" --format='%s' 2>/dev/null)
super_n=$(printf '%s\n' "$super_all" | nlines)
headlines=$(printf '%s\n' "$super_all" | grep -v '^Backup:' | grep . || true)
head_n=$(printf '%s\n' "$headlines" | nlines)
echo "Index-repo commits on $DAY: $super_n total -- $head_n describe real work, $((super_n - head_n)) were automatic saves"
if [ -n "$headlines" ]; then
	printf '%s\n' "$headlines" | scrub | sed 's/^/  - /'
else
	echo "  (none -- nothing was described in plain language yesterday)"
fi
echo

# ---------------------------------------------------------------------------
# 3. What you and Claude worked on
# ---------------------------------------------------------------------------
echo "--- 3. WHAT YOU AND CLAUDE WORKED ON (session titles) ---"
if [ "$have_jq" -eq 1 ] && [ -d "$HOME/.claude/projects" ]; then
	kept=0
	f_robot=0
	f_scratch=0
	f_pipeline=0
	f_job=0
	f_blank=0
	: >"$TMP_OUT"
	# -maxdepth 2 keeps us to real sessions: subagent transcripts live one level
	# deeper in */subagents/ and are not your work.
	while IFS= read -r f; do
		case "$f" in */subagents/*) continue ;; esac
		title=""
		cwd=""
		turns=0
		touched_job=0
		# A session's directory can change mid-conversation. Review found ten real
		# sessions that START in ~/Projects and later move into the job folder, so
		# checking only the first cwd let their titles through. Every cwd counts --
		# but each DISTINCT one only needs checking once, and a transcript can hold
		# tens of thousands of records.
		seen_cwds=$'\n'

		while IFS=$'\t' read -r tag val; do
			case "$tag" in
			T) title="$val" ;;
			C)
				[ -n "$cwd" ] || cwd="$val"
				# Newline-delimited, not pipe-delimited: a "|" inside a real
				# directory name would make a later job cwd match as
				# already-seen and skip its check entirely.
				case "$seen_cwds" in
				*$'\n'"$val"$'\n'*) ;;
				*)
					seen_cwds="$seen_cwds$val"$'\n'
					is_job_path "$val" && touched_job=1
					;;
				esac
				;;
			U) turns=$((turns + 1)) ;;
			esac
		done < <(jq -Rr '(fromjson?) as $o | [
                (if ($o|type)=="object" and ($o|has("aiTitle")) and (($o.aiTitle|type)=="string")
                 then "T\t\($o.aiTitle)" else empty end),
                (if ($o|type)=="object" and (($o.cwd|type)=="string")
                 then "C\t\($o.cwd)" else empty end),
                (if ($o|type)=="object"
                    and ($o.type=="user")
                    and ($o.isSidechain != true)
                    and ((($o.message.content|type)=="string")
                         or ((($o.message.content|type)=="array")
                             and ((($o.message.content[0].type)//"")=="text")))
                 then "U\t" else empty end)
              ] | .[]' "$f" 2>/dev/null)

		[ -n "$title" ] || {
			f_blank=$((f_blank + 1))
			continue
		}
		# Layer 1: the session went anywhere near the job. Also catch it by the
		# transcript directory's own slug, which encodes the folder name.
		slug="${f%/*}"
		slug="${slug##*/}"
		if [ "$touched_job" -eq 1 ] || is_job_path "/${slug//-//}"; then
			f_job=$((f_job + 1))
			continue
		fi
		# Robot chatter by title.
		if printf '%s' "$title" | grep -Eq "$ROBOT_TITLE_RE"; then
			f_robot=$((f_robot + 1))
			continue
		fi
		# Scratch directories.
		skip=0
		for frag in "${SCRATCH_FRAGMENTS[@]}"; do
			case "$cwd" in *"$frag"*)
				skip=1
				break
				;;
			esac
		done
		if [ "$skip" -eq 1 ]; then
			f_scratch=$((f_scratch + 1))
			continue
		fi
		# An app's own AI pipeline: one-shot runs inside its own repo.
		skip=0
		for pr in "${AI_PIPELINE_REPOS[@]}"; do
			if [ "$turns" -le 1 ] && case "$cwd" in *"/$pr" | *"/$pr"/*) true ;; *) false ;; esac then
				skip=1
				break
			fi
		done
		if [ "$skip" -eq 1 ]; then
			f_pipeline=$((f_pipeline + 1))
			continue
		fi

		short="${cwd/#$HOME\//~/}"
		printf '%s\t%s\t%s\n' "$turns" "$short" "$title" >>"$TMP_OUT"
		kept=$((kept + 1))
	done < <(find "$HOME/.claude/projects" -maxdepth 2 -name '*.jsonl' -newermt "$FROM" ! -newermt "$TO" 2>/dev/null)

	if [ "$kept" -gt 0 ]; then
		# Longest conversations first -- those are the ones that were real work.
		# Layer 2 runs over the title AND the path before either is printed.
		sort -t$'\t' -k1,1nr "$TMP_OUT" | while IFS=$'\t' read -r t c ti; do
			printf '  [%s %s] %s\n            %s\n' "$t" "$(plural "$t" turn turns)" "$ti" "$c"
		done | scrub
	else
		echo "  (no real sessions on $DAY)"
	fi
	echo
	echo "Sessions kept: $kept   Filtered out: robots $f_robot, scratch dirs $f_scratch, app AI pipeline $f_pipeline, job folder $f_job, untitled $f_blank"
else
	echo "  (skipped -- jq missing or ~/.claude/projects not found)"
fi
echo

# ---------------------------------------------------------------------------
# 4. Loose ends -- unsaved and unpushed work
# ---------------------------------------------------------------------------
echo "--- 4. LOOSE ENDS (unsaved / not on GitHub) ---"
echo "(This is the authoritative list. The Watchman line underneath is a cross-check"
echo " from its own run at a different time of day -- if the two disagree, trust this.)"
loose=0
job_loose=0
for r in ${ACTIVE_REPOS[@]+"${ACTIVE_REPOS[@]}"} "$SUPERREPO"; do
	dirty=$(g -C "$r" status --porcelain 2>/dev/null | nlines)
	ahead=$(g -C "$r" rev-list --count '@{u}..HEAD' 2>/dev/null || echo "")
	if is_job_path "$r"; then
		# No name, no branch, no counts that identify it. Just that it exists.
		if [ "$dirty" -gt 0 ] || [ -z "$ahead" ] || [ "$ahead" -gt 0 ]; then
			job_loose=$((job_loose + 1))
		fi
		continue
	fi
	branch=$(g -C "$r" rev-parse --abbrev-ref HEAD 2>/dev/null)
	name=$(pretty_name "$r")
	[ "$r" = "$SUPERREPO" ] && name="The project index (~/Projects)"
	msgs=()
	[ "$dirty" -gt 0 ] && msgs+=("$dirty $(plural "$dirty" change changes) never saved")
	if [ -z "$ahead" ]; then
		if g -C "$r" remote 2>/dev/null | grep -q .; then
			msgs+=("its branch '$branch' has never been pushed to GitHub")
		else
			msgs+=("no GitHub backup at all -- this repo has no remote")
		fi
	elif [ "$ahead" -gt 0 ]; then
		msgs+=("$ahead $(plural "$ahead" commit commits) not pushed to GitHub")
	fi
	if [ "${#msgs[@]}" -gt 0 ]; then
		joined=$(
			IFS='|'
			echo "${msgs[*]}"
		)
		printf '* %s -- %s\n' "$name" "${joined//|/, }" | scrub
		loose=$((loose + 1))
	fi
done
[ "$loose" -eq 0 ] && echo "(nothing loose in the projects that were touched on $DAY)"
[ "$job_loose" -gt 0 ] && echo "* Work: $job_loose folder(s) have something unsaved or unpushed. Details withheld on purpose."
echo
echo "Cross-check -- the Watchman's own 'Not saved' line (different run time, may disagree):"
grep -A3 '^Not saved:' "$HOME/Projects/watchman/data/last-report.txt" 2>/dev/null | scrub | sed 's/^/  /' ||
	echo "  (the Watchman has not reported an unsaved list)"
echo

# ---------------------------------------------------------------------------
# 5. Waiting on you -- FINISH-LINE.md
# ---------------------------------------------------------------------------
FL="$HOME/Projects/docs/FINISH-LINE.md"
echo "--- 5. WAITING ON YOU (docs/FINISH-LINE.md) ---"
if [ -f "$FL" ]; then
	echo "The one flagged as next -- its heading, then its own words, so the brief can"
	echo "give real steps instead of inventing them:"
	awk '/^## .*Do this next/{f=1;next} /^## /{f=0} f && NF' "$FL" | sed -e 's/^> //' -e 's/^>$//' | scrub | sed 's/^/  | /'
	echo
	echo "Tier 1 -- genuinely small finishes (heading, with its time estimate):"
	grep -E '^### [0-9]+\. ' "$FL" | scrub | sed 's/^### /  /'
	echo
	echo "Tier 2 (real projects, not one step) rows: $(awk '/^## Tier 2/{f=1;next} /^## /{f=0} f && /^\| \*\*/{n++} END{print n+0}' "$FL")"
	echo "Tier 3 (researched, unbuilt) rows:         $(awk '/^## Tier 3/{f=1;next} /^## /{f=0} f && /^\| /{n++} END{print (n>1?n-1:0)}' "$FL")"
else
	echo "(FINISH-LINE.md not found at $FL)"
fi
echo

# ---------------------------------------------------------------------------
# 6. Waiting on you -- per-project handoffs
# ---------------------------------------------------------------------------
echo "--- 6. WAITING ON YOU (per-project handoff docs) ---"
HANDOFF_RE='^#{1,3} .*(What Anthony (still )?needs|Remaining|Still[- ]pending|Pending|Blockers?|Gates?|Outstanding)'
# Retired projects still carry a handoff full of steps that were true when the
# project was alive. Listing those as "waiting on you" invents work: new-song-app
# was merged into worship-duty-app and the project index says to leave it alone,
# so its production steps will never be done and should never be asked for.
# Add a folder name here when a project is retired or merged.
RETIRED_PROJECTS='new-song-app'
is_retired_path() {
	for r in $RETIRED_PROJECTS; do
		case "$1" in "$HOME/Projects/$r/"*) return 0 ;; esac
	done
	return 1
}
hskipped=0
hcount=0
while IFS= read -r h; do
	is_job_path "$h" && continue
	if is_retired_path "$h"; then
		hskipped=$((hskipped + 1))
		continue
	fi
	hits=$(grep -En "$HANDOFF_RE" "$h" 2>/dev/null | head -4)
	[ -n "$hits" ] || continue
	proj=$(pretty_name "$(dirname "$(dirname "$h")")")
	case "$h" in */docs/*) : ;; *) proj=$(pretty_name "$(dirname "$h")") ;; esac
	printf '* %s -- %s\n' "$proj" "${h/#$HOME\//~/}" | scrub
	printf '%s\n' "$hits" | sed -E 's/^[0-9]+:#+ /    - /' | scrub
	hcount=$((hcount + 1))
done < <(find "$HOME/Projects" -maxdepth 3 -iname 'HANDOFF*.md' -not -path '*/node_modules/*' 2>/dev/null | sort)
grep -rl 'ACTIVATION PENDING' "$HOME/Projects"/*/docs/*.md 2>/dev/null | while IFS= read -r p; do
	is_job_path "$p" && continue
	is_retired_path "$p" && continue
	echo "* ACTIVATION PENDING found in ${p/#$HOME\//~/}" | scrub
done
[ "$hcount" -eq 0 ] && echo "(no handoff doc lists a pending item)"
echo "Handoff docs with pending headings: $hcount"
[ "$hskipped" -gt 0 ] && echo "Skipped $hskipped handoff doc(s) belonging to retired projects: $RETIRED_PROJECTS"
echo

# ---------------------------------------------------------------------------
# 7. Overnight health -- the Watchman
# ---------------------------------------------------------------------------
echo "--- 7. OVERNIGHT HEALTH (the Watchman's last report) ---"
WM="$HOME/Projects/watchman/data/last-report.txt"
if [ -f "$WM" ]; then
	wm_when=$(date -r "$WM" '+%Y-%m-%d %H:%M')
	wm_day=$(date -r "$WM" '+%Y-%m-%d')
	echo "Report file last written: $wm_when"
	if [ "$wm_day" != "$DAY" ]; then
		echo "NOTE: that is $wm_day, not $DAY. This is the CURRENT state of the Mac, not"
		echo "      how it was on the day being briefed. Say 'this morning', not 'overnight'."
	fi
	scrub <"$WM" | sed 's/^/  /'
else
	echo "  (no Watchman report at $WM -- that itself is worth saying out loud)"
fi
echo

# ---------------------------------------------------------------------------
# 8. Plans in flight
# ---------------------------------------------------------------------------
echo "--- 8. PLANS IN FLIGHT (multi-phase builds touched on $DAY) ---"
pcount=0
job_plans=0
while IFS= read -r p; do
	title=$(grep -m1 '^# ' "$p" 2>/dev/null | sed 's/^# //')
	last=$(awk '/^## Build log/{f=1;next} f && NF && $0 !~ /^\*/ {l=$0} END{print l}' "$p")
	# A whole plan can be about the job even when its filename is a random slug.
	# If any of its three visible strings mentions the job, the plan is withheld
	# entirely rather than printed with one line blanked out.
	if printf '%s\n%s\n%s\n' "$(basename "$p")" "$title" "$last" | scrub | grep -qF "$WITHHELD"; then
		job_plans=$((job_plans + 1))
		continue
	fi
	pcount=$((pcount + 1))
	printf '* %s\n' "$(basename "$p")"
	[ -n "$title" ] && printf '    plan: %s\n' "$title"
	[ -n "$last" ] && printf '    last build-log line: %s\n' "$last"
done < <(find "$HOME/.claude/plans" -maxdepth 1 -name '*.md' -newermt "$FROM" ! -newermt "$TO" 2>/dev/null | sort)
[ "$pcount" -eq 0 ] && echo "(no plan file was touched on $DAY)"
[ "$job_plans" -gt 0 ] && echo "($job_plans work-related plan(s) also moved -- withheld on purpose)"
echo

# ---------------------------------------------------------------------------
# 9. The job -- ONE COUNT. Never a folder name, never a filename.
# ---------------------------------------------------------------------------
echo "--- 9. YOUR WORK (one count, and nothing else) ---"
job_files=0
job_present=0
for j in "$HOME/Projects/NEW OPTIMUMEDICINE" "$HOME/Projects/OptimuMedicine"; do
	[ -d "$j" ] || continue
	job_present=1
	n=$(find "$j" -type f ! -name '.*' -newermt "$FROM" ! -newermt "$TO" 2>/dev/null | nlines)
	job_files=$((job_files + n))
done
if [ "$job_present" -eq 1 ]; then
	echo "* $job_files work $(plural "$job_files" file files) changed on $DAY, across $job_commits work $(plural "$job_commits" commit commits)."
else
	echo "* (no work folder found on this Mac)"
fi
echo "(One number, deliberately. Those folders hold real patient data, and this fact"
echo " sheet becomes a brief that is archived and pushed to GitHub. Report the number"
echo " or nothing -- never a folder name, a filename, or what the work was about.)"
echo

# ---------------------------------------------------------------------------
# 10. Date checks
# ---------------------------------------------------------------------------
echo "--- 10. DATE CHECKS ---"
if [ -f "$FL" ]; then
	checked=$(grep -m1 -o 'Last checked against the real Mac: [A-Z][a-z]* [0-9]\{1,2\}, [0-9]\{4\}' "$FL" | sed 's/^.*Mac: //')
	if [ -n "$checked" ]; then
		ce=$(date -j -f '%B %d, %Y' "$checked" '+%s' 2>/dev/null || date -j -f '%B %e, %Y' "$checked" '+%s' 2>/dev/null || echo "")
		if [ -n "$ce" ]; then
			age=$(((DAY_EPOCH - ce) / 86400))
			if [ "$age" -lt 0 ]; then
				echo "* FINISH-LINE.md was last checked on $checked, which is AFTER $DAY. You are looking at an old day; its list describes a later state of the Mac."
			elif [ "$age" -gt 14 ]; then
				echo "* STALE: FINISH-LINE.md was last checked against the real Mac on $checked -- $age days before $DAY. Its list may no longer be true."
			else
				echo "* FINISH-LINE.md last checked against the real Mac on $checked ($age days before $DAY) -- fresh enough."
			fi
		else
			echo "* Could not read the FINISH-LINE check date ('$checked')."
		fi
	else
		echo "* FINISH-LINE.md does not say when it was last checked against the real Mac."
	fi

	# "Watch this date" entries within 3 days of the day being briefed.
	awk '/^## Watch this date/{f=1;next} /^## /{f=0} f && NF' "$FL" | grep -o '^\*\*[A-Z][a-z]* [0-9]\{1,2\}, [0-9]\{4\}\*\*' | sed 's/\*\*//g' | while IFS= read -r wd; do
		we=$(date -j -f '%B %d, %Y' "$wd" '+%s' 2>/dev/null || date -j -f '%B %e, %Y' "$wd" '+%s' 2>/dev/null || echo "")
		[ -n "$we" ] || continue
		delta=$(((we - DAY_EPOCH) / 86400))
		if [ "$delta" -ge -3 ] && [ "$delta" -le 3 ]; then
			if [ "$delta" -eq 0 ]; then
				echo "* DATE DUE TODAY: $wd -- see 'Watch this date' in FINISH-LINE.md"
			elif [ "$delta" -gt 0 ]; then
				echo "* DATE COMING UP in $delta day(s): $wd -- see 'Watch this date' in FINISH-LINE.md"
			else
				echo "* DATE JUST PASSED ($((-delta)) day(s) ago): $wd -- check that it actually happened. See 'Watch this date' in FINISH-LINE.md"
			fi
		fi
	done
fi
echo

# ---------------------------------------------------------------------------
# 11. Fleet (Workflow Prune 2, Lane 1)
# ---------------------------------------------------------------------------
# Read-only per rule 1: only ever reads FLEET_STATUS_FILE, never writes it,
# and the one date computation below (generated_at's age) is a pure read
# through python3, no writes. FLEET_STATUS_FILE defaults to the real
# fleet-health.sh output; the env var exists so a test can point this at a
# fixture instead of touching ~/Automation.
#
# Ruling 1 (decisions/2026-09-10T15-45Z-L0-rulings.md) supersedes this
# section's original behavior: the block used to be skipped entirely,
# byte-identical to before it existed, when the status file was absent. A
# silent fleet-health checker must not go unreported, so the block now
# always prints, with a one-line exception when the status file is absent
# and another when it is present but stale (its own checker has not run in
# over 26 hours). Ruling 11 keeps the rest of the contract: exceptions only,
# one line per job that is not ok, one summary line when every job is ok.
FLEET_STATUS_FILE="${FLEET_STATUS_FILE:-$HOME/Automation/fleet-status.json}"
echo "## Fleet"
if [ ! -f "$FLEET_STATUS_FILE" ]; then
	echo "* fleet-health has never run, or its status file is absent."
elif [ "$have_jq" -ne 1 ]; then
	echo "  (skipped -- jq missing, cannot read $FLEET_STATUS_FILE)"
else
	generated_at=$(jq -r '.generated_at // empty' "$FLEET_STATUS_FILE" 2>/dev/null)
	if [ -n "$generated_at" ]; then
		gen_epoch=$(python3 -c "
import sys
from datetime import datetime, timezone
text = sys.argv[1].strip().replace('Z', '+00:00')
try:
    dt = datetime.fromisoformat(text)
except ValueError:
    sys.exit(1)
if dt.tzinfo is None:
    dt = dt.replace(tzinfo=timezone.utc)
print(int(dt.astimezone(timezone.utc).timestamp()))
" "$generated_at" 2>/dev/null)
		if [ -n "$gen_epoch" ]; then
			now_epoch=$(date -u +%s)
			age_seconds=$((now_epoch - gen_epoch))
			if [ "$age_seconds" -gt 93600 ]; then
				echo "* fleet-health has not run since $generated_at" | scrub
			fi
		fi
	fi
	not_ok_count=$(jq '[.jobs[] | select(.state != "ok" and .state != "unloaded")] | length' "$FLEET_STATUS_FILE" 2>/dev/null)
	monitored_count=$(jq '[.jobs[] | select(.state != "unloaded")] | length' "$FLEET_STATUS_FILE" 2>/dev/null)
	if [ -n "$not_ok_count" ] && [ "$not_ok_count" -gt 0 ] 2>/dev/null; then
		jq -r '.jobs[] | select(.state != "ok" and .state != "unloaded") | "* " + .label + ": " + .state' "$FLEET_STATUS_FILE" 2>/dev/null | scrub
	elif [ -n "$monitored_count" ]; then
		echo "* All $monitored_count fleet $(plural "$monitored_count" job jobs) ok."
	else
		echo "* Could not read $FLEET_STATUS_FILE."
	fi
fi
echo

echo "=== END OF FACT SHEET ==="
