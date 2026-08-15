# Section 12 — Storage overhaul result

**Date:** 2026-08-11
**Lane:** Codex
**Controller:** Sol
**Review:** Native Sol review passed. The required read-only Opus rerun completed
on 2026-08-14 and passed with no corrections; its evidence is recorded under
[Independent re-verification](#independent-re-verification-2026-08-14) below.
Section 13 has not started.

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

## Independent re-verification (2026-08-14)

The required read-only Opus review ran on 2026-08-14 through `claude -p` and
passed. It changed nothing: no file was edited, committed, pushed, moved, or
deleted. Every check below was recomputed from the actual files rather than
read from the earlier report.

Provenance note: the Codex shell that recorded this closeout was logged out of
Claude and therefore did not launch a second rerun. It relied on the attached
2026-08-14 Opus transcript as the review evidence; Section 13 later proved the
Claude CLI was authenticated again with a separate read-only round-trip.

- **All 754 copied items re-hashed.** The 752 Hymns files, the diagnostics zip,
  and the moved PDF each matched the manifest byte count and SHA-256. No
  mismatch, no missing file, and no extra file on the destination side. The
  Hymns folder totals 2,739,798,635 bytes across 752 files in 10 subfolders,
  equal to the manifest total.
- **Classifications confirmed by inspection.** The Hymns inventory is exactly
  452 `.mp3` plus 298 `.m4a` — the recorded 750 audio files — plus `.DS_Store`
  and `READ ME FIRST.txt`. Entries are unique and every entry carries a hash.
  The zip and PDF classifications match across this result, the rollback
  manifest, and `STORAGE-PATHS.json`.
- **Sources absent.** All three Desktop sources are gone; the remaining Desktop
  contents are unrelated.
- **Manifests byte-identical.** The local rollback manifest and the Drive
  recovery manifest are both 168,563 bytes and both hash to
  `b99b72c36290111273294db66449438eeedc47274a752c5b760af3bf05ba60e3`, the value
  recorded above.
- **Protected earlier local version untouched.**
  `/Users/anthony/Documents/Personal/EVIDENCE BOOK 1.pdf` is still 103,647,167
  bytes with SHA-256 `ad650de00982693707eec6dc224af88794a49b09c236055d51584808bca0c22d`
  and its original 2024-03-09 modification time.
- **Drive folder identity confirmed independently.** The mounted
  `Anthony Mac Storage` folder carries the extended attribute
  `com.google.drivefs.item-id` = `1rwJkIJ6hn8zNxh5DsYloB4DNFfuHGTz1`, matching
  the folder URL recorded in this result, the README, the Creation Guide, and
  `STORAGE-PATHS.json`.
- **Git subset confirmed pushed.** `0b375da` in `docs-scout-archive` and
  `8aba76c` in `Automation` are both contained in their `origin/main`. The
  documentation commits `3c67543` (this repository) and `73b363f`
  (`projects-index`) are pushed.
- **Boundaries held.** `/Users/anthony/Documents/Codex` remains local and
  unaltered at 1.4 GB, the other deferred items were not touched, unrelated
  uncommitted work in `~/Projects` was preserved, and no Section 13 artifact
  exists.
