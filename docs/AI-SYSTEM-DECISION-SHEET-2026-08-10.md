# AI System — Corrected Decision Sheet

**Prepared:** August 10, 2026

**Sources:** [Codex’s complete review](/Users/anthony/.claude/docs/AI-SYSTEM-STREAMLINING-REVIEW.md), Claude’s cleanup report, and a second live Codex verification on August 10.

**Status:** Decisions only. Nothing in this sheet authorizes cleanup, credential rotation, deployment, or deletion until Anthony approves the specific row or approval group.

## Important correction

Do **not** use the earlier instruction “do everything recommended.” That version contained three material errors:

- Deleting the 15 local Stitch skill folders would break Anti-Gravity’s current symlinks.
- `find-skills` is not one of those 15 plugin copies.
- The “abandoned memory folders” row counted eight scopes as seven and included active or general scopes that require separate treatment.

## Already done on August 10

Claude de-duplicated and re-rendered the shared policy, repaired Anti-Gravity’s skill links, scrubbed some active-memory credential values, removed eight duplicate memories, slimmed several large memories, expanded the audit, and backed up the three private repositories. These changes happened before Anthony’s planned manual approval gate; this sheet records that process deviation rather than treating it as new authorization.

Current verification: all three repositories are clean and pushed; the full audit has **0 failures and 5 warnings**. Two warnings are unmanaged Supabase skill folders. Three warnings are online GitHub-privacy checks that the local audit could not perform.

---

## 1. Credential and private-data cleanup

| # | Item | Correct recommendation | Approval |
|---|---|---|---|
| 1.1 | Legacy Prime Time admin passcode stored in `lv-preaching-app.md` memory | **Safe local action:** remove both stored values from memory. **Separate owner decision:** rotate the still-configured passcode in Vercel and `.env.local`; if rotated, verify both locations and the fail-closed legacy surface together. | ☐ Local scrub · ☐ Coordinated rotation |
| 1.2 | GroupMe bot token material exists in old private `claude-config` history | **Do not merely regenerate it.** A safe rotation must regenerate the token, update the deployed secret/configuration, restart or redeploy the live bot, and verify a real test message. No Git-history rewrite is recommended. This is a separate production task requiring explicit approval. | ☐ Rotate safely now · ☐ Defer |
| 1.3 | Fixed-PIN rule and PIN-bearing files in the old `New/` memory scopes | First inventory whether any named PIN is still active. If none is active, delete `feedback-admin-pin-0000.md` and scrub confirmed values from the two project memories. If an active use is found, stop and create a separately approved rotation task: update the provider-managed secret/configuration, deploy or restart, prove the old PIN is rejected and the replacement works, then scrub memory. Inspect `project-new-song-app.md` before editing because the latest scan found PIN wording but did not confirm a stored value. | ☐ Inventory/local scrub · ☐ Approve each active-use rotation separately |
| 1.4 | Greathouse PHI-remediation memory | Keep local and unchanged during this AI cleanup. Trash emptying and login rotation are separate sensitive owner tasks and must not be bundled into memory cleanup or moved to Git/Drive. | Keep |

---

## 2. Skills

| # | Item | Correct recommendation | Approval |
|---|---|---|---|
| 2.1 | The `SKILL.md` files for 15 local Stitch/design skills are byte-identical to installed plugin versions | **Keep the local folders for now.** At least one folder also carries supporting assets, and Anti-Gravity’s 15 working links point directly to these folders, so deleting them would break those skills. Deduplicate per runtime only during the later plugin audit, with a replacement target and fresh Claude/Codex/Anti-Gravity callability tests. | Keep |
| 2.2 | `taste-design`, `design-md`, and `enhance-prompt` overlap the design system | Keep them as specialized helpers. `build-polished-apps` remains the policy-mandated authority. Narrow a trigger only if a real routing collision is reproduced. | Keep |
| 2.3 | `find-skills` | Keep. Its contents are not byte-identical to any installed plugin skill. Review conceptual overlap with built-in discovery separately; it is not covered by row 2.1. | Keep |
| 2.4 | Two unmanaged real folders at `/Users/anthony/Projects/.agents/skills/supabase*` | Both are byte-identical to installed Supabase plugin skills. Verify the plugin skills are callable in a fresh Codex task, then delete only the two unmanaged folders. | ☐ |
| 2.5 | Obsolete `.git` inside `/Users/anthony/.agents/skills` | Remove only that `.git` directory. Its eight commits are already ancestors of the canonical `/Users/anthony/.claude/skills` repository, and the surrounding symlinks stay untouched. | ☐ |
| 2.6 | Repeated docs/backup checklist across policy and three lifecycle skills | Keep the three distinct skills. The next time one is edited, leave the complete checklist in `project-lifecycle`, keep completion evidence in `finish-and-verify`, and replace repeated wording elsewhere with short pointers. | ☐ Adopt rule |

---

## 3. Memory

| # | Item | Correct recommendation | Approval |
|---|---|---|---|
| 3.1 | Memory philosophy | Adopt gradually: project documents hold durable facts; memory stays a small quick-recall cache or pointer. Move facts only when that project is next touched and validate the destination before removing memory. No bulk purge. | ☐ |
| 3.2a | Clearly obsolete scopes: `New`, `New/worship-duty-app`, `OM`, `new-song-app`, and `untitled-folder` | Before deletion, copy every approved source file to `/Users/anthony/.claude/backups/memory-salvage-2026-08-10/` (local and Git-excluded), record the source/copy file count and SHA-256 values in `MANIFEST.sha256`, and verify every copy is readable and matches. Then salvage unique facts into the correct project doc or skill, verify those destinations and rebuilt indexes, retain the local recovery archive, and only then delete the five scopes. The manifest records paths/hashes, never credential values. | ☐ Backup, verify, salvage, then delete |
| 3.2b | Active/history-sensitive scopes: `Family budget` and `optimumedicine` | Do not call these abandoned. Family Budget is active; the old OptimuMedicine folder is history-only but the job continues in `NEW OPTIMUMEDICINE`. Keep until each project receives its own controlled documentation pass. | Keep |
| 3.2c | General `/Users/anthony` memory scope | Review separately. The non-technical preference already lives in shared policy, but any unique current GitHub setup fact must be validated before this scope is removed. | ☐ Review, then decide |
| 3.3 | Active `preaching` memory scope | Keep after row 1.1’s credential scrub. Current project instructions and handoff remain authoritative over memory. | Keep |
| 3.4 | 11 completed Claude workflow-run records | After confirming final artifacts/transcripts exist, move the records to `/Users/anthony/.claude/backups/workflow-history-2026-08-10/`. Keep this local and Git-excluded; delete later only after Anthony confirms the archive is unnecessary. | ☐ Archive locally |

---

## 4. Automations and hidden runtimes

| # | Item | Correct recommendation | Approval |
|---|---|---|---|
| 4.1 | Paused Codex `follow-up-monitor` | Copy its `automation.toml` and `memory.md` to `/Users/anthony/.codex/backups/automations/follow-up-monitor-2026-08-10/`, verify both copies by SHA-256, then delete the paused automation. It used an unintended/empty mailbox and unavailable calendar source. | ☐ Archive, verify, then delete |
| 4.2 | Paused Codex `weekly-review` | Keep paused only if Anthony wants to redesign the idea. If deleting, first copy `automation.toml` and `memory.md` to `/Users/anthony/.codex/backups/automations/weekly-review-2026-08-10/`, verify both copies are readable and match by SHA-256, then delete the paused automation and retain the archive pending Anthony’s later confirmation. | ☐ Keep paused · ☐ Archive, verify, then delete |
| 4.3 | Claude `plaud-auto-pull` scheduled-task definition | Investigate inbox ownership first. Personal Plaud owns transcription, while the older Plaud workflow still owns some download/connector pieces. Do not disable either component until the current end-to-end path is mapped. | ☐ Investigate only |
| 4.4 | Hidden `.runtime/preaching-companion-pilot` | Keep for now. Its database/log files were active on August 8, so it is not proven dead. Archive only after confirming no process, phone link, or owner workflow still uses it. | Keep |
| 4.5 | Claude `daily-brief` | Keep. Briefs exist through August 9. Verify native scheduler registration during a later automation audit without changing the task. | Keep |
| 4.6 | Anti-Gravity MCP configuration variants | Leave unchanged until a dedicated connector audit compares IDE, CLI, and backup profiles. | Keep |

---

## 5. Anthony’s product choices

| # | Choice | Options | Decision |
|---|---|---|---|
| 5.1 | Swipe-left/right tab navigation memory | **Recommended:** delete as one retired app’s preference. Keep universally only if Anthony wants every suitable future app to support it. | ☐ Delete · ☐ Universal preference |
| 5.2 | Tapping the app header returns home | **Recommended:** delete as one retired app’s preference. Keep universally only if Anthony wants this even where the header contains another control or logo action. | ☐ Delete · ☐ Universal preference |
| 5.3 | Weekly-review automation | Same choice as row 4.2: keep it paused for a later redesign, or archive both files with readability/SHA-256 verification before deleting and retain the recovery archive. | ☐ Keep paused · ☐ Archive, verify, then delete |

---

## Deferred—do not do in this cleanup

- Reconcile individual project documents, including LV Zion’s older authentication history.
- Uninstall plugins, MCP servers, or connectors.
- Rewrite Git history.
- Rotate production credentials unless Anthony explicitly approves the coordinated task.
- Empty trash or perform the separate Greathouse remediation steps.

## Safe approval phrases

- **“Approve safe local cleanup”** approves rows **1.1 local scrub, 1.3 inventory and scrub only when no active use remains, 2.4 after callability verification, 2.5, 3.1, 3.2a only after the count/hash recovery gate and verified salvage, 3.4 archive, and 4.1 after verified local archive**. It does not approve production rotations or the product choices in section 5.
- Or approve/skip individual row numbers.
- Rows marked **Keep** need no action.

One writer must apply approved rows. Credential rotations, deletions, and production changes remain separate checkpoints. After any approved cleanup: rebuild memory indexes, render adapters only if canonical policy changes, run the complete audit and fixture tests, inspect the diff, use an independent read-only reviewer, then commit and push only the affected private repositories.
