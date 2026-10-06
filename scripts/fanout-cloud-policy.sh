#!/bin/bash
# fanout-cloud-policy.sh - open one pull request per repository whose
# .claude/rules/anthony-policy.md differs from cloud/cloud-policy.md.
#
# Uses only the GitHub REST API through `gh api` (GraphQL is not needed).
# Never merges. Skips a repository whose file is already current or that
# already has an open sync pull request. Repositories are listed one per line
# in cloud/policy-repos.txt (owner/repo; # starts a comment).
#
# Usage:
#   GH_TOKEN=... scripts/fanout-cloud-policy.sh            open PRs where needed
#   DRY_RUN=1 scripts/fanout-cloud-policy.sh               only report what it would do
#
# With no GH_TOKEN (and no gh login), it prints one line and exits 0, so CI
# stays green before the fan-out token exists.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
POLICY="$ROOT/cloud/cloud-policy.md"
REPOS="$ROOT/cloud/policy-repos.txt"
TARGET=".claude/rules/anthony-policy.md"
DRY_RUN="${DRY_RUN:-0}"

if [ -z "${GH_TOKEN:-}" ] && ! gh auth status >/dev/null 2>&1; then
    echo "fanout: no GH_TOKEN and no gh login; skipping (set the POLICY_FANOUT_TOKEN secret to enable)"
    exit 0
fi

python3 "$HERE/render-cloud-policy.py" --check
version="$(sed -n 's/.*version \([0-9a-f]\{12\}\).*/\1/p' "$POLICY" | head -n 1)"
want_sha="$(git hash-object "$POLICY")"
branch="policy/sync-$version"
content_b64="$(base64 < "$POLICY" | tr -d '\n')"

opened=0
skipped=0
while IFS= read -r line; do
    repo="${line%%#*}"
    repo="$(echo "$repo" | tr -d '[:space:]')"
    [ -n "$repo" ] || continue

    default="$(gh api "repos/$repo" --jq .default_branch)"
    have_sha="$(gh api "repos/$repo/contents/$TARGET?ref=$default" --jq .sha 2>/dev/null || true)"
    if [ "$have_sha" = "$want_sha" ]; then
        echo "fanout: $repo current"
        skipped=$((skipped + 1))
        continue
    fi
    open_count="$(gh api "repos/$repo/pulls?state=open&head=${repo%%/*}:$branch" --jq length)"
    if [ "$open_count" != "0" ]; then
        echo "fanout: $repo already has an open sync PR"
        skipped=$((skipped + 1))
        continue
    fi
    if [ "$DRY_RUN" = "1" ]; then
        echo "fanout: $repo would get a PR (version $version)"
        continue
    fi

    head_sha="$(gh api "repos/$repo/git/ref/heads/$default" --jq .object.sha)"
    gh api "repos/$repo/git/refs" -f ref="refs/heads/$branch" -f sha="$head_sha" >/dev/null 2>&1 || true
    args=(-X PUT "repos/$repo/contents/$TARGET" -f message="Update cloud session policy ($version)" \
        -f content="$content_b64" -f branch="$branch")
    branch_sha="$(gh api "repos/$repo/contents/$TARGET?ref=$branch" --jq .sha 2>/dev/null || true)"
    if [ -n "$branch_sha" ]; then
        args+=(-f sha="$branch_sha")
    fi
    gh api "${args[@]}" >/dev/null
    url="$(gh api "repos/$repo/pulls" -f title="Update cloud session policy" -f head="$branch" \
        -f base="$default" \
        -f body="Re-rendered from claude-config INSTRUCTIONS.md (version $version) by scripts/render-cloud-policy.py. Review and merge; nothing else changes." \
        --jq .html_url)"
    echo "fanout: $repo PR $url"
    opened=$((opened + 1))
done < "$REPOS"

echo "fanout: opened $opened, skipped $skipped"
