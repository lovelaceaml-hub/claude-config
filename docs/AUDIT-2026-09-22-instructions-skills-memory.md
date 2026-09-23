# Instructions, skills, agents and memory audit, September 22, 2026

**Status:** Review only. Nothing was changed except writing this report. Every item names the file and the proposed fix.

**Scope checked:** shared policy and the three adapters in `/Users/anthony/.claude/policy/`, all 28 active skills in `/Users/anthony/.claude/skills/` (plus their `references/`), the routing table, `/Users/anthony/.claude/settings.json` and `settings.local.json`, the Codex config and nine Codex agent roles in `/Users/anthony/.codex/`, every project `AGENTS.md`/`CLAUDE.md` under `/Users/anthony/Projects/`, all 107 memory files under `/Users/anthony/.claude/projects/*/memory/`, the live LaunchAgents, and the built-in audit (`/Users/anthony/.claude/scripts/audit-ai-system.sh`: 4 failures, 3 warnings).

## 1. The big picture: two rulebooks at once

There are two instruction systems running side by side:

- **The legacy system** (live today): `/Users/anthony/.claude/policy/` plus the `steps`, `lane-handoff`, `parallel-runner`, `codex-dispatch` skills and `steps/references/routing.md`.
- **The AI Project Operating System** at `/Users/anthony/AI_Project_Operating_System`: built, 1,289 tests passing, meant to replace the legacy rules (decision 0004, 2026-09-16). Its cutover has been waiting since 2026-09-17 on: the Codex live check, the Astra smoke call, lane F7's review and merge, and **your approval** of `/Users/anthony/AI_Project_Operating_System/local/cutover/2026-09-17.json`.

Six skill files already carry "scope banners" saying the AI OS wins where it applies. Until the cutover happens or is dropped, every rule question has two possible answers. Most of the model-name and routing fixes below would be rewritten by the cutover anyway, so the order of work depends on your choice (see section 8).

A second structural issue: the **rule freeze** in `/Users/anthony/.claude/skills/instruction-maintenance/SKILL.md` ("no policy or skill edits until two product plans have run through the workflow untouched") is still written as active, although at least five freeze exceptions have been made since 2026-09-10. It needs to be either lifted or reconfirmed before a cleanup.

## 2. Broken right now (fix regardless of any decision)

| # | Problem | Where | Proposed fix |
|---|---|---|---|
| B1 | Education recap Word documents cannot be built: the skill runs `NODE_PATH="/Users/anthony/Projects/website-to-word/node_modules"`, and that folder no longer exists (removed with other dependency folders). No `docx` Node library exists anywhere on the Mac. | `education-recap/SKILL.md` line 174 | Switch the build step to python-docx (the toolchain `docx-reports` already documents), or give the generator its own installed folder. |
| B2 | Education recap's description still points at `~/Documents/Video Transcripts/`, which is gone. Transcripts now live in Drive: `Anthony Mac Storage/Media/Video Transcripts`, `Anthony Mac Storage/Browser Shield/Video Transcripts`, and `Anthony Mac Storage/Church & Ministry/Cleaned Transcripts`. | `education-recap/SKILL.md` description | Replace the path with the Drive folders. |
| B3 | Today's policy change (PHI may live in Google Drive and OneDrive2) and the settings change (Fable default, pool hook, plugins off) are **not committed or backed up**. Three repositories have uncommitted work. | `claude-config`, `claude-skills`, `projects-index` | Commit and push all three (the audit's three FAILs). |
| B4 | Codex trusts your entire home folder (`/Users/anthony`), and 8 trust entries point at deleted folders. | `/Users/anthony/.codex/config.toml` `[projects.*]` | Remove the blanket home entry and the 8 dead entries. |
| B5 | Every Claude chat loads the shared policy **twice**: once through `~/.claude/CLAUDE.md`, and again because `/Users/anthony/AGENTS.md` is a symlink to the **Codex** version, which Claude reads as project instructions for any folder under your home. That adds about 20 KB of duplicate text per chat, including Codex-only rules ("Sol is the sole Codex root/controller"). In this session the two copies even differed. | `/Users/anthony/AGENTS.md` (symlink created 2026-08-10) | Confirm why it was added, then remove it (Codex already reads `~/.codex/AGENTS.md`). |

## 3. Outdated model names

| # | Problem | Where | Proposed fix |
|---|---|---|---|
| M1 | Codex now offers a **GPT-6 family** (`gpt-6-astra`, `gpt-6-sol`, `gpt-6-luna`). Your Codex default is already `gpt-6-astra` at max effort, but all Codex roles are pinned to `gpt-5.6-*`, and policy, routing and `codex-dispatch` name `gpt-5.6-luna` 30+ times. So a plain Codex chat runs Astra while every dispatched lane runs 5.6. | `/Users/anthony/.codex/config.toml` line 1; `/Users/anthony/.codex/agents/*.toml`; `SHARED-INSTRUCTIONS.md`; `routing.md`; `codex-dispatch` | Your decision (section 8): move roles to GPT-6, or set the Codex default back to 5.6 until the AI OS Astra smoke test runs. |
| M2 | "Opus 5" is named throughout (current: **Opus 5.5**); "Fable 5" in the routing table (current: **Fable 5.1**). | `routing.md` lines 27, 28, 44 and many rows; `steps`, `lane-handoff`, `parallel-runner`, `finish-and-verify`, `codex-dispatch`, `runtime-cards.md` | Rename. The rules themselves ("never Opus or Fable as a writer") still hold. |
| M3 | `settings.json` sets effort for a model key `claude-fable-5`; the current Fable is 5.1, so the setting may not apply. | `/Users/anthony/.claude/settings.json` `modelSettings` | Verify the key name in a fresh session; rename if needed. |
| M4 | Codex Spark is still listed as a fallback ("Bulk mechanical batch ... then Spark"), but the 2026-09-17 research found Spark is **refused on this account**. | `routing.md` bulk mechanical row and pools table | Remove Spark from the routes. |
| M5 | A billing-folder memory still names "Gemini 3.7 Flash". | `-Users-anthony-Projects-NEW-OPTIMUMEDICINE/memory/gemini-flash-short-tasks.md` | Update to 3.8 Flash or drop. |
| M6 | The routing table hardcodes refill days ("Codex primary Thu 3:50 PM") and its own dated note says the reset moved to Saturday. | `routing.md` pools and Timing tables | Delete the fixed days; the table already says to read `status.json` live. |

## 4. Rules that contradict each other

| # | Conflict | Where | Proposed resolution |
|---|---|---|---|
| C1 | **Who writes code by default.** Shared policy: "Codex is default writer (gpt-5.6-luna)". Routing table: implementation row is Luna. Runtime cards: "Gemini 3.8 Flash (High) is the default implementation model across all three runtimes" since 2026-09-03. | `SHARED-INSTRUCTIONS.md`; `routing.md`; `runtime-cards.md` line 51 | Pick one; fix the other two. |
| C2 | Both non-Claude adapters cite rules that no longer exist: "rule 2 of Speed first, parallel by default" and "rule 4 of Speed first, parallel by default". That numbered section was removed from the shared policy. | `CODEX-ADAPTER.md` line 8; `AGY-ADAPTER.md` line 4 | Reword to the current policy text. |
| C3 | **Fable delegation.** Claude adapter: Fable dispatches helpers only when you or the plan authorize it. A billing memory: "delegate all actual tasks to Opus/Sonnet/Haiku subagents in every chat" (Opus is also banned for fan-out). | `CLAUDE-ADAPTER.md`; `NEW-OPTIMUMEDICINE/memory/fable-coordinator-only.md` | Delete the memory; the adapter is the authority. |
| C4 | **A failed lane.** Mother's Love memory: a lane that fails review never goes back to the same writer, it goes one model higher. Shared policy: three Luna failures, then Terra. | `mothers-love/memory/failed-lane-escalates.md`; `SHARED-INSTRUCTIONS.md` | Your call which rule is current; then fix the other. |
| C5 | **PHI storage.** HSMA project memory says "PHI local-only"; the policy changed today to "cloud storage (Drive/OneDrive2), never GitHub". | `NEW-OPTIMUMEDICINE/memory/hsma-remit-project.md` | Update the memory to the new rule. |

## 5. Stale facts inside skills

| # | Problem | Where | Proposed fix |
|---|---|---|---|
| S1 | Mac environment skill is out of date in five ways: (a) says "No Homebrew", but Homebrew is installed at `/opt/homebrew` (with ffmpeg and PostgreSQL 16); (b) says "No system ffmpeg", now false; (c) the "mandatory" npx cache workaround exists because `~/.npm` was root-owned, but `~/.npm` no longer exists, so it is likely unneeded (harmless to keep); (d) the LaunchAgent list is missing about 17 live jobs (AI usage collector, Personal Flow, Personal Plaud, Left Bar, Preaching Companion, Watchman, Docs Scout, church announcements, Zoom reports, OM reporting ingest, fleet health, projects map, AI system audit, church data backup, file organizer, WMC academy file pull, Video Transcriber) and still lists four Family Budget agents that are gone; (e) lists 3 preview servers, `launch.json` has 21. | `anthony-mac-environment/SKILL.md` | Rewrite those sections from the live Mac. |
| S2 | Skills README says 27 skills; there are 28 (`live-app-release` is missing from the table). An untracked `synced/` folder (desktop-app plugin sync) sits inside the skills repository. | `/Users/anthony/.claude/skills/README.md`; `.gitignore` | Add the row; ignore `synced/`. |
| S3 | Two skills point at Claude plan files that were deleted. | `optimumedicine-billing/SKILL.md`, `anthony-projects-map/SKILL.md` | Point at the project's own plan in `docs/`. |
| S4 | `codex-dispatch` is 963 lines and `lane-handoff` 438; they load in full whenever triggered. | those two skills | Trim after the cutover decision (low priority). |
| S5 | The Creation Guide was last updated 2026-09-04, before the handoff auto-start rule and the AI OS decisions. | `/Users/anthony/.claude/docs/CREATION-GUIDE.md` | Update after section 8 decisions. |

## 6. Memory

| # | Problem | Proposed fix |
|---|---|---|
| R1 | **45 "migrated pointer" stubs** from 2026-08-10 with the same useless description ("Migrated pointer to durable project or shared instructions"). 30 are in the main Projects memory and missing from its index; the rest sit in `-Users-anthony-New` (that folder `/Users/anthony/New` does not exist), `new-song-app`, `preaching`, the old `optimumedicine`, `Family-budget`, and home. They only say "read the README", which agents do anyway. | Delete them (or move to an archive folder if you prefer). Needs your yes. |
| R2 | **Useful memories stranded** in old one-off session folders that will never load again: how to run agy headless (2026-09-06), take timestamps from the clock (2026-09-06), dashboard "sign-in expired" is a collector issue (2026-09-07), files go to cloud (2026-09-22, now in policy). | Move the first three into the main Projects memory; drop the fourth. |
| R3 | `fanout-uses-luna-not-opus`: the name says Luna, the body says Gemini Flash Medium with Sonnet fallback (2026-09-03), and both were superseded on 2026-09-10 (Gemini Flash High, Haiku for mechanical). | Rewrite as a short pointer to `routing.md` keeping only "never Opus for fan-out; set the model on every agent". |
| R4 | `spark-window-reports-false-zero` says Spark is the primary for bulk mechanical work; no longer true and Spark is refused. | Delete. |
| R5 | `browser-shield` says "Section 1 next" (2026-08-10); the Browser Shield helper and three archive jobs are live now. | Update or delete (the repo's plan is the source). |
| R6 | `the-room` memory points at a deleted skill; `preaching-curriculum` and the HMSA air ambulance appeal memory point at deleted plan files. | Fix links. |
| R7 | `greathouse-phi-remediation`: its manifest at `~/Desktop/Greathouse-PHI-Removal-Manifest.md` is gone, and two items (empty both trashes; rotate the old insurance-portal logins) have been "pending" since 2026-07-27. | Ask you: done or still open? Then close or keep. |
| R8 | `open-files-directly` (2026-08-13 workaround for file cards not opening) has never been re-tested. | Re-test once; drop if fixed. |
| R9 | Two memories repeat the shared policy word for word in spirit (`no-em-dashes`, `feedback-layman-terms`). | Harmless; drop for tidiness. |

## 7. Configuration hygiene

| # | Problem | Where | Proposed fix |
|---|---|---|---|
| H1 | Leftover one-off permissions, including `Bash(sudo systemsetup:*)` (changes macOS system settings) and a blanket `Bash(python3:*)`. | `/Users/anthony/.claude/settings.local.json` | Prune to what is still used. |
| H2 | Five synced plugins (Zoom, Operations, Design, Productivity, Cowork plugin management) are switched off in `settings.json` but their skills still appear in desktop chats; the three Zoom connectors fail sign-in (401), and the Productivity and Data plugin connectors need sign-in. | `settings.json`; Claude desktop plugin settings | Decide keep or remove; remove the Zoom connectors if unused. |
| H3 | Codex roles `doc-writer`, `tester`, `explorer` exist but no instruction mentions them; `executor_sol` is disabled. | `/Users/anthony/.codex/agents/` | Document or remove. |
| H4 | Nine dated August result documents and four finished plans sit beside the live manuals. | `/Users/anthony/.claude/docs/` | Move to `docs/archive/`. |

## 8. Decisions only Anthony can make

1. **Rule freeze:** lift it for this cleanup, or keep it (then only B1 to B5 and memory fixes proceed).
2. **Cutover:** finish the AI Project Operating System cutover first (then sections 3 and 4 get fixed by the new generated policy), or patch the legacy files now.
3. **GPT-6:** move the Codex roles to GPT-6, or put the Codex default back to 5.6 until the Astra smoke test.
4. **Failed-lane rule (C4):** "one model higher immediately" or "three Luna tries, then Terra".
5. **Memory stubs (R1):** delete the 45 pointer stubs, or archive them.

## 9. Proposed fix order and runtime

Setup for the fixes:

- **Writer:** Claude Opus 5.5 in the audit chat for the small text edits (instruction-file wording, one writer, no fan-out); `codex-dispatch` to `gpt-5.6-luna` is the policy default if you prefer the Codex lane.
- **Effort:** medium for text edits; high for B1 (education recap build step).
- **Agents:** none; one writer, one worktree (`/Users/anthony/.claude` and `/Users/anthony/.claude/skills`).
- **Reviewer:** one Sonnet 5 read of the combined diff (internal tooling: one landing round).
- **Verification:** rerun `/Users/anthony/.claude/scripts/audit-ai-system.sh`, `/Users/anthony/.claude/scripts/render-adapters.sh`, and one education recap Word build.

Order:

1. Now, no decision needed (about 15 minutes): B3 commit and push, B1 and B2 education recap, B4 Codex trust list.
2. After your answers (about 30 minutes): B5, section 6 memory cleanup, S1 Mac environment, S2, S3.
3. After the cutover decision: sections 3 and 4, then S4, S5, and section 7.

## 10. Anthony's decisions (2026-09-22, in the audit chat)

1. Rule freeze: **lifted** for this cleanup.
2. Rulebook: **finish the AI Project Operating System cutover first**; sections 3 and 4 are fixed through it.
3. GPT-6: **move everything to GPT-6** (Codex roles and rules). This overrides decision 0004's "Astra stays unconfigured until one verified smoke call".
4. Memory stubs: **delete** the 45 pointer stubs.
5. Failed-lane rule (C4): not yet answered.

## 11. Build log

- 2026-09-23, Claude Opus 5.5 in the audit chat:
  - B1 and B2 fixed: the education recap generators were already Python; the skill and `/Users/anthony/Projects/education-recaps/docs/RECAP-PLAYBOOK.md` now say to run them with the Framework Python 3.13 (python-docx verified; `word-helpers.py` loads). The description and Inputs name the Drive transcript folders.
  - B3 done except one folder: claude-config, claude-skills and education-recaps pushed; projects-index pushed without `docs/runs/2026-09-22-gmail-cleanup/` (the auto-mode classifier refused it as possible credential leakage; its scripts read Gmail app passwords from Keychain and contain none). `/scheduled-tasks/om-reporting-next-plan/` is now git-ignored because it quotes a claim reference.
  - B4 partly done: the 8 dead Codex trust entries removed (backup `/Users/anthony/.codex/config.toml.bak-2026-09-23`). The blanket `/Users/anthony` and `/Users/anthony/Projects` entries are waiting on Anthony.
  - B5 deferred to the cutover: the audit script deliberately requires `/Users/anthony/AGENTS.md` to link to the Codex policy (a stale real file there once contradicted the PHI rule), so the double loading in Claude must be solved in the AI OS install plan, not by deleting the link.
  - R1: 47 pointer stubs (not 45) moved to `~/.Trash/claude-memory-stubs-2026-09-23/`. R2: two stranded notes moved into the Projects memory, the older agy note merged into `agy-headless-inline-facts`, `files-go-to-cloud` retired. R3 rewritten, R4 retired, R5 updated, C3 retired, C5 and M5 updated; index files and links cleaned; dashes removed from edited notes.
  - S1, S2, S3 fixed and pushed.
  - Audit rerun: 2 failures (blanket Codex trust root; the Gmail cleanup folder), 2 warnings (GPT-6 default versus 5.6 roles; trust list drift).
- Still open: GPT-6 role mapping (there is no GPT-6 Terra), C4, R7, R8, section 7, and everything the cutover will regenerate (sections 3 and 4, S4, S5).
- 2026-09-23, second round of Anthony's answers: helpers keep their rank on GPT-6; remove both broad Codex entries; a failed lane moves up a model right away; start the cutover chat.
  - GPT-6 **blocked**: a one-line `codex exec` probe of `gpt-6-luna`, `gpt-6-sol` and `gpt-6-astra` each returned HTTP 400 "model is not supported when using Codex with a ChatGPT account"; `gpt-5.6-luna` answered PROBE_OK. No role or rule was changed. The Codex default `gpt-6-astra` therefore breaks any `codex exec` run that does not pass `-m`.
  - The broad `/Users/anthony` and `/Users/anthony/Projects` Codex trust entries removed (backup `/Users/anthony/.codex/config.toml.bak-2026-09-23`).
  - C4 resolved: "a unit that fails review goes at once to a fresh writer one model higher" written into `SHARED-INSTRUCTIONS.md`, `routing.md` and `codex-dispatch`; adapters rendered.
  - Greathouse (Anthony's mid-task request): 9 Greathouse documents from OneDrive (Personal) `gpt files` copied to Google Drive `My Drive/Greathouse Physical Therapy Archive/` with SHA-256 verified and a README; originals moved to the Mac Trash. Nothing else named Greathouse exists on the Mac or in the lovelace.aml Drive.
  - Audit: 0 failures after commit; 2 warnings (GPT-6 default; trust list differs from the 2026-08-26 approved list because newer projects were added).
  - Switch-on chat started 2026-09-23 in /Users/anthony/AI_Project_Operating_System ("AI Project Operating System: switch-on checks", Fable 5.1, high effort, Remote Control on), with the GPT-6 finding, the new failed-lane rule, B5, and the F7 and PLAN-03 lane states in its kickoff.
  - Codex default set back from `gpt-6-astra` to `gpt-5.6-sol` (effort max unchanged) at Anthony's choice; a `codex exec` run with no `-m` answered PROBE_OK.
