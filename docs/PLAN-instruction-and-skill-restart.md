# Instruction and skill restart

Decision record from the triage session of 2026-09-01 and 2026-09-02. Anthony asked to restart fresh across his instruction files and skills, and chose to work through what exists item by item rather than rebuild blind.

**Scope.** Instruction files and skills only. Scheduled automations and the six open project plans were deliberately left out of this pass.

**Safety.** Nothing in here is destructive without recovery: `claude-config`, `claude-skills`, `projects-index` and `app-design-system` all have private GitHub remotes, verified by the monthly audit.

## Skills: 33 today

### Drop (8)

| Skill | Why |
| --- | --- |
| `stitch-code-to-design` | Vendor-shipped with the Stitch MCP. Vendor naming (`stitch::*`), no reference to Anthony or his work, untouched since 2026-08-10. The MCP is already configured and describes itself. |
| `stitch-extract-design-md` | Same. |
| `stitch-extract-static-html` | Same. 120K. |
| `stitch-generate-design` | Same. |
| `stitch-manage-design-system` | Same. |
| `stitch-upload-to-stitch` | Same. |
| `deep-agentic-research` | Written 2026-07-18. Contains a standing self-authorization: "Spawn parallel researchers when the environment supports subagents. This skill explicitly authorizes bounded research delegation." That predates the 2026-08-29 rule that fan-out is Luna via `codex-dispatch` and never bills Claude's weekly. No active deep-research work. Rebuild if the need returns. |
| `the-room` | Describes a live daemon, menu-bar app and phone PWA at v0.8.0. Its LaunchAgent is deliberately unloaded and the repo's last commit was 2026-07-30. The project is parked; the skill described something that is not running. |

### Edit (6)

| Skill | Change |
| --- | --- |
| `docx-reports` | Two stale instructions. **1)** It tells agents to reuse `~/Projects/OptimuMedicine/scripts/build_handbook.py`, but `optimumedicine-billing` quotes Anthony: "I don't want you to view that old project at all." The file still exists, so an agent would actually open it. Remove the reference. **2)** Its Haiku and Sonnet subagent split predates the 2026-08-29 fan-out rule. Rewrite it to route through `codex-dispatch`. Keep the two-stage pattern, the Mac toolchain facts and the conventions; it already correctly defers file-format mechanics to the bundled `docx` skill. |
| `excel-workbooks` | 111 lines, mostly generic openpyxl samples that `anthropic-skills:xlsx` already covers. Cut to the "Core Toolchain on This Mac" section and the gotchas. |
| `anthony-mac-environment` | Oldest skill at 2026-07-12. Names `com.family.budget` when the real label is `com.family.budget.cloud-backup`. Predates the current LaunchAgent state, including three deliberately unloaded jobs and the Browser Shield SQLite collision. |
| `instruction-maintenance` | 2026-07-18. This is the skill that governs how rules get maintained, so it should reflect current practice before it is used to run the rest of this restart. |
| `wm-social-automations` | **Mentions are live.** Anthony confirmed he ran `scripts/Set Up WM Bot.command`, so the reading, PWP and @mentions features shipped. The "GO-LIVE PENDING" note is wrong and must be corrected. **Signal poll is stalled, not nearly done.** Last commit 2026-07-16, seven weeks, scripts and docs only. Say the stall plainly so it stops reading as almost finished. Also note the GroupMe pause guard from 2026-08-04 self-expired on 2026-08-09 and is now dead code in `functions/index.js`. |
| `build-polished-apps` | Receives the UI-first delivery paragraph moved down from `SHARED-INSTRUCTIONS.md` (see below). Stays as a symlink into `app-design-system`, which is the correct arrangement: that repo has its own private remote, tracks all 32 skill files, and the monthly audit already checks the link in five places. |

### Still to review (3)

`steps` (397 lines, the most load-bearing), `codex-dispatch` (168K, seven work-order templates and three scripts), and `interview`. Anthony asked to look at all three.

### Keep as they are (16)

The 7 Plaud skills (Anthony chose to keep the full set), `find-skills`, `education-recap`, `make-images`, `quiz-doc`, `optimumedicine-billing`, `lv-zion-firebase-apps`, `anthony-projects-map`, `project-lifecycle`, `finish-and-verify`.

`project-lifecycle`, `steps` and `finish-and-verify` were checked for overlap and found to chain cleanly rather than duplicate: start, implement, close. No consolidation needed.

## Instruction files

| Decision | Detail |
| --- | --- |
| **Duplication between policy and skills** | Keep a one-line binding rule in `SHARED-INSTRUCTIONS.md` and move the detail into the skill that owns it. Applies to the five-consecutive-failure review rule, the `Implemented-by / Reviewed-by` trailer format, and the required project documents, each of which currently appears in full in both places. The policy line keeps the rule binding when the skill never loads; the skill carries the operating detail. |
| **UI-first delivery paragraph** | Move it out of `SHARED-INSTRUCTIONS.md` into `build-polished-apps`. It is app-building detail that currently loads in every session on every runtime, and the skill that should own it does not contain it at all. Roughly 150 words. |
| **ADHD reply rules** | 600 words, a quarter of the file. Anthony chose to rewrite these together, rule by rule, rather than tighten or leave them. **Open.** |
| **All three adapters** | `CLAUDE-ADAPTER` (631 words), `CODEX-ADAPTER` (782), `AGY-ADAPTER` (414). Anthony asked to review all three. **Open.** |
| **Generated files and symlinks** | Untouched. `CODEX-AGENTS.generated.md` and `AGY-AGENTS.generated.md` are never edited by hand; `~/.codex/AGENTS.md` and `~/.gemini/GEMINI.md` stay as symlinks. Verified in sync on 2026-09-01 by re-running `render-adapters.sh` and comparing byte for byte. |
| **Per-project contracts** | Untouched in this pass. One inconsistency noted for later: `preaching-curriculum` inverts the pattern, keeping its contract in `CLAUDE.md` and the pointer in `AGENTS.md`, where the other nine do the reverse. |

## Still open

1. Rewrite the ADHD reply rules with Anthony, rule by rule.
2. Review the three adapters.
3. Review `steps`, `codex-dispatch` and `interview`.
4. Then, and only then, produce the implementation plan and run the mandatory Steps versus Full project choice.

## Build log

| Date | Entry |
| --- | --- |
| 2026-09-01 | Fleet and instruction reviews produced the inventory this triage is based on. Two changes landed before triage began, both at Anthony's request: `Bash(gcloud iam service-accounts keys create:*)` removed from the global `settings.json` allowlist, taking it from 11 grants to 10; and `SHARED-INSTRUCTIONS.md` "Last reviewed" corrected from August 22 to September 1, re-rendered into both generated files. |
| 2026-09-02 | Four-step triage completed across skills and instruction files. Decisions recorded above. Anthony declined to change the Codex trust list this pass; `/Users/anthony` remains a trusted root and the monthly audit will keep reporting it. No skill has been deleted and no instruction file edited as a result of this triage yet: this document is the decision record, not the implementation. |
| 2026-09-10 | Executed by PLAN-workflow-prune.md (record tree /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/). The 8 drops and 6 edits landed in Lane 2 and Lane 2b; the policy decisions landed in Lane 1; the steps split and template merge in Lane 3 and C1. This file is now history; the workflow prune plan is the current record. |
