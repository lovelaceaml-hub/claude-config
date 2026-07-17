#!/bin/bash
# Backs up your Claude rules to GitHub. Safe to run anytime, as often as you like.
#
# Your rules live in two separate GitHub repos, because the skills folder was
# already its own repo before this backup existed:
#
#   ~/.claude         -> claude-config   (CLAUDE.md, settings, memory)
#   ~/.claude/skills  -> claude-skills   (your 13 skills)
#   ~/Projects        -> projects-index  (the master README listing every project)
#
# This script saves all three, so you never have to think about which is which.
#
# To run it, open Terminal and paste:   ~/.claude/backup.sh

set -uo pipefail

GH="$HOME/.local/bin/gh"
[ -x "$GH" ] || GH="gh"

backup_one() {
	local dir="$1" name="$2" pushed=0

	if [ ! -d "$dir/.git" ]; then
		echo "  !! $name: $dir is not backed up at all. Ask Claude about this."
		return 1
	fi

	cd "$dir" || return 1

	# Save any new or changed files.
	if [ -n "$(git status --porcelain)" ]; then
		git add -A
		git commit -q -m "Backup: saved changes on $(date '+%B %-d, %Y at %-I:%M %p')"
		echo "  $name: saved your latest changes"
	else
		echo "  $name: nothing new to save"
	fi

	# Push, even if the save above was a no-op -- an earlier run may have
	# committed without reaching GitHub (e.g. the wifi was off).
	if git push -q origin HEAD 2>/dev/null; then
		pushed=1
	else
		echo "  !! $name: could not reach GitHub."
		echo "     Your work is saved on this Mac, but NOT yet on GitHub."
		echo "     Usually this means the login expired. Fix it by pasting:"
		echo "       $GH auth login"
		echo "     Then run this script again."
		return 1
	fi

	[ "$pushed" = 1 ] && echo "  $name: uploaded to GitHub ✓"
	return 0
}

echo
echo "Backing up your Claude rules..."
echo

failed=0
backup_one "$HOME/.claude/skills" "Skills  " || failed=1
backup_one "$HOME/.claude" "Rules   " || failed=1
backup_one "$HOME/Projects" "Index   " || failed=1

echo
if [ "$failed" = 0 ]; then
	echo "Done. Everything is safely on GitHub."
else
	echo "Finished, but something above needs your attention."
fi
echo
exit "$failed"
