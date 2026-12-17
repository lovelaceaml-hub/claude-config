# Automatic design skill updates

## What changes automatically

Publish finished work to the owning repository's main branch. The two tracked packages are `design-pass` from the shared skills repository and `skill/build-polished-apps` from the app design system. Each package has a separate revision. Files elsewhere in either repository do not produce a new release.

- Claude Code and Codex on the Mac discover the same source folders. Those workspaces may see local drafts immediately. Other destinations receive the published version.
- A user LaunchAgent watches the two Git tracking directories and runs at login. It installs the published files in Antigravity's global skills directory as real files. Local edits to a destination are preserved and reported for reconciliation.
- The local Codex task **Sync design skills** checks hourly for newly published versions, including changes from another machine. It refreshes the Git tracking references and handles hosted updates and the existing private backup archives. A local checkout can advance by clean fast-forward only. Conflicts, unexpected sources and unverified packages stop the affected update.
- The hosted account requires a signed-in browser when a package changes. Claude Code's account sync downloads packages. The updater uses the official account interface for uploads. Start a fresh session to use a changed skill. Running conversations can keep the version they started with.

The watcher is local. This device must be awake and signed in, and Codex must be able to run the hosted check. A sleeping Mac or unavailable connection can delay delivery. No task changes an app deployment, accepts a design on the user's behalf or edits other projects.

## Operate and verify

From this checkout, run the following checks. Use the Mac's Python 3 with PyYAML. The tests use temporary repositories and synthetic packages.

```sh
python3 -IB scripts/test_design_skill_sync.py
python3 -IB scripts/install_design_skill_sync.py
python3 -IB scripts/design_skill_sync.py --refresh --verify-account --stage
```

The installer is idempotent. The last command compares the approved source trees, shared paths, Antigravity files and downloaded account versions. It uses Claude Code's built-in `/context` to refresh its own account cache. It never edits that cache. The helper prints one row for each package. The private local status file is under `Library/Application Support/DesignSkillSync` in the user's home folder.

- `localDraft` means the working tree has additional edits. Never upload those files directly. Use the verified archive from `--stage`.
- `pending` means the account or backup check is incomplete. If `claude` is `matches`, skip the browser upload. If `claude` is `upload`, the last acknowledged package is still installed. Confirm the correct personal account and existing skill before updating it through the supported interface. Keep the same skill name. Do not delete, republish to a group, or create another copy.
- `inspect` or `hold` means a comparison was inconclusive or a safety check failed. Verify the signed-in account and compare versions before changing anything. Preserve unexpected edits. Retry transient failures on the next check.
- After an upload, refresh and compare the downloaded files. Verify that the corresponding ZIP in the private backup folder has the expected hash and unchanged access. Only then run `python3 -IB scripts/design_skill_sync.py --ack NAME DIGEST` with the returned name and exact content hash. This refreshes Claude again, rejects a stale receipt and removes verified staging files.

Keep installation settings, account identifiers and backup links in the private task. Reinstalling the LaunchAgent alone does not recreate the Codex task. On a replacement computer, restore the original repositories and their discovery links, confirm the installed baselines, then restore both parts.

## Stop or roll back

Pause **Sync design skills** in Codex Scheduled and run `python3 -IB scripts/install_design_skill_sync.py --remove` to stop the local watcher. Neither action deletes an installed skill. To reverse an unwanted release, publish a reviewed revert on main and verify it through the same process. Never force-reset an active checkout or roll back an unrelated edit.
