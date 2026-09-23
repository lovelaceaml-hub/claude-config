> **COMPLETE 2026-09-22.** All lanes merged and pushed, completion review passed (COMPLETE WITH FOLLOW-UPS), every Lane Z step 5 target verified in the live fleet status. Follow-ups are listed in the final Build log row. Originally **LOCKED 2026-09-22.** Anthony ruled the recommended answer (A) on every question Q1 to Q6 and chose Parallel mode with the coordinator runner. Rulings are in section 5. Implement from this file.

# Stale Fleet Jobs plan

Plan id: `2026-09-10-stale-fleet-jobs`. Written 2026-09-10 (PDT) by Claude Opus 5, from the kickoff at /Users/anthony/.claude/docs/HANDOFF-stale-fleet-jobs-prompt.md. Planning only; nothing was changed while diagnosing.

Goal (added at lock, 2026-09-22): every scheduled job the fleet checker watches reports its true state, and the broken ones (church backup offsite copy, Docs Scout weekly, the three Browser Shield jobs, the WMC Academy pull) work again, with no loss of church data.

Record tree (created 2026-09-22 at lock): /Users/anthony/Projects/docs/runs/2026-09-10-stale-fleet-jobs/ via `bash /Users/anthony/.claude/scripts/new-run-tree.sh /Users/anthony/Projects/docs 2026-09-10-stale-fleet-jobs /Users/anthony/.claude/docs/PLAN-stale-fleet-jobs.md`. Boundary: no confidential or regulated boundary applies. The church backup files are encrypted and no member data, PHI, or credentials enter any record, so the tree is tracked in the Projects repo as usual.

## 1. What is actually wrong (per-job diagnosis)

The health check flagged eight jobs at 2026-09-10T22:44Z. Only four are genuinely broken. Two are false alarms caused by the checker itself, and the remaining two ran on time but reported a problem. No manifest threshold is wrong: the weekly and monthly jobs were flagged for a failed result, not for age.

| Job | Verdict | Evidence |
|---|---|---|
| com.anthony.song-ingest | **Checker bug (not broken)** | Heartbeats every 5 min through 22:40 local. The script writes local time with no zone (`date '+%Y-%m-%d %H:%M:%S'`); the checker reads a zoneless time as UTC (ruling 4), adding exactly 7 hours (420 min). Real age at check time was about 4 min. launchd: 135 runs, last exit 0. Watchman reads the same field as local time and is correct. |
| com.anthony.church-announcements | **Checker bug (not broken)** | Same writer pattern and same 7-hour error (real age about 2 min). launchd: 144 runs, last exit 0. |
| com.anthony.church-data-backup | **Broken (offsite copy)** | Runs nightly at 03:30 on time. All 7 sources back up locally every night. The Google Drive copy has failed on 2026-09-09 and 2026-09-10 with `Unknown system error -11` (macOS EDEADLK, "Resource deadlock avoided"). The failing names are older files such as `daily-2026-08-26-lv-zion-duties.json.enc`, which Drive has turned into online-only (`dataless`) placeholders: 101 of 313 files in `My Drive/Backups/church-data` are dataless. The sync re-reads every Drive copy to compare hashes, and reading a placeholder from a background job fails. The retry fix from 2026-09-01 (commit 407e581) treats this as a busy mount; it is not transient, it is permanent for evicted files. Local rotation is paused and no data is lost, but there has been no verified offsite copy and no backup receipt for two nights. |
| com.anthony.docs-scout-weekly | **Broken (two legs of the archive step)** | Runs every Sunday on time (last 2026-09-06 08:51). Heartbeat `ok:false` on 08-30 and 09-06 because (a) one public YouTube video fails every week: `yt-dlp` 2026.07.04 now needs a JavaScript runtime (`deno` is not installed) and the download returns HTTP 403, and (b) on 09-06 the `rsync` mirror to `My Drive/Docs Scout/Text Archive` failed with `mmap: Resource deadlock avoided`, the same Drive placeholder problem as the backup. Threshold (12000 min on a weekly job) is correct. |
| com.anthony.ai-system-audit | **Working; flagged by design** | Ran on schedule 2026-09-01 10:00. Its heartbeat says `status: attention` because the audit found real items (today's report: Codex trust list has a blanket parent root; claude-config and projects-index have uncommitted work; two warnings). Ruling 4 treats any non-ok status as unhealthy, so it stays flagged until the audit is clean and rerun. Threshold (50400 min on a monthly job) is correct. The 09-01 line predates the new format and has no `ok` key. |
| com.anthony.browser-shield.refresh-archive | **Broken** | Last completed run 2026-09-03 15:00. On 2026-09-06 at 00:15 it crashed with `sqlite3.OperationalError: database is locked`. Since then it has written nothing. |
| com.anthony.browser-shield.refresh-watv-truth | **Broken (silent)** | Last run 2026-09-06 00:16, finished `partial` with 15 failed items. Nothing since. |
| com.anthony.browser-shield.watv-emergency-archive | **Broken** | Last completed network run 2026-08-31 07:10 (new WATV articles have not been archived for 10 days). On 2026-09-06 at 00:15 it crashed on the same locked database. Nothing since. |

**Browser Shield detail.** All three jobs share one SQLite database, `/Users/anthony/Library/Application Support/Browser Shield/emergency-archive.sqlite3`, opened with Python's default 5-second lock wait. On 2026-09-05 the Mac slept from 22:10 to 00:16 (a gap in the 5-minute song-ingest heartbeats proves it); on wake launchd fired the missed jobs together, and two of three crashed on the lock. From 2026-09-07 through 2026-09-10 the Mac was awake all night (song-ingest shows no gap, and the 03:00 and 03:30 jobs ran), yet none of the three wrote a single log line. That silence is **not yet explained**. The two candidates are a macOS permission prompt blocking the 3.13 Python binary from reading Google Drive under launchd, or a run that hung on a Drive placeholder and held its slot until the 2026-09-10 10:35 reboot. The launchd log keeps no record that far back. The first run after the reboot is 2026-09-11 00:10, so Lane C starts by reading that evidence. A second gap: the manifest watches `*.out.log`, but Python logging writes to `*.err.log`, so a crash never touches the watched file.

**Added 2026-09-22 from a read-only silent-failure audit (Anthony approved adding it to this plan).** The health check never flagged either job below: the manifest has no entry for them, and the WMC pull exits 0 when it skips.

| Job | Verdict | Evidence |
|---|---|---|
| com.wmcacademy.filepull | **Broken (silent)** | WatchPaths job, script `/Users/anthony/Library/Scripts/wmc_pull.py` (not in Git). All 20 runs from 2026-09-15 to 2026-09-22 were skipped: comparing app files against the saved copies in `~/Documents/Church & Ministry/WMC Academy` failed with `[Errno 11] Resource deadlock avoided` after its retries, and the script then exits 0 on purpose because it treats this as a transient cloud stall. It is not transient: 31 of the folder's 548 files were online-only (`dataless`) on 2026-09-22, the same placeholder problem as the church backup. Last good run 2026-09-14. No new lesson has reached the app since 2026-09-12, so nothing is lost yet, but the next new lesson would not be copied. Watchman caught the crashes until 2026-09-17 through exit codes, then nothing once they became exit-0 skips. The script's log says Google Drive, but on 2026-09-22 the folder was a real directory under `~/Documents`, which carries File Provider attributes and is linked from iCloud's `Documents` entry, so the provider may be iCloud Desktop & Documents; B3 step 2 confirms. |
| com.family.budget.cloud-backup | **Working, unwatched by the checker** | Saved a backup every day from 2026-09-01 to 2026-09-22 except 09-17 and 09-18 (one network timeout). It writes its own heartbeat (job `family-budget-backup`) and Watchman covers it, but the manifest lists only `com.anthony.*` and `com.lvzion.*` agents. |

**Browser Shield update (2026-09-22).** The roster recheck in `/Users/anthony/Projects/docs/AUTOMATIONS.md` records a different failure from the table above: `refresh-archive` and `refresh-watv-truth` now exit 1 on repeated Google Drive `Resource deadlock avoided` errors, and `watv-emergency-archive` shows no completed run since it was last loaded. Lane C step 1 therefore starts from current evidence, not the 2026-09-06 database lock. The checker still marks all three `ok` because it reads only their log dates.

**Also found, out of scope (reported, not planned):** system load average between 98 and 150 driven by headless Chrome processes; the three audit findings listed above; the Codex default model warning (`gpt-6-astra`); com.anthony.fleet-health itself is installed but has not had its first scheduled run yet (06:40). Added 2026-09-22: Zoom attendance reports have saved nothing since 2026-09-10 because the 7:00 AM Prayer Gathering is paused (Anthony), so no fix; the Claude Chat Archive export reminder fired on every 6-hour run and was fixed separately (claude-chat-archive commit 6469e83); `com.anthony.ai-usage-claude-refresh` has had nothing it can refresh since 2026-08-30, by design and harmless.

## 2. Decisions to rule on (grill)

Each has a recommendation. Nothing material is picked silently.

- **Q1. How to fix the 7-hour clock error.** (A, recommended) The checker reads a time with no zone as this Mac's local time, the same rule Watchman already uses. One file plus its test; it reverses the "UTC assumed" clause of ruling 4, which was wrong about the writers. (B) Change eight job scripts to write UTC. Touches the LV Zion song and announcement tools and six others for no gain.
- **Q2. What to call "ran, but reported a failure".** (A, recommended) Add a separate `failing` state with its own ping wording ("Fleet: <label> failing") so a phone ping says what happened. (B) Keep calling it `stale`.
- **Q3. The monthly audit.** (A, recommended) Split "the audit ran" from "the audit found things": the heartbeat is ok when the audit finished, and findings show as `attention` in the daily brief with no phone ping (the audit already shows its own Mac notification). (B) Keep it red until every finding is fixed and the audit is rerun. Uncommitted work recurs constantly, so B means a red job most months.
- **Q4. Church backup offsite copy.** (A, recommended) Both of: the code stops re-reading Drive copies it has already verified (a local record of name, size, and SHA-256 per verified file; only new or changed files are read back), and you mark the Drive folder `Backups/church-data` as Available offline tonight as a stopgap (about 1.4 GB of Mac disk). (B) Code change only; tonight's 03:30 run fails again. (C) Available offline only; fragile, Drive can drop the setting. Added 2026-09-22: the same ruling covers the WMC Academy pull (B3); its stopgap is keeping the WMC Academy folder downloaded (Keep Downloaded for iCloud, Available offline for Google Drive, whichever provider B3 step 2 confirms).
- **Q5. Which Browser Shield jobs stay.** (A, recommended) Keep the network archive daily so new WATV articles are caught; run the two Word-rebuild jobs weekly (they rebuild thousands of unchanged Word files on Drive every night, which also loads the Drive sync the backup depends on); all three run one at a time under a shared lock. (B) Keep all three daily, fix only the lock. (C) Retire all three because the archive is complete.
- **Q6. The Docs Scout video that fails every week.** (A, recommended) Install `deno` with Homebrew and update `yt-dlp`; a single public video that has failed three weeks running stops turning the whole week red and is listed as needing manual attention. (B) Install deno only. (C) Leave the video leg as is and fix only the Drive mirror.

**Defaults, immaterial unless you object:** Browser Shield per-item failures (for example 15 of 692) are reported in the heartbeat detail, not as a red job; docs-scout-weekly stays `failing` until its next natural Sunday run instead of forcing an extra weekly run; the ai-system-audit is rerun once by hand at integration so its new heartbeat format is live; LaunchAgent installs go through a script you run, because the safety classifier refused writes under ~/Library/LaunchAgents last time.

### Coverage checklist

| Branch | Status |
|---|---|
| Per-job diagnosis | decided from evidence (Browser Shield: Lane C step 1 starts from current evidence) |
| Clock error fix | decided: Q1 = A (2026-09-22) |
| Failing versus stale state | decided: Q2 = A |
| Audit semantics | decided: Q3 = A |
| Backup offsite fix | decided: Q4 = A, covering the WMC pull too |
| Browser Shield schedule | decided: Q5 = A |
| Docs Scout video leg | decided: Q6 = A |
| WMC Academy pull (added 2026-09-22) | decided from evidence; fix follows Q4 (B3) |
| Checker coverage for com.wmcacademy.* and com.family.* | defaulted: family budget entry in Lane A, WMC entry in Lane Z glue |
| Thresholds | decided: no change needed |
| Lanes, writers, reviews | defaulted below |
| Implementation mode | decided: Parallel, coordinator runner (2026-09-22) |

## 3. Plan-level setup

```
Model/effort/agent/reviewer block
  Plan author: Claude Opus 5 · xhigh (this chat)
  Writers (Anthony, 2026-09-22: "Use flash and Luna together"): Codex gpt-5.6-luna via codex-dispatch for Lane A and B3; Gemini 3.8 Flash (High) via headless agy for B1, B2 and Lane C. A Luna unit whose Codex pool refuses moves to Flash. Sonnet 5 writes nothing unless both pools refuse, and then only after asking Anthony. Never Opus or Fable
  Lane 0 whole-plan critic moves from gpt-5.6-sol to Gemini 3.8 Flash (High), read-only plan mode, to keep Codex for writing; the Claude Opus 5 read-only Lane B critic stays
  Critic: Lane 0, Codex gpt-5.6-sol · high read-only (whole plan) + Claude Opus 5 · high read-only (Lane B only; named reason: sole offsite copy of church member data)
  Landing reviews: Claude Sonnet 5 · high, one round for A and C, two rounds for B (church data; B3 is reviewed with B2 in round 2)
  Hygiene: Haiku 4.5 · low sweep before every review
  Completion review: Claude Opus 5 · high (named reason: full-plan completion boundary touching church backup integrity)
  Helpers or fan-out: none beyond the named lanes
```

Runner: coordinator (one chat launches Lane 0, A, B, C together, then runs the integration lane).

Lanes and dependencies: Lane 0, A, B, and C have no dependencies on each other and own disjoint files. Lane Z (integration) depends on A, B, C. The shared file `/Users/anthony/.claude/scripts/fleet-manifest.json` is owned by Lane A; the Browser Shield evidence change in it is integration glue in Lane Z, after Lane C settles the heartbeat job names, and so is the new WMC entry, after B3 settles its job name.

### Lane 0: Plan critique (read-only)
Setup: frontier · high · Lane: Codex read-only + Claude read-only · Review: none
  Claude: Opus 5 · high, read-only subagent, Lane B scope only
  Codex:  gpt-5.6-sol · high, read-only runner from the codex-dispatch skill (fallback: gpt-5.6-terra · high)
  Antigravity: not used
Worktree: none (read-only)
Depends on: none
Agents: the two attackers above
Reviewers: controller=none; independent=none
Hygiene: none

Launch alongside Lanes A, B, C, never before. Mandate: argue against this plan, all material objections severity-ranked with evidence; approval is not an allowed output. Integration resolves every objection on the record in section 5's Decisions log.

### Lane A: Fleet checker corrections
Setup: frontier · high (fallback: balanced · high) · Lane: Codex · Review: controller
  Claude: Sonnet 5 · high  (fallback: Haiku 4.5 · low for fixture edits only)
  Codex:  gpt-5.6-luna · high via codex-dispatch  (fallback: gpt-5.6-terra · high)
  Antigravity: Gemini 3.8 Flash (High)
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA (repo /Users/anthony/.claude, branch lane/LA)
Depends on: none
Agents: none
Reviewers: controller=Claude Sonnet 5 · high; independent=none
Hygiene: Haiku 4.5 · low sweep before review

Allowlist (worktree-relative): `scripts/fleet-health.sh`, `scripts/test-fleet-health.sh`, `scripts/fleet-manifest.json` (comment text and the one new `com.family.budget.cloud-backup` entry only in this lane), `scripts/fixtures/fleet-health/**`, `scripts/daily-brief-collect.sh` (the `## Fleet` block only), `scripts/run-monthly-audit.sh` (only if Q3 is A). Protected: `settings.json`, `scheduled-tasks/**`, `docs/**`.

```allowlist
# Lane A, repo /Users/anthony/.claude, worktree LA (create it before compiling)
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA/scripts/fleet-health.sh
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA/scripts/test-fleet-health.sh
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA/scripts/fleet-manifest.json
# directory: new or changed fixture files under it only
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA/scripts/fixtures/fleet-health
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA/scripts/daily-brief-collect.sh
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA/scripts/run-monthly-audit.sh
```

Work:
1. Per Q1: in `parse_ts`, a zoneless time is this Mac's local zone (`dt.astimezone()` on the naive value, as `/Users/anthony/Projects/watchman/watchman.py` line 86 does). Replace the test case at `scripts/test-fleet-health.sh` lines 175 to 198, which asserts the wrong rule, with one that runs under `TZ=America/Los_Angeles` and proves a local zoneless heartbeat 4 minutes old is `ok`. Update the code comment to cite this plan instead of ruling 4.
2. Per Q2: add state `failing` for a newest heartbeat with `ok:false`; ping title `Fleet: <label> failing`; the brief's Fleet block prints it. Tests for failing versus stale.
3. Per Q3 (if A): `run-monthly-audit.sh` writes `ok:true` when the report contains its `Summary:` line (the audit finished), with `status` `ok` or `attention`; the harness line keeps its current meaning. The checker reports `attention` (no ping) for `ok:true` plus `status:attention`. A zoneless or old line with no `ok` key and `status:attention` also reads as `attention`. Test with `MONTHLY_AUDIT_DRY_RUN=1`.
4. Added 2026-09-22: add the manifest entry for `com.family.budget.cloud-backup` with `heartbeat` evidence, job `family-budget-backup`, cadence 1440, stale_after 1800 (Watchman's config.json already uses 30 hours for it), and widen the `_comment` so it covers `com.family.*` and `com.wmcacademy.*` agents. A fixture test proves the entry reads `ok` from a fresh `ok:true` line.

Acceptance: all tests pass; a live read-only run shows song-ingest, church-announcements, and com.family.budget.cloud-backup `ok`.
Verify:
```
cd /Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LA && bash scripts/test-fleet-health.sh && bash scripts/fleet-health.sh --manifest scripts/fleet-manifest.json --status-out /private/tmp/stale-fleet-LA/status.json --ping-state /private/tmp/stale-fleet-LA/pings.json --notify-dry-run && python3 -c 'import json;d=json.load(open("/private/tmp/stale-fleet-LA/status.json"));print({j["label"]:j["state"] for j in d["jobs"] if "song" in j["label"] or j["label"].endswith("announcements") or "budget" in j["label"]})'
```
Completion output: test output, the printed state map, the diff stat.

### Lane B: Google Drive read-back failures (church-data-backup, then docs-scout, then the WMC Academy pull)
Setup: frontier · high (fallback: frontier · xhigh on a second attempt) · Lane: Codex · Review: controller, two rounds
  Claude: Sonnet 5 · high
  Codex:  gpt-5.6-luna · high via codex-dispatch  (fallback: gpt-5.6-terra · high)
  Antigravity: Gemini 3.8 Flash (High)
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-backup (repo /Users/anthony/Projects/church-data-backup), then /Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout (repo /Users/anthony/Projects/docs-scout), then B3 edits /Users/anthony/Library/Scripts/wmc_pull.py in place (not in Git, so no worktree; rollback copy first); sequential, one writer
Depends on: none
Agents: none
Reviewers: controller=Claude Sonnet 5 · high, round 1 after B1 and round 2 after B2 and B3; independent=none
Hygiene: Haiku 4.5 · low sweep before each review

#### B1: church-data-backup offsite ledger

B1, church-data-backup (per Q4). Allowlist: `scripts/lib.mjs`, `scripts/backup.mjs`, the project's existing test files for the offsite sync, `docs/HANDOFF.md` (one dated entry). Protected: encryption, key handling, source readers, rotation rules, receipt logic.

```allowlist
# B1, repo /Users/anthony/Projects/church-data-backup, worktree LB-backup
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-backup/scripts/lib.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-backup/scripts/backup.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-backup/test/offsite-sync.test.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-backup/test/offsite-retry.test.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-backup/docs/HANDOFF.md
```
1. Keep a verification ledger beside the local backups (`/Users/anthony/Backups/church-data/.offsite-verified.json`: file name, size, SHA-256, Drive mtime at verification, verified-at).
2. A Drive file whose name, size, and mtime match its ledger row counts as verified without being read. New or changed files are copied, and the temp copy is read back before rename, exactly as today.
3. A missing or signed-out Drive mount still fails as `DRIVE_UNAVAILABLE`. A Drive file with no ledger row that cannot be read is still a failure and is named in the heartbeat.
4. Add a manual `--deep-verify` flag that re-reads everything, for use when Drive is set Available offline.
5. Tests: a simulated placeholder (read throws `Unknown system error -11`) with a matching ledger row passes; the same file with a changed size fails; an unreadable file with no row fails.
Verify: the repo's test command (find it in `package.json`), then `git diff --stat`.

#### B2: docs-scout Drive mirror and video leg

B2, docs-scout (per Q6). Allowlist: `archive/sync-drive.mjs`, the video queue code under `archive/`, their tests, `docs/HANDOFF.md` (one dated entry). The repo has no `docs/HANDOFF.md` yet, only the legacy `docs/CODEX-HANDOFF.md`; create `docs/HANDOFF.md` rather than adding to the legacy file.

```allowlist
# B2, repo /Users/anthony/Projects/docs-scout, worktree LB-scout
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout/archive/sync-drive.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout/archive/videos.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout/archive/media.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout/writer/weekly.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout/tests/archive.test.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout/tests/media.test.mjs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LB-scout/docs/HANDOFF.md
```
1. Add `--whole-file` to the rsync call so rsync never reads a Drive copy as a comparison base (the 09-06 failure was rsync memory-mapping a Drive file).
2. If Q6 is A or B: `brew install deno` and `/Library/Frameworks/Python.framework/Versions/3.13/bin/python3 -m pip install -U yt-dlp`; confirm `yt-dlp --js-runtimes deno` resolves in the launchd PATH set by `bin/run-weekly.sh`.
3. If Q6 is A: a public video that failed on three consecutive weekly runs is marked `needs-manual`, listed in the heartbeat detail, and no longer sets `ok:false`. Test it.
Verify: the repo's test command, then run the Drive mirror leg once by itself against the live `My Drive/Docs Scout/Text Archive` folder and show it exits clean.

#### B3: WMC Academy pull

```allowlist
# B3, not a Git repo: compile with --project-root /Users/anthony/Library/Scripts
/Users/anthony/Library/Scripts/wmc_pull.py
/Users/anthony/Library/Scripts/test_wmc_pull.py
```

B3, WMC Academy pull (added 2026-09-22; follows the Q4 ruling). Allowlist: `/Users/anthony/Library/Scripts/wmc_pull.py` and a new `/Users/anthony/Library/Scripts/test_wmc_pull.py`. Protected: the LaunchAgent plist `/Users/anthony/Library/LaunchAgents/com.wmcacademy.filepull.plist`, the app container folders (read only), and every existing file in the WMC Academy folder (never deleted or renamed). The older `wmc_pull.py.bak-*` files stay as they are.
1. Before the first edit, copy the script to `/Users/anthony/.claude/backups/stale-fleet-jobs-2026-09-10/wmc_pull.py` and record its SHA-256 in the Build log. It was `cd6d8b45bb4c02fd36c627fd32eb83a4edc5ffc6c6baa577da5752990882bd4c` on 2026-09-22; a different value means someone edited it since, so stop and ask.
2. Evidence: confirm which provider owns `~/Documents/Church & Ministry/WMC Academy` (the script says Google Drive; the 2026-09-22 audit saw iCloud-style File Provider attributes on `~/Documents`) and count its `dataless` files. Record both in the Build log.
3. Keep a copy ledger outside the cloud folder (`/Users/anthony/Library/Application Support/wmc-pull/copied.json`: app-relative path, size, SHA-256 of the app file at copy time, saved path, copied-at). Decide "new or changed" by hashing the local app file against the ledger, never by reading the saved copy. A saved copy with no ledger row is recorded from the app file without being read. Only new or changed files are written. Keep the 2026-09-12 behavior: a re-downloaded lesson whose content changed replaces its saved copy.
4. Heartbeat on every exit path: append `{"job":"wmc-filepull","ts":"<UTC ISO with Z>","ok":<bool>,"detail":"..."}` to `/Users/anthony/Automation/heartbeats.jsonl`. A run skipped because the cloud folder would not answer is `ok:false` with the errno in `detail` (no lesson titles); the process still exits 0 so launchd does not retry-loop.
5. Add a `--deep-verify` flag that re-reads every saved copy, run once after the folder is kept downloaded to catch any mismatch from before the ledger existed.
6. Paths become overridable by environment variables for tests only (`WMC_APP_DOCS`, `WMC_WORKSPACE`, `WMC_HEARTBEATS`, `WMC_LEDGER`, `WMC_LOG`); defaults stay as they are.
Tests (`test_wmc_pull.py`, temporary folders only): an unreadable saved copy (`chmod 000`) with a matching ledger row does not block the run; a changed app file is copied again; a new app file is copied; a skip writes an `ok:false` heartbeat; a success writes `ok:true`.
Verify: `python3 -m py_compile /Users/anthony/Library/Scripts/wmc_pull.py && python3 /Users/anthony/Library/Scripts/test_wmc_pull.py`, then one natural run, `/usr/bin/python3 /Users/anthony/Library/Scripts/wmc_pull.py`, showing the last lines of `/Users/anthony/Library/Logs/wmc_pull.log` and the new heartbeat line.
Optional stopgap for Anthony, not required for completion: keep the WMC Academy folder downloaded, per the Q4 addition.

Completion output: all three test outputs, the standalone mirror run's last lines, the WMC natural run's log and heartbeat lines, both diff stats, and the B3 before and after SHA-256.

### Lane C: Browser Shield scheduled archive jobs
Setup: frontier · xhigh (fallback: frontier · high) · Lane: Codex · Review: controller
  Claude: Sonnet 5 · high
  Codex:  gpt-5.6-luna · xhigh via codex-dispatch  (fallback: gpt-5.6-terra · high)
  Antigravity: Gemini 3.8 Flash (High)
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LC (repo /Users/anthony/Projects/browser-shield)
Depends on: none
Agents: none
Reviewers: controller=Claude Sonnet 5 · high; independent=none
Hygiene: Haiku 4.5 · low sweep before review

Read first: /Users/anthony/Projects/browser-shield/AGENTS.md and the Build log in /Users/anthony/Projects/browser-shield/docs/PLAN-1-browser-shield-rebuild.md. Output stays under `My Drive/Browser Shield`, never Anthony Mac Storage. Allowlist: `tools/emergency_archive.py`, its tests, new `ops/launchagents/*.plist` templates, new `scripts/install_archive_jobs.sh`, `docs/rollback/<date>-archive-jobs/`, one Build log entry. Protected: `packages/**`, the helper daemon and its plist, the SQLite file itself, and the existing `docs/rollback/2026-08-10/` folder.

```allowlist
# Lane C, repo /Users/anthony/Projects/browser-shield, worktree LC
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LC/tools/emergency_archive.py
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LC/tests/emergency_archive.test.py
# directory: the new plist templates
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LC/ops/launchagents
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LC/scripts/install_archive_jobs.sh
# directory: only one new dated subfolder named <YYYY-MM-DD>-archive-jobs
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LC/docs/rollback
/Users/anthony/.claude/worktrees/2026-09-10-stale-fleet-jobs/LC/docs/PLAN-1-browser-shield-rebuild.md
```

1. **Evidence first.** Read the three logs for the 2026-09-11 00:10, 00:40, 01:10 runs (and any later night); run `pgrep -fl emergency_archive`. If a run is silent or hung, capture `sample <pid> 5` and `log show --last 1d --style compact --predicate 'subsystem == "com.apple.TCC"' | grep -i python`. Record the cause in the Build log. If the cause is a macOS permission, stop and ask Anthony one question; granting it is his action.
2. **One run at a time.** Every invocation takes an exclusive lock file beside the database; a second invocation waits up to 30 minutes, then exits cleanly with a `skipped: another archive run in progress` line. Open SQLite with a 60-second busy timeout.
3. **Heartbeat on every exit path.** Append `{"job":"browser-shield-<refresh-archive|refresh-watv-truth|watv-emergency-archive>","ts":"<UTC ISO with Z>","ok":<bool>,"detail":"..."}` to `/Users/anthony/Automation/heartbeats.jsonl`. `ok` is false on a crash or lock timeout; per-item failures go in `detail`.
4. **Schedule per Q5.** Copy the three current plists from ~/Library/LaunchAgents into `docs/rollback/<date>-archive-jobs/` with SHA-256 lines. Write templates for the chosen schedule into `ops/launchagents/` and an idempotent `scripts/install_archive_jobs.sh` (bootout, copy, bootstrap, print `launchctl print` state). Anthony runs the install script; the lane does not write under ~/Library/LaunchAgents.
Tests: lock contention (two invocations, the second skips cleanly), heartbeat on success, crash, and skip.
Verify: the repo's focused test command (from the Build log's "focused tests"), `plutil -lint ops/launchagents/*.plist`, `bash -n scripts/install_archive_jobs.sh`.
Completion output: the step 1 finding, test output, lint output, the diff stat.

### Lane Z: Integration
Setup: frontier · high · Lane: Claude (coordinator) · Review: controller (completion)
  Claude: Opus 5 · high as completion reviewer; coordinator glue stays in the coordinator chat
  Codex:  gpt-5.6-terra · high read-only for document and link checks
  Antigravity: not used
Worktree: shared, single writer (the coordinator)
Depends on: Lane A, Lane B, Lane C
Agents: Haiku 4.5 · low hygiene sweep
Reviewers: controller=Claude Opus 5 · high completion review; independent=none
Hygiene: Haiku 4.5 · low sweep before the completion review

1. Merge A, B, C to each repo's `main` after their landing reviews pass; push all four repos.
2. Manifest glue in `/Users/anthony/.claude/scripts/fleet-manifest.json`: the three Browser Shield entries change to `heartbeat` evidence with Lane C's job names and a stale limit matching the Q5 schedule. Add `com.wmcacademy.filepull` with `heartbeat` evidence, job `wmc-filepull` from B3, cadence 1440 (nominal, it runs when the app folders change) and stale_after 12000, the same pattern as the folder-triggered om-reporting-ingest entry.
3. Anthony runs `bash /Users/anthony/Projects/browser-shield/scripts/install_archive_jobs.sh`.
4. Natural-action runs, each identical to the job's own scheduled run: `launchctl kickstart gui/501/com.anthony.church-data-backup`; `launchctl kickstart gui/501/com.anthony.browser-shield.watv-emergency-archive`; `bash /Users/anthony/.claude/scripts/run-monthly-audit.sh`; `/usr/bin/python3 /Users/anthony/Library/Scripts/wmc_pull.py`.
5. `bash /Users/anthony/.claude/scripts/fleet-health.sh`, then read `/Users/anthony/Automation/fleet-status.json`. Pass: song-ingest, church-announcements, church-data-backup, the Browser Shield job just run, com.wmcacademy.filepull, and com.family.budget.cloud-backup are `ok`; ai-system-audit is `ok` or `attention`; docs-scout-weekly is `failing` with a Build log note that its next natural run is Sunday 2026-09-13 08:40 (completion does not wait for it); the two rebuild jobs are `ok` or waiting on their first scheduled run, noted.
6. Resolve every Lane 0 objection in section 5. Update each touched repo's HANDOFF, the WMC and family budget rows in `/Users/anthony/Projects/docs/AUTOMATIONS.md`, and `/Users/anthony/Projects/README.md` only if a status changed. Ledger rows via `ledger-from-transcript.py`. Opus 5 completion review. Remove the worktrees and lane branches.

## 4. Build log

| Date | Unit | Runtime | Entry |
|---|---|---|---|
| 2026-09-10 | Planning | Claude Opus 5 | Diagnosed all eight jobs from plists, `launchctl print`, heartbeats, logs, and code. Four broken (church-data-backup, docs-scout-weekly, two of the three Browser Shield jobs crash and the third is silent), two false alarms from the checker's zoneless-time rule, one working-by-design (ai-system-audit), no threshold errors. Drafted Lanes 0, A, B, C, Z. Awaiting rulings Q1 to Q6 and mode. |
| 2026-09-22 | Planning addendum | Claude Opus 5 | Read-only silent-failure audit of every job the roster called "Healthy; last exit 0" and every `log_mtime` manifest entry. Found com.wmcacademy.filepull skipping all 20 runs since 2026-09-15 with exit 0 (online-only placeholder files), and com.wmcacademy.filepull plus com.family.budget.cloud-backup missing from the manifest. Anthony chose "Yes, add to plan (Recommended)" when asked whether to add them. Added B3 to Lane B, the family budget entry to Lane A, the WMC entry and checks to Lane Z, the Q4 note, and the Browser Shield update in section 1. The draft banner stays: rulings Q1 to Q6 and the mode are still open. |
| 2026-09-22 | Lock | Claude Opus 5 | Anthony ruled Q1 to Q6 = A and chose Parallel with the coordinator runner (section 5). Banner changed to LOCKED. Added a fenced allowlist block per dispatchable unit (Lane A, B1, B2, B3, Lane C) for `compile-order.mjs`, re-recorded the provisional baselines, and created the record tree. Pools at 08:51 PDT: Codex `primary` 94% (resets Sat 3:45 AM), Claude `seven_day` 75% (resets tonight 11:00 PM), Gemini weekly 66%. The coordinator reads the pools again before each dispatch and applies the routing table's spill rule; see the kickoff file for the start time Anthony chose. |
| 2026-09-22 | Writer assignment | Claude Opus 5 | Asked when to start, given Codex at 94%, Anthony answered "Use flash and Luna together". Recorded before any lane starts: Luna (Codex) writes Lane A and B3; Gemini 3.8 Flash (High) writes B1, B2 and Lane C through headless agy; Lane 0's whole-plan critic moves from Sol to Flash (read-only, plan mode). A canary the same day proved headless agy reads and writes under /Users/anthony/.claude/worktrees when the worktree is passed with `--add-dir` and paths are absolute (the morning's read_file failure came from leaving `--add-dir` out). Flash cannot write outside the worktrees or run python or bash, so the coordinator runs those tests, installs deno and yt-dlp for B2, and feeds results back. Start: now. |
| 2026-09-22 | Restart | Claude Opus 5 (coordinator) | Restart at 13:50 PDT. The 09:00 coordinator chat locked the plan, wrote the record tree and created the five worktrees, then stopped at 09:11 without landing any lane work. Re-verified before the first edit: LA at f878207, LB-backup at 0e3cd70, LB-scout at d70bae3, LC at ee9424a, all clean and on their lane branches; LB-wmc is a standalone staging repo at cea8f2f holding a copy of wmc_pull.py; the live /Users/anthony/Library/Scripts/wmc_pull.py still hashes cd6d8b45bb4c02fd36c627fd32eb83a4edc5ffc6c6baa577da5752990882bd4c. claude-config dirty files outside Lane A's allowlist recorded: settings.json f301410c9b2e18bc6822e52e7e6caabc8613e2cb463ec963e230c0ccb6994be7, docs/HANDOFF-stale-fleet-jobs-prompt.md 86012a06cddf9b7298bcbbcbf32b55b69589c8b0520f988c7c5c6744bbee24b1, scheduled-tasks/om-reporting-next-plan/SKILL.md b7d6cbf1ba06d7e071de45b6e35369b3ab894adbb3028cb3d89d389ffc7febc1. Every lane record still said state: planned, so no lane work exists. Pools at 20:50Z: Codex primary 95%, Claude weekly 80% (5-hour 7%), Gemini 5-hour 1% and weekly 67%. Routing rule 4 (95 to 99 percent: do not start new units on that pool) moves Lane A and B3 off Luna, so every writing unit in this run is Gemini 3.8 Flash (High) through headless agy, and the Lane 0 whole-plan critic stays Flash. Deviation from Anthony's "use flash and Luna together" recorded here; Codex primary resets Sat 3:45 AM if he prefers to wait for Luna. |

| 2026-09-22 | Lane C step 1 (evidence) | Claude Opus 5 (coordinator) | Ran step 1 at 21:00Z, because Flash cannot run shell commands. Result overturns the plan's Browser Shield diagnosis. (a) `pgrep -fl emergency_archive` found nothing running: no hang, no macOS permission prompt, so no question for Anthony. (b) com.anthony.browser-shield.watv-emergency-archive is WORKING: its JSON summaries show clean runs on 2026-09-20, 09-21 and 09-22 at 08:10 UTC, discovered 1639, queued_new 1, processed_this_run 1, archived 1638, failed 1, pending 0, entry points 13 of 13. It catches each new WATV article daily. The plan's "no completed network run since 2026-08-31" and AUTOMATIONS.md's "no completed run since it was last loaded" are both out of date. (c) The SQLite `database is locked` crashes are dead: newest are 2026-08-31, 2026-09-01 and 2026-09-03 across the three error logs, none since. (d) The live cause of the two broken rebuild jobs is Google Drive placeholder eviction, the same `[Errno 11] Resource deadlock avoided` as the church backup: 399 of a 400 file sample of `My Drive/Browser Shield` are dataless, out of 5085 files. Damage is progressive across runs: refresh-watv-truth went 442 refreshed / 252 failed, then 314/380, 263/431, 183/511, 176/518, and finally 0/694. refresh-archive's newest run refreshed 0 and failed 694 + 1637 + 206. (e) Confirmed the manifest watches `*.out.log` while Python logging writes `*.err.log`, which is why the checker still called these jobs healthy. Lane C's work order was rewritten before launch: keep the lock, the heartbeats and the Q5 schedule, and add the Q4 read-back ledger to emergency_archive.py, which is the change that actually restores the two rebuild jobs. |
| 2026-09-22 | Lane 0 critique | Gemini 3.8 Flash (High), read-only plan mode | Whole-plan critic returned 6 objections, no approval, at /Users/anthony/Projects/docs/runs/2026-09-10-stale-fleet-jobs/research/2026-09-22T21-05Z-L0-flash-whole-plan-critique.md. High: (1) a ledger row can mark a truncated or partially uploaded offsite copy as verified, and local rotation could then prune the good local copy; (2) Lane C attacks the dead SQLite lock instead of Drive eviction; (3) Lane Z step 5 cannot pass as written, because docs-scout-weekly is now over 23000 minutes old against a 12000 minute threshold so it reads `stale` not `failing`, and the "next natural run Sunday 2026-09-13" date is in the past. Medium: (4) non-atomic ledger writes leave corrupt JSON that permanently halts the job; (5) fleet-manifest.json is edited in two lanes and the integration edit has no test behind it; (6) B3 edits a live production script in place. Resolutions: (2) was already fixed before launch by the Lane C evidence row above. (1), (4) and (5) were folded into the B1, Lane C and Lane A work orders before the writers launched (ledger rows only from a real read-back, atomic temp-plus-rename writes, an unparseable ledger reads as empty and never as verified, a ledger row older than 30 days forces a re-read, and a Lane A fixture test that fails loudly on invalid manifest JSON). (6) is answered by developing B3 in the existing LB-wmc staging repo and copying to the live path only at integration. (3) is an integration change and is recorded in the Decisions log for Lane Z. |
| 2026-09-22 | Dispatch infrastructure | Claude Opus 5 (coordinator) | First launch of all three Flash writers failed in under a minute with "a tool required the read_file permission that headless mode cannot prompt for, so it was auto-denied", no output and no edits. Cause: each work order told Flash to consult an absolute path outside its worktree (Watchman's source for Lane A, the live LaunchAgents and Application Support folders for Lane C), and one denied read aborts the whole agy run. A probe in the LB-backup worktree read package.json cleanly, proving the sandbox itself is fine. Fix, applied without changing any permission setting and without --dangerously-skip-permissions: every order now carries a RULE 0 forbidding any read outside its own worktree and stating that outside paths are strings to write, not files to open, and the facts Flash would have had to read are inlined in the order. Relaunched at 21:10Z. |

| 2026-09-22 | Lane 0 critique, Lane B | Claude Opus 5 · high, read-only | 18 objections against Lane B, read from the real code, no approval. Record at /Users/anthony/Projects/docs/runs/2026-09-10-stale-fleet-jobs/research/2026-09-22T21-15Z-L0-opus-lane-B-critique.md with a ruling on every one. Four critical: (S1) rotation resumes on ledger-only evidence and the first resumed run deletes the oldest local dailies, which are exactly the files Drive has evicted, traced through backup.mjs:288 and 326-336 into lib.mjs:395-404 with KEEP_DAILY 14; (S2) the ledger row is written from a local temp read that proves nothing about the upload, and removes the accidental end-to-end probe at lib.mjs:249 that is the only one the system has; (S3) B1 as written cannot make the next run pass because the ledger starts empty; (S4) --deep-verify is the only thing that reads offsite bytes and nothing schedules it, so read a rotating slice nightly instead. All four accepted. Seven high, five medium, two low, all accepted; see the record for each ruling. Three of them are plan amendments: receipt.mjs and AGENTS.md added to B1's allowlist, archive/refresh.mjs added to B2's. |
| 2026-09-22 | Q4 amendment | Anthony, ruled in chat at 14:20 PDT | Anthony asked "why do i want them offline?" then said "but i dont want them offline. is there another way around it". The Available offline half of Q4 = A is withdrawn. The coordinator tested the premise the stopgap rested on and it was wrong: reading a single evicted Drive placeholder from an ordinary session worked, and a burst of 40 evicted files under My Drive/Backups/church-data read 40 of 40 with zero failures in 47 seconds, about 1.2 seconds each, which is Drive materializing on demand. Placeholders are not unreadable; reading 313 at once from a background job is what fails. Replacement, which is also the Opus critic's S4: re-read a rotating slice of destination files every run, oldest verified-at first, capped at 12 by default, so all 313 are covered within a month for about 15 seconds a night. A never-read file is `pending`, not a failure, and rotation stays paused until nothing is pending and no row is older than 30 days. Needs no action from Anthony and cannot be undone by Drive dropping a folder setting. Full record at /Users/anthony/Projects/docs/runs/2026-09-10-stale-fleet-jobs/decisions/2026-09-22T21-20Z-anthony-declines-offline-stopgap.md. |
| 2026-09-22 | Lane A, Lane C, B1 first pass | Gemini 3.8 Flash (High) via headless agy | All three landed. Lane A: 6 files, +323/-47, 37 of 38 tests pass, the one failure is the new `failing` ping title not reaching the notify script. Lane C: 3 files plus new ops/launchagents, scripts/install_archive_jobs.sh and docs/rollback/2026-09-22-archive-jobs, +860/-77; py_compile, plutil -lint on all three plists and bash -n all pass, 26 of 27 tests pass, the one failure is a crash heartbeat carrying the counts detail instead of the exception text. B1: 4 files, +614/-21; its ledger already had atomic temp-plus-fsync-plus-rename, corrupt-reads-as-empty, numeric mtimeMs comparison and the 30 day expiry, so the follow-up keeps all of that and adds only the destination-read rule, the slice, the pending state, the rotation guard, the honest receipt and the contract bullet. Follow-up prompts dispatched to all three at 21:25Z. |
| 2026-09-22 | Software installs (B2 step 2, Q6 = A) | Claude Opus 5 (coordinator) | deno was absent; installed 2.9.7 via Homebrew at /opt/homebrew/bin/deno. yt-dlp updated from 2026.07.04 to 2026.08.19 in the 3.13 framework Python. Confirmed `yt-dlp --js-runtimes deno` is accepted. Anthony approved these through Q6 = A; the coordinator ran them because Flash cannot run shell commands. |

| 2026-09-22 | Church backup, current state | Claude Opus 5 (coordinator) | Read the live heartbeats and backup.log while the lanes ran. Two corrections to section 1. (a) The plan says the offsite copy has failed "for two nights". It has failed every night from at least 2026-09-12 through 2026-09-21, nine consecutive recorded failures, all `Unknown system error -11 ... read`, so there has been no verified offsite copy for about two weeks, not two nights. (b) Today's 2026-09-22 03:30:06 run is worse than a failure: all 7 sources backed up locally and then the log simply stops after the seventh source, with no FAILED line and NO HEARTBEAT AT ALL for 09-22. No backup process is running now, so the run died inside the offsite phase without reaching its own error handler. The fleet checker therefore sees silence rather than a failure, which is exactly the silent-failure class this plan exists to close. Local data is safe: 7 of 7 sources encrypted and written locally, and rotation is correctly paused. Two side findings, both out of scope and reported not planned: lv-zion-duties hit `23: The operation was aborted due to timeout` on 09-21, and had no Firebase CLI credentials on 09-17. Neither recurred on 09-22. The B1 follow-up covers (b) by requiring a heartbeat on every exit path including an unhandled crash. |

| 2026-09-22 | Lane Z, integration | Claude Opus 5 (coordinator) | Merged and pushed all four repositories, no conflicts: claude-config 3d2b65f, church-data-backup d5277ad, docs-scout 253e8cd, browser-shield 62d352b plus 9cb1f02. The three claude-config files dirty outside Lane A's allowlist were byte-identical to their recorded baselines afterwards. B3's staging commit ad095fe was installed by Anthony to /Users/anthony/Library/Scripts/wmc_pull.py with an atomic move; rollback copy saved at /Users/anthony/.claude/backups/stale-fleet-jobs-2026-09-10/wmc_pull.py (before cd6d8b45..., after fe2d3274...). Manifest glue applied: the three Browser Shield entries moved from log_mtime to heartbeat evidence with Lane C's job names, the two rebuild jobs to cadence 10080 and stale_after 12000 for the new weekly schedule, and com.wmcacademy.filepull added with job wmc-filepull. Lane A's whole-manifest schema test passed afterwards, 39 of 39, which is exactly the hand-edit case it was added to catch. |
| 2026-09-22 | Integration defect, Lane C | Claude Opus 5 (coordinator) | Found at integration, missed by both Lane C review rounds. The Browser Shield test suite wrote into the real fleet-wide /Users/anthony/Automation/heartbeats.jsonl: seven tests invoke main() or run_site() without a heartbeat path and the module falls back to the production default. Eight synthetic lines landed there, one reading "crash: RuntimeError: simulated discovery failure". Not cosmetic: the checker reads the newest line per job, so those lines made com.anthony.browser-shield.watv-emergency-archive report `failing` while the job was healthy, manufacturing exactly the false signal this plan exists to remove. Fixed in 9cb1f02 by pinning BROWSER_SHIELD_OUTPUT_ROOT to a temp directory before the module loads plus an assertion that fails the suite rather than write to the real file; 28 tests pass and the production line count is unchanged across a full run. Same class as the B3 log pollution. Caught only because the coordinator ran the live fleet check instead of trusting green tests; the lesson is that a green suite is not evidence a job is healthy. |
| 2026-09-22 | Natural-action runs | Claude Opus 5 (coordinator), church backup run by Anthony | church-data-backup: 7 of 7 sources, Drive verified 234 encrypted files (7 copied, 227 already matched) by reading and hashing every one, receipt delivered, 84 expired files rotated. The predicted deletion set matched exactly, 84 of 84 with none unexpected; local count 234 to 150; all 51 weekly snapshots intact; oldest remaining daily 2026-09-06. First verified offsite copy since at least 2026-09-12. wmc_pull.py: exit 0, 282 files refreshed as the ledger bootstrapped, first wmc-filepull heartbeat ever, ok:true, and the production log was untouched by the test suite. **browser-shield refresh-watv-truth, the proof that matters:** status complete, refreshed 694, failed 0, evicted 0, heartbeat ok:true. Its previous run was refreshed 0, failed 694. The reviewer had flagged that no test could verify the placeholder fix because no test can create a real evicted file; this run verifies it against live Google Drive. Anthony installed the new schedule: launchctl print confirms watv-emergency-archive daily 01:10, refresh-archive Saturday 02:00, refresh-watv-truth Saturday 03:30, all three now passing --job-name. |

| 2026-09-23 | Completion review and close | Claude Opus 5 · high, read-only | **COMPLETE WITH FOLLOW-UPS.** Record: /Users/anthony/Projects/docs/runs/2026-09-10-stale-fleet-jobs/research/2026-09-23T00-00Z-completion-review-opus5.md. It verified in depth the one thing that mattered: every one of the 84 deleted local backups had its Drive copy genuinely read and hashed first (the deletion ran under the OLD code, which had no ledger to trust, at 21:53Z before the B1 merge landed at 22:26Z), and the new merged code cannot delete a file whose offsite copy was never read. It independently corroborated the counts and confirmed 0 local files are missing from Drive, so all 84 still exist offsite. Three HIGH findings, all closed the same session. **H1: the proof run was not a launchd run**, so it proved the code path and not the context the bug lives in; closed by two `launchctl kickstart -k` runs. **H2: a rejected receipt left the job reporting healthy**, a NEW silent failure this plan had introduced by bumping RECEIPT_VERSION against an endpoint outside the repository; fixed, and the very next launchd run POSTed and got http_400 exactly as predicted, so the fix paid for itself within the hour. The receipt is back to the version 1 wire shape, with honesty preserved by computing `verified` truthfully and refusing to emit a receipt at all while anything is pending. **H3: a third instance of the test-pollution class**, four synthetic rows sitting in the live ledger that gates deletion, with no module-level guard in that suite; closed with test/_isolate.mjs plus an assertion that refuses to run otherwise. Mediums closed: the monthly audit was rerun and wrote its new format for the first time (status attention, ok true); AUTOMATIONS.md's church backup row still said FAILING; com.wmcacademy.filepull's stale window was raised from 12000 to 20160 because it would have gone falsely red around 2026-10-01; the eight polluted heartbeat lines were located and marked. Final launchd run: exit 0, ok:true, 7/7 sources, "Google Drive verified 157 encrypted file(s) (7 copied, 19 read this run, 13 verified by ledger, 125 pending)", rotation correctly paused, nothing deleted. The 13 verified-by-ledger are the previous run's rows being reused without a re-read, which is the core fix working in production. **Open follow-ups, none blocking:** rotation stays paused about twelve more nights and then deletes roughly 100 accumulated files in one night (safe, every one read, but it will look alarming); a permanently unreadable Drive file would pin the job red forever; docs-scout-weekly may still be red on 2026-09-27 and Q6 = A's suppression only bites after four more failed weeks; com.anthony.om-reporting-ingest has the same WatchPaths stale-window defect that M4 fixed for WMC; a SIGTERM writes no heartbeat; the new Browser Shield plists silently dropped --report-dir so archive-reports/ is frozen; --ignore-times re-uploads the docs-scout text archive weekly; backup.mjs gained two CHURCH_BACKUP_TEST_CRASH backdoors; com.anthony.church-announcements-summary has been stale since 2026-09-12 and has no owner. 14 ledger rows written, 6 Antigravity and 8 Claude subagents. Worktrees and lane branches removed. |

Provisional completion-review baselines (the first implementation chat confirms or re-records these immediately before its first edit):

| Repo | Baseline | State |
|---|---|---|
| /Users/anthony/.claude (claude-config) | f878207 (re-recorded 2026-09-22 at lock; was 6cafe4e) | dirty outside Lane A's allowlist: `settings.json` modified; `docs/HANDOFF-stale-fleet-jobs-prompt.md` and `scheduled-tasks/om-reporting-next-plan/` untracked. Lane A records their SHA-256 before its first edit and they must be unchanged at completion. This plan file is also untracked there until integration commits it. |
| /Users/anthony/Projects/church-data-backup | 0e3cd70 | clean |
| /Users/anthony/Projects/docs-scout | d70bae3 (re-recorded 2026-09-22 at lock; was 2f66966) | clean |
| /Users/anthony/Projects/browser-shield | ee9424a | clean |
| /Users/anthony/Library/Scripts/wmc_pull.py (not in Git) | SHA-256 cd6d8b45bb4c02fd36c627fd32eb83a4edc5ffc6c6baa577da5752990882bd4c (2026-09-22) | B3 copies it to the rollback folder before its first edit |

## 5. Decisions log

Locked 2026-09-22 in the Claude Opus 5 chat that ran the silent-failure audit. Anthony answered two clickable questions.

- **Rulings.** Asked "The stale-jobs plan (now including the WMC fix) has waited on 6 rulings since Sept 10, each with a recommended answer. How do you want to rule?", he chose "All recommended (Recommended)". That is the gate phrase. Result: Q1 = A (checker reads a zoneless time as local), Q2 = A (new `failing` state), Q3 = A (audit ran versus audit found things), Q4 = A (verification ledger plus the Available offline stopgap, which Anthony does himself, extended to the WMC pull), Q5 = A (network archive daily, the two Word rebuilds weekly, one run at a time under a shared lock), Q6 = A (install deno, update yt-dlp, and a video that fails three weeks running becomes needs-manual).
- **Mode.** Asked "If you rule now, how should the fixes run?", he chose "Parallel (Recommended)", the coordinator runner already named in section 3.
- **Earlier the same day:** asked whether to add the WMC Academy pull and checker coverage to this plan, he chose "Yes, add to plan (Recommended)".
- **2026-09-22, mid-run, Q4 amended by Anthony.** Asked "why do i want them offline?" and then "but i dont want them offline. is there another way around it". The Available offline stopgap is withdrawn. Its replacement is a nightly rotating read slice, described in the Build log row above and in full at /Users/anthony/Projects/docs/runs/2026-09-10-stale-fleet-jobs/decisions/2026-09-22T21-20Z-anthony-declines-offline-stopgap.md. The code half of Q4 = A is unchanged. Open with Anthony: whether to keep the stricter rule that a local file may not be deleted unless its offsite copy was genuinely read within the last 30 days; the coordinator implemented it and recommends keeping it.
- **Lane 0 objections.** The Gemini 3.8 Flash whole-plan critic returned 6 (record: research/2026-09-22T21-05Z-L0-flash-whole-plan-critique.md); the Claude Opus 5 Lane B critic returned 18 (record: research/2026-09-22T21-15Z-L0-opus-lane-B-critique.md). Every one carries a ruling in its record file. Four were blocking-class and were fixed before or during implementation rather than deferred. Three produced allowlist amendments to this locked plan: scripts/receipt.mjs and AGENTS.md into B1, archive/refresh.mjs into B2. One (Flash objection 3) is an integration change: Lane Z step 5 cannot pass as written, because docs-scout-weekly is now over 23000 minutes old against a 12000 minute threshold, which the critic predicted would make it read `stale` rather than `failing`. That prediction was WRONG and is corrected here at the completion review (finding L3): fleet-health.sh tests `if not ok` BEFORE the staleness branch, so a job whose newest heartbeat is ok:false reads `failing` regardless of age. The live status file confirms `failing`. The practical point stands either way, and the "next natural run Sunday 2026-09-13" date has passed; Lane Z must accept `stale` for that job and name Sunday 2026-09-27 instead.
- No pushback was overruled.
