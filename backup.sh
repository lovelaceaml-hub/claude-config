#!/bin/bash
# Backs up Anthony's Claude + Codex operating system. Safe to run anytime.
#
# Your rules live in two separate GitHub repos, because the skills folder was
# already its own repo before this backup existed:
#
#   ~/.claude         -> claude-config   (policy, adapters, settings, and docs)
#   ~/.claude/skills  -> claude-skills   (shared personal skills)
#   ~/Projects        -> projects-index  (the master README listing every project)
#
# This script saves all three, so you never have to think about which is which.
#
# To run it, open Terminal and paste:   ~/.claude/backup.sh

set -euo pipefail

GH="$HOME/.local/bin/gh"
[ -x "$GH" ] || GH="gh"

scan_candidates() {
	local candidate found=0
	while IFS= read -r -d '' candidate; do
		[ -f "$candidate" ] || continue
		if grep -EIlq '(BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY|gh[pousr]_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|ZOOM_(ACCOUNT_ID|CLIENT_ID|CLIENT_SECRET)=|client_secret[[:space:]]*[:=]|password[[:space:]]*[:=])' "$candidate" 2>/dev/null; then
			echo "  !! Refusing to back up a file that looks like it contains a secret: $candidate"
			found=1
		fi
	done < <(git ls-files --modified --others --exclude-standard -z)
	[ "$found" -eq 0 ]
}

backup_one() {
	local dir="$1" name="$2"

	if [ ! -d "$dir/.git" ]; then
		echo "  !! $name: $dir is not backed up at all. Ask Claude about this."
		return 1
	fi

	cd "$dir" || return 1

	# Preview and scan every candidate before changing the Git index.
	if [ -n "$(git status --porcelain)" ]; then
		git add -A --dry-run >/dev/null
		scan_candidates || return 1
		git add -A || return 1
		git diff --cached --check || return 1
		git commit -q -m "Backup: saved changes on $(date '+%B %-d, %Y at %-I:%M %p')" || return 1
		echo "  $name: saved your latest changes"
	else
		echo "  $name: nothing new to save"
	fi

	# Push, even if the save above was a no-op -- an earlier run may have
	# committed without reaching GitHub (e.g. the wifi was off).
	if ! git push -q origin HEAD 2>/dev/null; then
		echo "  !! $name: could not reach GitHub."
		echo "     Your work is saved on this Mac, but NOT yet on GitHub."
		echo "     Usually this means the login expired. Fix it by pasting:"
		echo "       $GH auth login"
		echo "     Then run this script again."
		return 1
	fi

	if [ -n "$(git status --porcelain)" ]; then
		echo "  !! $name: files remain unsaved after the backup attempt."
		return 1
	fi
	if [ "$(git rev-parse HEAD)" != "$(git rev-parse '@{upstream}' 2>/dev/null)" ]; then
		echo "  !! $name: the Mac and GitHub do not point to the same saved version."
		return 1
	fi
	echo "  $name: uploaded to GitHub ✓"
	return 0
}

echo
echo "Backing up your AI operating system..."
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

if [ -x "$HOME/.claude/scripts/audit-ai-system.sh" ]; then
	echo
	echo "Checking the Claude + Codex operating system..."
	if ! "$HOME/.claude/scripts/audit-ai-system.sh"; then
		echo "The backup finished, but the operating-system check found something to review."
	fi
fi
echo
exit "$failed"
