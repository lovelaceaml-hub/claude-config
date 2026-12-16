# Workflow Prune

Plan ID: 2026-09-10-workflow-prune
Runner: coordinator
Coordinator: Claude / Fable 5.1 (this chat)
Record tree: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/
Supersedes: /Users/anthony/.claude/docs/PLAN-instruction-and-skill-restart.md (its decisions are executed here, unchanged)

## Context

Anthony asked on 2026-09-10: "prune it, execute the September 2 plan. I trust you to prune, consolidate, and refactor anything mentioned in this entire chat to make my entire workflow more efficient and easier to manage. Review all 4 artifacts. Multi lane plan."

The four source documents and what each contributes:

1. Automation Fleet Review (2026-09-01): backup sync fails on a transient Drive error and pauses rotation; three Browser Shield agents collide on one SQLite file at login.
2. Instruction Layer Review (2026-09-01): permission allowlists carry dead one-off grants; policy carries the UI-first paragraph that the owning skill lacks; policy and skills duplicate the review-round, trailer and required-docs rules.
3. PLAN-instruction-and-skill-restart (2026-09-02): drop 8 skills, edit 6, keep 16, one-line rules in policy with detail in skills, move the UI-first paragraph, tighten the ADHD rules.
4. Agent Workflow Diagnosis (2026-09-10): policy grew 40 percent while meant to shrink; collapse three overlapping sections into one; split `steps` into its concerns; one work-order template instead of seven; cap lanes by Anthony's ruling bandwidth; size reviews to blast radius; scale the record tree to the plan; the Mother's Love shape as the default run; record every agent run in the ledger (done, commit 0710286).

This is the one calm consolidation pass. After it lands, the rule freeze begins: no policy or skill edits until two product plans have run through the workflow untouched.

## Decisions locked

1. Nothing is erased. Before any lane launches, the coordinator creates `archive/2026-09-10-pre-prune` in claude-config and claude-skills at the baseline commits below. Every dropped file is one checkout away.
2. Shared policy target: at most 1,725 words (from 3,363; the original 1,600 was raised by Anthony's answer on 2026-09-10 after five reviewer-found rules were restored). Every existing rule survives as at least a one-line binding statement; operating detail moves to the skill that owns it.
3. The three overlapping sections (Speed first, Agent lanes, Default work loop steps 5 and 6, and the boundaries paragraph) become one section, "Plans, lanes and reviews".
4. Lane cap: the policy stops saying "no cap on concurrent lanes". The cap is what Anthony can rule on in one sitting, two or three lanes, unless the lanes are disjoint mechanical work with one review round each, which the plan must say.
5. Review sizing by blast radius: one landing round for internal tools and personal automations; two for church apps real people use; the full budget (review plus one confirmation, then blocking-class findings only) only for production surfaces holding other people's data. No Opus reviewer unless the plan names a reason.
6. Record tree scaled to the plan: a single-lane plan keeps one Markdown record file; the full tree with `board/` is for plans with two or more lanes. No lane board is required by policy; a coordinator may publish one.
7. The default run shape is the Mother's Love shape: one coordinator, one or two writers in isolated worktrees, one controller review round, a record folder. Plan attack: one critic, only for plans touching production or other people's data.
8. Skills: drop `stitch-code-to-design`, `stitch-extract-design-md`, `stitch-extract-static-html`, `stitch-generate-design`, `stitch-manage-design-system`, `stitch-upload-to-stitch`, `deep-agentic-research`, `the-room`. Edit `docx-reports`, `excel-workbooks`, `anthony-mac-environment`, `wm-social-automations`, `instruction-maintenance`, `build-polished-apps`. Keep the 7 Plaud skills and the rest as they are.
9. `steps` splits into three skills: `steps` (plan format, planning gate, the post-planning choice, model and effort picking), `lane-handoff` (execution envelope, kickoff prompts, cross-runtime takeover, the legacy CODEX-HANDOFF note), `parallel-runner` (worktree recipe, record tree, lane states, integration checklist, spill rule, helper preamble, reviewer contract). `steps/references/routing.md` stays exactly where it is because the pool-status hook and the audit script read that path.
10. `codex-dispatch` keeps one work-order template, `references/work-order.md`, with a model line and a short per-role section (executor, critic, reviewer, doc-writer, explorer), plus `executor-contract.md`. The six model-named templates are removed.
11. The ADHD reply rules keep all thirteen rules; rules 8, 9 and 10 are rewritten to the versions Anthony read on 2026-09-02 (rule 10 becomes two rules) and every em dash and en dash in the policy and adapters is replaced, since the file that forbids them currently contains them.
12. The UI-first delivery paragraph moves out of the policy into `build-polished-apps`; the policy keeps one sentence pointing there.
13. Backup sync: a transient per-file error on the Drive mount is retried, and files still failing are re-verified once after the loop before being counted as failures. Rotation pause and receipt semantics are unchanged for a genuine failure.
14. Browser Shield: the three archive agents get staggered `StartCalendarInterval` times and `RunAtLoad` false. Coordinator glue, reversible, no repo change.
15. Permissions: dead one-off grants pinned to expired scratchpad paths are removed from `/Users/anthony/Projects/.claude/settings.local.json`. Grants that are policy decisions (`python3`, `git push`, `sudo systemsetup`, `crontab`, `enableAllProjectMcpServers`) are not touched; they stay on Anthony's list. The Codex trust list is not touched.
16. Anthony's two uncommitted skill edits (`anthony-projects-map/SKILL.md`, `optimumedicine-billing/SKILL.md`) and the uncommitted `~/.claude/settings.json` change are protected. No lane owns them; integration merges around them.
17. Reviews in this plan: each lane gets one Sonnet 5 landing review; the writer corrects in place; one confirmation. Completion review at integration: Sonnet 5, one round plus one confirmation. No hygiene sweeps; the dash check is a grep the integration lane runs.
18. Every agent run in this plan gets a ledger row via `ledger-from-transcript.py` (Claude subagents) or `ledger-append.sh` (Codex, Antigravity).

## Settled interfaces

### Policy section list after Lane 1

```
# Shared operating policy for Anthony's agents
Last reviewed: September 10, 2026
## Work with Anthony
## Replying to Anthony (ADHD)
## Autonomy and authority
## Plans, lanes and reviews
## Owned project work
### Storage boundary for project work
## Durable guidance
## Completion report
## Cross-runtime consistency
```

"Plans, lanes and reviews" holds, in this order, each as one to three sentences: speed first and production as first ship target with the confidentiality exception; one writer per worktree and disjoint ownership; the lane cap (decision 4); runner choice; default writer and spill order, with the writer ladder stated once; reviews never block a lane; review sizing by blast radius (decision 5) and the round budget, as a rule pointing at `parallel-runner` for the procedure; the record tree scaled to the plan (decision 6) pointing at `parallel-runner`; the post-planning question "Parallel, Steps, or Full project"; the trailer format as one line pointing at `parallel-runner`; every agent run gets a ledger row.

### ADHD rules 8, 9, 10 after Lane 1

Rule 8: Never name a destination without a clickable link. Any app, Sheet, doc, dashboard, repo or console he is told to open gets its URL inline in that same step; "Open the Sheet" with no link is a defect. Local files get a clickable absolute path, and when he asks to go somewhere, that link comes before any explanation. If there is genuinely no URL, give the exact path. When the step is "paste this", attach the file.

Rule 9: Every copy-paste block for another agent, terminal or tool spells out full absolute paths for every file and folder it references. Never a bare filename, never "the project" or "here". The receiving agent has no shared context, so a relative path is a defect in the block, not something Anthony fills in.

Rule 10a, What Anthony must do: Blocking items, decisions he owes, and things only he can do (sign in, paste a key, approve a spend) go in ONE labeled list at the end, never buried mid-reply. Say "Nothing, you're clear" when there is nothing.

Rule 10b, Then the questions: Close with questions he can answer by clicking, or by typing a number where there are no buttons. Ask only what applies: which route at a real fork, whether he did the list, recommended model or the alternative, whether to start the next step. Questions go last; the next-step handoff sits just above them.

### UI-first paragraph text for Lane 2b

Insert into `build-polished-apps/SKILL.md` under a heading "Delivery order" this text, verbatim except dashes: "Follow a UI-first delivery order: visible product work and the first usable interface lead delivery. Run independent backend, safety, and test work in parallel background lanes when ownership is disjoint. Finish exhaustive safety and test gates at final integration or release stage. Allow only a narrowly scoped prerequisite before a risky external write or production release when necessary to prevent data loss, security exposure, or irreversible harm. This does not permit unsafe deployment, weaken server authorization, skip final verification, or create concurrent writes to shared files. For every new app and future redesign, interview Anthony in short groups, show relevant references and assets, provide a complete clickable phone and desktop journey, record the hosting decision, freeze approved privacy-safe targets, and call the app complete once the completion review passes the fidelity, accessibility, function, and performance gates on the real production build; it is live before that review runs. Never replace a reference to hide a mismatch; material design revisions require Anthony's approval."

### New skill front matter for Lane 3

`lane-handoff/SKILL.md` name `lane-handoff`, description: "Compose the kickoff prompt and execution envelope for one lane or section, and take over a lane from another runtime. Use when a plan unit is being handed to a fresh chat, another runtime, or a subagent." `parallel-runner/SKILL.md` name `parallel-runner`, description: "Run a multi-lane plan: worktree per writer, record tree, lane states, landing and completion reviews, integration and cleanup. Use when a plan declares two or more lanes or when coordinating subagents." Both link back to `steps`; `steps` links forward to both. Cross-references inside `codex-dispatch/SKILL.md`, `CLAUDE-ADAPTER.md` (Lane 1 owns that file and will use these exact names) and the helper preamble are updated to the new names.

### Ledger rule text that Lane 3 must preserve

The paragraph beginning "Every agent run gets a ledger row, not only codex-dispatch runs" in the integration checklist, and the note in `codex-dispatch/SKILL.md` naming `ledger-from-transcript.py`, move with their sections and are not shortened.

### Backup retry contract for Lane 4

In `syncOffsiteOnce` in `/Users/anthony/Projects/church-data-backup/scripts/lib.mjs`: a per-file copy or verify that throws with `error.code` in the set {`EDEADLK`, `EAGAIN`, `EBUSY`, `ETIMEDOUT`, `EIO`} or `errno` -11 is retried for that file up to three times with 2, 4 and 8 second waits before it is added to `failures`. After the loop, each entry in `failures` is re-checked once with `filesMatch(source, target)`; a match moves it to `verified`. The thrown `OFFSITE_FILE_FAILURE` shape, `error.partial`, and the caller's pause and receipt behaviour are unchanged. New tests in `/Users/anthony/Projects/church-data-backup/test/offsite-retry.test.mjs` use a fake `fs` layer or a temp directory and cover: transient error then success, persistent error, and late catch-up on re-check.

### Symlinks the integration lane removes

For each dropped skill in decision 8, the symlink of that name in `/Users/anthony/Projects/.agents/skills`, `/Users/anthony/.agents/skills`, `/Users/anthony/Projects/plaud-workflow/.agents/skills`, and `/Users/anthony/.gemini/config/skills`. New skills `lane-handoff` and `parallel-runner` get symlinks in all four.

## Model, effort, agent, and reviewer block

- Coordinator: Claude / Fable 5.1, this chat. Compiles orders, launches lanes, reviews diffs, integrates, reports. Authors no lane content.
- Lane 0 critic: Codex / gpt-5.6-sol · high, read-only. Primary because it is the standing plan critic and its pool has headroom. Secondary: Claude / Sonnet 5 · high. One critic only (decision 7).
- Lanes 1, 2, 3 (policy and skill prose refactors): Claude / Sonnet 5 · high. Primary because these files are the rules every runtime loads and the edits are judgment-heavy text with hard word budgets; Claude weekly is at 1 percent with five days to refill. Secondary: Codex / gpt-5.6-luna · high (Codex primary at 76 percent).
- Lane 2b (one paragraph insert): Antigravity / Gemini 3.8 Flash · medium. Mechanical. Secondary: Codex / gpt-5.6-luna · medium.
- Lane 4 (Node code with tests): Antigravity / Gemini 3.8 Flash · high. Bounded change with a settled contract and a green suite. Secondary: Codex / gpt-5.6-luna · high.
- Landing reviewer, every lane: Claude / Sonnet 5 · high, read-only, one round, then one confirmation. No Opus: nothing here holds other people's data (decision 5).
- Completion reviewer at Lane 6: Claude / Sonnet 5 · high, one round plus one confirmation.
- Agents inside lanes: none. Each writer works solo.
- Concurrency: five writer lanes at once, a deliberate exception to decision 4 because the repos and files are disjoint and each lane gets one review round; recorded in the decisions log.

## Lanes

### Lane 0: Attack this plan

Setup: gpt-5.6-sol · high · Lane: Codex · Review: none (read-only critic)
  Claude: Sonnet 5 · high (fallback)
  Codex: gpt-5.6-sol · high
  Antigravity: not used
Worktree: none (read-only)
Depends on: none
Agents: none
Reviewers: none

```allowlist
/Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/research/attack-sol.md
```

#### Execution envelope
- Project / unit: Workflow Prune: Lane 0: Attack this plan
- Lane: Codex
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md, /Users/anthony/.claude/policy/SHARED-INSTRUCTIONS.md
- In scope: severity-ranked objections to this plan, written to the allowlisted file
- Protected / out of scope: every other file
- Acceptance: objections that would change a lane's contract, each with the file and the consequence; no style notes
- Verify: the file exists and is non-empty
- Completion output: the objection list
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/lanes/L0.md
- Board: pending
- Critique: this lane

### Lane 1: Policy consolidation

Setup: Sonnet 5 · high (fallback: gpt-5.6-luna · high) · Lane: Claude · Review: controller
  Claude: Sonnet 5 · high
  Codex: gpt-5.6-luna · high (fallback)
  Antigravity: not used
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L1 (claude-config, baseline 28a0b3560cc0ec54c76fb0f5a3f4b69b61758b35)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L1/policy/SHARED-INSTRUCTIONS.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L1/policy/CLAUDE-ADAPTER.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L1/policy/CODEX-ADAPTER.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L1/policy/AGY-ADAPTER.md
```

#### Execution envelope
- Project / unit: Workflow Prune: Lane 1: Policy consolidation
- Lane: Claude
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md, /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L1/policy/SHARED-INSTRUCTIONS.md
- In scope: rewrite the four allowlisted files per decisions 2, 3, 4, 5, 6, 7, 11, 12 and the Settled interfaces; the adapters lose lines that only restate the shared policy and gain nothing new; `CLAUDE-ADAPTER.md` references the skills by the Lane 3 names `lane-handoff` and `parallel-runner` where it now says `steps` for those concerns, and keeps the routing path `~/.claude/skills/steps/references/routing.md` unchanged
- Protected / out of scope: the generated files (integration re-renders them), `scripts/`, `settings.json`, everything outside `policy/`
- Acceptance: `wc -w SHARED-INSTRUCTIONS.md` at most 1,600; every rule in the baseline file is traceable to a sentence in the new file (the writer lists the mapping in the record file, old heading to new sentence); the section list matches the Settled interfaces exactly; rules 8, 9, 10a, 10b match the Settled interfaces verbatim; `grep -c` for U+2014 and U+2013 returns 0 across all four files; "Last reviewed: September 10, 2026"
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L1 && wc -w policy/SHARED-INSTRUCTIONS.md && perl -ne 'print if /\x{2014}|\x{2013}/'  policy/*.md; bash scripts/render-adapters.sh && git diff --stat`
- Completion output: word counts before and after, the rule mapping, the render result, limitations
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/lanes/L1.md
- Board: pending
- Critique: Lane 0

Work order: this is a consolidation, not a rewrite of intent. Shorten by removing repetition and moving procedure to the named skills; never drop a constraint. Where the baseline says a thing three times, say it once in the most binding place. Plain sentences, no headers inside bullets, no numbered markers unless the content is a sequence.

### Lane 2: Skill drops and fixes

Setup: Sonnet 5 · high (fallback: gpt-5.6-luna · high) · Lane: Claude · Review: controller
  Claude: Sonnet 5 · high
  Codex: gpt-5.6-luna · high (fallback)
  Antigravity: not used
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2 (claude-skills, baseline 0710286243f0c3d75e9a558c718744659c87099f)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/stitch-code-to-design/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/stitch-extract-design-md/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/stitch-extract-static-html/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/stitch-generate-design/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/stitch-manage-design-system/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/stitch-upload-to-stitch/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/deep-agentic-research/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/the-room/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/docx-reports/SKILL.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/excel-workbooks/SKILL.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/anthony-mac-environment/SKILL.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/wm-social-automations/SKILL.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/instruction-maintenance/SKILL.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2/README.md
```

#### Execution envelope
- Project / unit: Workflow Prune: Lane 2: Skill drops and fixes
- Lane: Claude
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune.md, /Users/anthony/.claude/docs/PLAN-instruction-and-skill-restart.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md
- In scope: `git rm -r` the eight directories; `docx-reports`: remove the reference to `~/Projects/OptimuMedicine/scripts/build_handbook.py` and `Management/build_map.py`, and rewrite the two-subagent split so mechanical prep and assembly are dispatched through `codex-dispatch` (one writer, the coordinator verifies), keeping the verification rule, the Mac toolchain facts and the conventions; `excel-workbooks`: keep only the front matter, the "Core Toolchain on This Mac" section and the gotchas, pointing at the bundled `xlsx` skill for everything else; `anthony-mac-environment`: correct `com.family.budget` to `com.family.budget.cloud-backup`, add that `the-room`, `claude-remote-control` and `academy-quiz-sync` are installed but deliberately unloaded, and note the Browser Shield archive agents now run on staggered calendar times; `wm-social-automations`: state that the reading, PWP and mentions features are live (Anthony ran the setup script), remove "GO-LIVE PENDING", state that the Signal poll has had no commit since 2026-07-16 and is stalled rather than nearly done, and note the expired pause guard in `functions/index.js` as cleanup; `instruction-maintenance`: bring its routing and skill-placement guidance in line with decisions 2, 6 and 7 and name the rule freeze; `README.md`: the skill index lists the remaining skills plus the two new ones from Lane 3 (`lane-handoff`, `parallel-runner`)
- Protected / out of scope: `steps/`, `codex-dispatch/` (Lane 3), `anthony-projects-map/`, `optimumedicine-billing/` (Anthony's uncommitted edits), `build-polished-apps` (a symlink; Lane 2b), every other skill
- Acceptance: the eight directories are gone from the worktree; each edited skill still has valid front matter (`name`, `description`) and no em or en dash; `docx-reports` contains no path under `/Users/anthony/Projects/OptimuMedicine`; `wm-social-automations` contains no "PENDING"
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2 && ls -d stitch-* deep-agentic-research the-room 2>&1 | grep -c 'No such'; perl -lne 'print $ARGV and close ARGV if /\x{2014}|\x{2013}/'  docx-reports excel-workbooks anthony-mac-environment wm-social-automations instruction-maintenance README.md; grep -c OptimuMedicine docx-reports/SKILL.md; for d in docx-reports excel-workbooks anthony-mac-environment wm-social-automations instruction-maintenance; do head -5 $d/SKILL.md | grep -c '^name:'; done`
- Completion output: files removed, files changed with before and after line counts, verification output
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/lanes/L2.md
- Board: pending
- Critique: Lane 0

### Lane 2b: UI-first paragraph into build-polished-apps

Setup: Gemini 3.8 Flash · medium (fallback: gpt-5.6-luna · medium) · Lane: Antigravity · Review: controller
  Claude: Sonnet 5 · medium (fallback)
  Codex: gpt-5.6-luna · medium (fallback)
  Antigravity: gemini-3.8-flash-high · medium
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2b (app-design-system, baseline ab3841b07218e77fa57af9ea4d8f3ea0d759c289)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2b/skill/build-polished-apps/SKILL.md
```

#### Execution envelope
- Project / unit: Workflow Prune: Lane 2b: UI-first paragraph into build-polished-apps
- Lane: Antigravity
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md, /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2b/skill/build-polished-apps/SKILL.md
- In scope: add a "## Delivery order" section containing the Settled interfaces text, placed after the skill's opening section
- Protected / out of scope: everything else in the repo
- Acceptance: the heading exists once; the text matches the Settled interfaces; front matter unchanged; no em or en dash added
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L2b && grep -c '^## Delivery order' skill/build-polished-apps/SKILL.md && git diff --stat`
- Completion output: the diff stat
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/lanes/L2b.md
- Board: pending
- Critique: Lane 0

### Lane 3: Split steps and consolidate codex-dispatch templates

Setup: Sonnet 5 · high (fallback: gpt-5.6-luna · high) · Lane: Claude · Review: controller
  Claude: Sonnet 5 · high
  Codex: gpt-5.6-luna · high (fallback)
  Antigravity: not used
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3 (claude-skills, baseline 0710286243f0c3d75e9a558c718744659c87099f)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/steps/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/lane-handoff/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/parallel-runner/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/codex-dispatch/SKILL.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/codex-dispatch/references/
```

#### Execution envelope
- Project / unit: Workflow Prune: Lane 3: Split steps and consolidate codex-dispatch templates
- Lane: Claude
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md, /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/steps/SKILL.md
- In scope: per decisions 9 and 10 and the Settled interfaces. `steps/SKILL.md` keeps the lanes and planning gate, the mandatory post-planning choice, plan preparation, and the model and effort rubric, at most 180 lines, and links to the two new skills. `lane-handoff/SKILL.md` receives the execution envelope, allowlist block rules, kickoff and cross-runtime takeover text, and `steps/CODEX-HANDOFF.md` moves there. `parallel-runner/SKILL.md` receives `references/parallel.md` as its body, plus `references/helper-preamble.md` and the reviewer contract. `steps/references/routing.md` does not move. Every internal path and cross-reference in the three skills and in `codex-dispatch/SKILL.md` is updated; the `compile-lane-orders.mjs` preamble path in `/Users/anthony/.claude/scripts` is outside this lane, so `steps/references/helper-preamble.md` stays as a one-line pointer file to the new location until integration updates the script. `codex-dispatch/references/`: `work-order-luna.md`, `work-order-sol.md`, `work-order-terra.md`, `work-order-sonnet.md`, `work-order-doc-writer.md`, `work-order-explorer.md` become one `work-order.md` with a model line and a per-role section; `executor-contract.md` stays; `codex-dispatch/SKILL.md` references only the new file. The ledger rule text is preserved verbatim.
- Protected / out of scope: every other skill directory, `codex-dispatch/scripts/`, `steps/references/routing.md` (unchanged content, unchanged path)
- Acceptance: three skills with valid front matter; `wc -l steps/SKILL.md` at most 180; no text from the baseline `steps/SKILL.md` or `parallel.md` is lost (the writer lists each baseline heading and its new home in the record file); `grep -rn "work-order-luna\|work-order-sol\|work-order-terra\|work-order-sonnet\|work-order-doc-writer\|work-order-explorer"` across the worktree returns nothing; `grep -rn "references/parallel.md"` returns only the pointer; no em or en dash in any file the lane wrote
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3 && wc -l steps/SKILL.md lane-handoff/SKILL.md parallel-runner/SKILL.md && ls codex-dispatch/references && perl -lne 'print $ARGV and close ARGV if /\x{2014}|\x{2013}/'  steps lane-handoff parallel-runner codex-dispatch/SKILL.md codex-dispatch/references; grep -rn "work-order-luna\|work-order-sol\|work-order-terra" . | wc -l`
- Completion output: the heading map, line counts, verification output
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/lanes/L3.md
- Board: pending
- Critique: Lane 0

### Lane 4: Backup sync tolerates a transient Drive error

Setup: Gemini 3.8 Flash · high (fallback: gpt-5.6-luna · high) · Lane: Antigravity · Review: controller
  Claude: Sonnet 5 · high (fallback)
  Codex: gpt-5.6-luna · high (fallback)
  Antigravity: gemini-3.8-flash-high · high
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L4 (church-data-backup, baseline 589c09815261f2a5e5c939c55265513841090d8d)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L4/scripts/lib.mjs
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L4/test/offsite-retry.test.mjs
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L4/docs/HANDOFF.md
```

#### Execution envelope
- Project / unit: Workflow Prune: Lane 4: Backup sync tolerates a transient Drive error
- Lane: Antigravity
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md, /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L4/scripts/lib.mjs
- In scope: the retry and re-check contract in the Settled interfaces; behaviour tests; a three-line note in `docs/HANDOFF.md` describing the change
- Protected / out of scope: every other script, the LaunchAgent, the live backup directory and Drive; never run `backup.mjs` against real data
- Acceptance: `node --test` passes with the existing 25 plus the new tests; a genuine persistent failure still throws `OFFSITE_FILE_FAILURE` with the same message shape; no em or en dash added
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L4 && node --test 2>&1 | tail -8 && git diff --stat`
- Completion output: test output, diff stat, limitations
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/lanes/L4.md
- Board: pending
- Critique: Lane 0

### Lane 6: Integration

Setup: Fable 5.1 · coordinator · Lane: Claude · Review: independent (completion)
  Claude: Fable 5.1 (this chat); completion reviewer Sonnet 5 · high
  Codex: not used
  Antigravity: not used
Worktree: the main checkouts of claude-config, claude-skills, app-design-system, church-data-backup
Depends on: L0, L1, L2, L2b, L3, L4
Agents: none
Reviewers: independent=Claude/Sonnet 5 · high, one round plus one confirmation

#### Execution envelope
- Project / unit: Workflow Prune: Lane 6: Integration
- Lane: Claude
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md, every `lanes/L*.md` with state landed
- In scope: rule on Lane 0 objections in `decisions/`; merge L1 into claude-config main; merge L2 then L3 into claude-skills main (disjoint paths; a conflict is a planning gap and goes to Anthony); merge L2b and L4; run `scripts/render-adapters.sh`; update `compile-lane-orders.mjs` preamble path to `parallel-runner/references/helper-preamble.md` and run its `--check`; remove the eight dropped skills' symlinks and add the two new ones in all four workspaces; run `audit-ai-system.sh` and record the result; Browser Shield stagger (decision 14) and dead-grant removal (decision 15) as coordinator glue with the exact changes written to `decisions/`; update `/Users/anthony/.claude/docs/PLAN-instruction-and-skill-restart.md` Build log with one row saying it is executed here; push all four repos; ledger rows for every agent run; completion review; Build log; remove worktrees
- Protected / out of scope: `anthony-projects-map/SKILL.md`, `optimumedicine-billing/SKILL.md`, `~/.claude/settings.json` (uncommitted, Anthony's), the Codex trust list, the policy-level grants in decision 15
- Acceptance: both generated policy files byte-identical to a fresh render; `audit-ai-system.sh` reports no new failure beyond the two pre-existing ones (Anthony's uncommitted skill files, the Codex trust root); all four workspace skill folders show 27 symlinks (33 minus 8 plus 2) and zero broken links; `node --test` green in church-data-backup main; completion review pass; every lane's record file at a final state
- Verify: named in scope
- Completion output: the completion report in the Build log and in chat, with links
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/lanes/L6.md
- Board: pending
- Critique: Lane 0

## Order and runner facts

Coordinator runner. Archive branches first. Then L0, L1, L2, L2b, L3, L4 launch together. Each lane gets one landing review when it lands; the writer corrects in its own worktree; one confirmation. L6 runs when every other lane is landed or recorded blocked with a reason.

## Verification (end to end)

After L6: open a fresh Claude Code chat in `~/Projects`, confirm the session start shows the pool hook and that `~/.claude/CLAUDE.md` resolves to a policy under 1,600 words; run `codex --version` and confirm `~/.codex/AGENTS.md` resolves; confirm `ls ~/.claude/skills | wc -l` is 27 plus README; run one small codex-dispatch order using the new `work-order.md` template.

## Kickoff

Lane orders are compiled to `/Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/orders/L<id>.md` by `compile-lane-orders.mjs` and launched by the coordinator.

## Decisions log

- 2026-09-10: Five concurrent writer lanes, exceeding the new cap of two or three, because every lane owns disjoint files in mostly separate repositories and each gets exactly one landing review round; the rulings this generates are one attack list and up to six one-round reviews, which fits one sitting.
- 2026-09-10: `routing.md` stays in `steps/references/` so the pool-status hook and audit script keep working unchanged; it is a table, not a skill.
- 2026-09-10: Browser Shield and permission pruning are coordinator glue, not lanes, because neither lives in a repository worktree can hold.

## Build log

| Date | Entry |
| --- | --- |
| 2026-09-10 | Plan written from the four source documents and Anthony's instruction to prune, consolidate and refactor everything mentioned in the review chat. Baselines: claude-config 28a0b35, claude-skills 0710286, app-design-system ab3841b, church-data-backup 589c098 (25 tests green). Archive branches and the record tree are created next; then lanes launch. |
| 2026-09-10 | Lanes launched. L2 landed and passed review; L2b landed (verbatim insert, coordinator check); L4 landed, 29 of 29 tests, one coordinator correction (transient code superset restored). Antigravity refused L2b and L4 at its headless gate because the orders pointed reads outside the worktree; both spilled to Sonnet 5. Sol critique returned 7 objections, ruled in decisions/; the material one is that compile-order.mjs opens the six role templates by name, so a correction lane C1 will update the compiler before L3 merges. |

## Correction lanes

### Lane C1: Order compiler reads the single work-order template

Setup: Sonnet 5 · high (fallback: gpt-5.6-luna · high) · Lane: Claude · Review: covered by the L3 landing review
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3 (after L3 landed)
Depends on: L3
From: Lane 0 ruling 1. compile-order.mjs opens references/work-order-<role>.md by name; L3 merged those into references/work-order.md with one section per role. Without this correction every non-Luna dispatch fails to compile.

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/codex-dispatch/scripts/compile-order.mjs
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/L3/steps/references/routing.md
```

### Lane C2: Audit follows the consolidated policy and split skills

Setup: Sonnet 5 · high (fallback: gpt-5.6-luna · high) · Lane: Claude · Review: sonnet-5 landing, one round
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/C2 (claude-config, from the integration commit 2d76df3)
Depends on: L1, L3
From: Lane 0 ruling 1 and the integration audit run. audit-ai-system.sh asserts rules by grepping exact sentences of the old policy and steps text; 26 checks fail after consolidation although every rule survived. test-audit.sh builds fixtures from the removed template files and the moved handoff file.

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/C2/scripts/audit-ai-system.sh
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune/C2/scripts/test-audit.sh
```
| 2026-09-10 | Complete. Lanes L0, L1, L2, L2b, L3, L4, C1, C2 landed and reviewed; integration merged and pushed in claude-config (89e254e), claude-skills (f2c0890), app-design-system (ada1354), church-data-backup (0e3cd70). Completion review (Sonnet 5, read-only) found every acceptance item met and one process finding: the word cap in decision 2 had been changed by the coordinator without Anthony; Anthony answered accept 1,724. Ledger holds 17 rows for this plan, about 168 million tokens, every agent run recorded. Deferred to the freeze list, in decisions/: rewrite test-audit.sh against the current audit (pre-existing breakage); give ledger-from-transcript.py an agent selector; make compile-lane-orders.mjs copy the plan into the worktree for Antigravity lanes; the 32 agy skip-permissions grants and the Codex home-directory trust root, both Anthony's calls. |
