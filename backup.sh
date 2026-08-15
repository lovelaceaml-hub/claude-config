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
# This script pushes reviewed commits from all three without staging files.
#
# To verify clean trees and push reviewed commits:   ~/.claude/backup.sh
# To push reviewed commits while preserving dirty trees: ~/.claude/backup.sh --push-only

set -euo pipefail

GH="$HOME/.local/bin/gh"
[ -x "$GH" ] || GH="gh"

push_only=0
unsaved_local=0
case "${1:-}" in
	"") ;;
	--push-only) push_only=1 ;;
	*)
		echo "Usage: $0 [--push-only]"
		exit 2
		;;
esac

scan_outgoing_commits() {
	local upstream commit candidate short_commit found=0
	upstream="$(git rev-parse '@{upstream}' 2>/dev/null || true)"
	if [ -z "$upstream" ]; then
		echo "  !! No upstream branch is configured; refusing to push."
		return 1
	fi
	while IFS= read -r commit; do
		short_commit="${commit:0:12}"
		while IFS= read -r -d '' candidate; do
			git cat-file -e "$commit:$candidate" 2>/dev/null || continue
			if git show "$commit:$candidate" 2>/dev/null | grep -EI '(-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|AIza[0-9A-Za-z_-]{30,}|gh[pousr]_[A-Za-z0-9]{20,}|sk-([Pp]roj-)?[A-Za-z0-9_-]{20,}|AKIA[0-9A-Z]{16}|ZOOM_(ACCOUNT_ID|CLIENT_ID|CLIENT_SECRET)[[:space:]]*=|client_secret[[:space:]]*[:=]|password[[:space:]]*[:=])' >/dev/null; then
				echo "  !! Refusing to push a committed file that looks like it contains a secret: $candidate ($short_commit)"
				found=1
			fi
		done < <(git diff-tree --root -m --no-commit-id --name-only --diff-filter=ACMR -r -z "$commit")
	done < <(git rev-list "$upstream"..HEAD)
	[ "$found" -eq 0 ]
}

backup_one() {
	local dir="$1" name="$2"

	if [ ! -d "$dir/.git" ]; then
		echo "  !! $name: $dir is not backed up at all. Ask Claude about this."
		return 1
	fi

	cd "$dir" || return 1

	# Never infer staging scope. An agent must review and commit exact files first.
	if [ -n "$(git status --porcelain)" ]; then
		if [ "$push_only" -eq 1 ]; then
			echo "  $name: local changes remain unstaged and are NOT backed up"
			unsaved_local=1
		else
			echo "  !! $name: local changes are present; refusing to stage them automatically."
			echo "     Ask an agent to review and commit the intended files, or use --push-only"
			echo "     to push existing reviewed commits while leaving these changes local."
			return 1
		fi
	else
		echo "  $name: working tree is clean"
	fi

	# Push, even if the save above was a no-op -- an earlier run may have
	# committed without reaching GitHub (e.g. the wifi was off).
	scan_outgoing_commits || return 1
	if ! git push -q origin HEAD 2>/dev/null; then
		echo "  !! $name: could not reach GitHub."
		echo "     Your work is saved on this Mac, but NOT yet on GitHub."
		echo "     Usually this means the login expired. Fix it by pasting:"
		echo "       $GH auth login"
		echo "     Then run this script again."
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
	if [ "$push_only" -eq 1 ] && [ "$unsaved_local" -eq 1 ]; then
		echo "Done. Reviewed commits are on GitHub. The local changes listed above are NOT backed up."
	else
		echo "Done. Everything is safely on GitHub."
	fi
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
