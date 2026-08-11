# Section 12 — Storage overhaul result

**Date:** 2026-08-11
**Lane:** Codex
**Controller:** Sol
**Review:** Native Sol review passed; the required read-only Opus rerun is pending because Claude Code is currently logged out. Section 13 has not started.

**Storage:** [Mounted Anthony Mac Storage](</Users/anthony/Library/CloudStorage/GoogleDrive-lovelace.aml@gmail.com/My Drive/Anthony Mac Storage>) · [Google Drive folder](https://drive.google.com/drive/folders/1rwJkIJ6hn8zNxh5DsYloB4DNFfuHGTz1)

## Approved move completed

The approved copy → SHA-256 verification → recovery manifest → source removal
sequence completed for three Desktop candidates. The Drive mount was
available, destination paths were collision-free, and every source and
destination item matched before removal. The per-item classifications remain
explicit below and in the recovery manifest; this result does not broaden
their privacy handling.

| Local source removed | Verified Drive destination | Evidence |
|---|---|---|
| `/Users/anthony/Desktop/Hymns to Share` | `/Users/anthony/Library/CloudStorage/GoogleDrive-lovelace.aml@gmail.com/My Drive/Anthony Mac Storage/Media/Church & Ministry/Hymns to Share` | Classification: media; 750 audio files plus `.DS_Store` and `READ ME FIRST.txt`. 2,739,798,635 bytes; the 752-entry per-file manifest is authoritative. |
| `/Users/anthony/Desktop/Google Drive Diagnostics - 2026-08-03T13.30.01.72-07.00.zip` | `/Users/anthony/Library/CloudStorage/GoogleDrive-lovelace.aml@gmail.com/My Drive/Anthony Mac Storage/Backups/Google Drive Diagnostics/Google Drive Diagnostics - 2026-08-03T13.30.01.72-07.00.zip` | Classification: diagnostic archive; may contain system metadata. 214,487,351 bytes; SHA-256 `4b9e74f51da9145f52b508ebf32b4b5a26bd7f1652278bddbe45cb229242590f` |
| `/Users/anthony/Desktop/EVIDENCE BOOK 1.pdf` | `/Users/anthony/Library/CloudStorage/GoogleDrive-lovelace.aml@gmail.com/My Drive/Anthony Mac Storage/Project Outputs/EVIDENCE BOOK 1.pdf` | Classification: finished artifact; private-mode image-only PDF; treated as private-image content; destination approved by Anthony on 2026-08-11. 103,482,158 bytes; SHA-256 `92a3b542402804492dd7875909d0afd86107c9b9c32a91b9c239339a09422f57` |

The PDF move is an explicit Anthony-approved exception to the local-only
private-image default. The related earlier local version
`/Users/anthony/Documents/Personal/EVIDENCE BOOK 1.pdf`
was not touched; its 103,647,167-byte SHA-256 remains
`ad650de00982693707eec6dc224af88794a49b09c236055d51584808bca0c22d`.

## Recovery and verification

- Local rollback manifest: `/Users/anthony/.claude/backups/section12-storage-20260811/manifest.json`
- Drive recovery manifest: `/Users/anthony/Library/CloudStorage/GoogleDrive-lovelace.aml@gmail.com/My Drive/Anthony Mac Storage/Backups/Section 12 Storage Move Manifest 2026-08-11.json`
- The manifest contains the per-file Hymns inventory, source/destination paths,
  byte counts, SHA-256 values, verification timestamps, and source-removal
  status. The per-file inventory is the independently re-checkable evidence; a
  legacy aggregate field is retained in the rollback manifest for provenance.
  The final local manifest SHA-256 is
  `b99b72c36290111273294db66449438eeedc47274a752c5b760af3bf05ba60e3`.
- Post-removal checks passed: all three sources are absent, all 754 copied
  items still match the manifest, and the related earlier local version remains
  intact.

## Other completed Section 12 work

The approved Git subset was completed separately from this storage move: private
`/Users/anthony/Projects/docs-scout-archive` commit `0b375da` and
`/Users/anthony/Automation` commit `8aba76c` are pushed to their `origin/main`
branches. Their untracked runtime artifacts,
parked branches, and other deferred Section 12 items were not altered here.

## Deliberately deferred

`/Users/anthony/Documents/Codex` remains local pending file-level classification
because it is a mixed 41,703-file session/archive tree. Regenerable caches,
Codex worktrees, `logs_2.sqlite`, parked branches, the-room-teamtest, and
untracked Automation runtime artifacts were not deleted or altered in this
move. Their separate approvals and branch decisions remain Section 12 work;
Section 13 has not begun.
