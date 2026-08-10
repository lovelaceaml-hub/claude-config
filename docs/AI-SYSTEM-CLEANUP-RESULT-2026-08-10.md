# AI System Streamlining — Implementation Result

**Completed:** August 10, 2026

## Outcome

The shared-policy and thin-adapter architecture remains intact. The cleanup
removed obsolete local state, separated current project instructions from dated
history, reduced unused runtime integrations, and rewrote the two private Git
histories that contained retired memory or fixed-credential instructions.

No production credential was rotated, no public application code was changed,
and no LV Zion production deployment occurred.

## Local cleanup

- Claude memory fell from 68 to 56 active Markdown files across seven scopes. Three fully obsolete
  scopes (`New/worship-duty-app`, `OM`, and `untitled-folder`) were removed after
  a 19-file sanitized recovery copy, source SHA-256 manifest, count check, and
  readability check.
- The general `New` scope remains as a non-sensitive legacy project-fact cache;
  its fixed-access rule, provider key, and access-value references were removed.
  The `new-song-app` scope remains because two product preferences still require
  Anthony's choice. Current project documentation outranks both memory scopes.
- Eleven completed Claude workflow records were copied, byte-compared, parsed
  as completed, and removed from the active workflow locations.
- The paused Codex follow-up monitor was copied and byte-compared before removal.
  The weekly review remains paused.
- The two unmanaged Supabase skill folders were removed after their content was
  matched to the installed Supabase plugin. The obsolete nested `.git` directory
  under `/Users/anthony/.agents/skills` was removed after its commits were
  confirmed present in the canonical skills repository.
- Credential-like values were removed from the active LV Zion memory. Live
  secrets and provider configuration were not changed.

Recovery copies are local, permission-restricted, and excluded from Git:

- `/Users/anthony/.claude/backups/memory-cleanup-2026-08-10`
- `/Users/anthony/.claude/backups/workflow-history-2026-08-10`
- `/Users/anthony/.codex/backups/automations/follow-up-monitor-2026-08-10`
- `/Users/anthony/.claude/backups/unmanaged-supabase-skills-2026-08-10`
- `/Users/anthony/.claude/backups/obsolete-agents-skills-dotgit-2026-08-10`

## Project-document reconciliation

- LV Zion now has one compact current contract, one explicit authentication
  history, and a short compatibility redirect at `docs/CODEX-HANDOFF.md`. The
  original July handoff is preserved under `docs/history/`. Current guides use
  username/email plus password for every account; retired PIN, passkey,
  passwordless-link, and step-up flows are fenced as history.
- The oversized LV Zion launch diary in `/Users/anthony/Projects/README.md` was
  replaced by one current-status row.
- Reusable credential values were removed from the Study Rooms guides and from
  shared church-app skills. Production behavior was not changed.
- Personal Plaud is now explicitly the sole active cloud-polling, inbox,
  transcription, cleanup, and filing scheduler. The older Plaud Workflow guides
  are marked historical and retain only MCP registration and the manual-export
  Downloads mover as active responsibilities.
- The hidden Preaching Companion pilot was retained because its files were active
  on August 8; no evidence justified archiving it.

LV Zion documentation is backed up on the non-production branch
`codex/lv-zion-auth-doc-reconciliation` at commit `6a9f529`. That branch also
links Anti-Gravity's project instruction file to the same current `AGENTS.md`
used by Claude and Codex. It was deliberately
not merged into `main`, because `main` auto-deploys the live app.

## Plugin, MCP, and connector cleanup

Stored Codex task events showed actual direct MCP use for Node REPL, Plaud, and
Stitch, plus active Supabase and Vercel use through Codex Apps. There were no
recorded calls for the removed data-suite and duplicate direct servers.

- Removed 16 Codex MCP registrations: the AlloyDB, BigQuery, Bigtable, Cloud SQL,
  Dataproc, Knowledge Catalog, Notebook, Serverless Spark, Spanner, Google
  Developer Knowledge, duplicate direct Supabase, Visualization, Xcode, and
  stale direct Computer Use entries.
- Removed seven Codex plugins/connectors: Data Agent Kit, Zoom, Google Calendar,
  Slack, Cowork plugin management, Cowork productivity, and the duplicate
  Anthropic skills bundle.
- The Computer Use plugin contributes its own active MCP registration, so the
  final Codex MCP set is Computer Use, Node REPL, Plaud, and Stitch.
- Kept Supabase, document/PDF/spreadsheet/presentation tools, browser/Chrome,
  Sites, visualization, Stitch, and the Karpathy guidance plugin.
- Anti-Gravity's active MCP profile was reduced from 13 entries to Context,
  Plaud, and Stitch. Its unused Data Agent Kit plugin was moved to a local
  recovery folder, and the broad trusted-home/gcloud allowance was removed.
- Claude's enabled plugins were not changed because this pass did not produce
  equivalent call evidence for that runtime.

Codex TOML and Anti-Gravity JSON parsed successfully after the changes.

## Git-history rewrite

Both affected repositories were confirmed private before force-push. Each push
used an exact pre-rewrite SHA lease.

- `claude-config`: removed every historical `projects/` object and path. The
  rewritten tip preserved an identical current tree before this report was added.
- `claude-skills`: removed the full prior history of the four affected skill
  files, then restored only their sanitized current forms. Each now appeared in
  exactly one commit before the final inventory refresh.

Clean post-rewrite repository snapshots are stored as AES-256 encrypted bundles
in `/Users/anthony/.claude/backups/git-history-rewrite-2026-08-10`. Both bundles
were decrypted to temporary files, passed `git bundle verify`, and the temporary
plaintext files were deleted. The passphrase was written to and read back from
macOS Keychain under service `ai-system-history-backup-2026-08-10`. The first
backup attempt did not create its Keychain item; the independent reviewer caught
that failure. Its unrecoverable ciphertext was replaced, not retained. No
rollback bundle containing the removed sensitive history is intentionally kept.

A force-push removes the old objects from normal repository history but does not
revoke a credential or guarantee immediate deletion from every GitHub cache.
Any credential still in use must be rotated as its own verified production task.

## Private repository records

- `claude-skills`: rewritten history plus inventory refresh, commit `3034ce9`
- `projects-index`: concise LV Zion row, commit `38b453c`
- `study-room-scheduler`: credential-free docs, commit `3d932e5`
- `personal-plaud`: scheduler ownership, commit `3c6f25f`
- `plaud-workflow`: historical fencing, commit `1ccf635`
- `preaching`: non-production documentation branch, commit `6a9f529`

The unrelated file
`/Users/anthony/Projects/personal-plaud/scripts/export_optimumedicine_notes.py`
was preserved and was not staged or committed.

## Deliberate holds

- Production rotations for GroupMe, legacy Prime Time, Study Rooms, LV Mission,
  or any active fixed credential.
- Anthony's two New Song product-preference decisions.
- The paused weekly-review automation.
- The active hidden Preaching Companion pilot and the daily brief.
- Merging LV Zion documentation into production `main`.
