# Workflow Prune 2

Plan ID: 2026-09-10-workflow-prune-2
Runner: coordinator
Coordinator: Claude / Fable 5.1 (the chat that receives the kickoff)
Record tree: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/
Follows: /Users/anthony/.claude/docs/PLAN-workflow-prune.md (complete 2026-09-10; its freeze list is the input here)

## Context

The first prune pass consolidated the policy and skills and started the rule freeze. This pass expands the scope to the things around the rules: the scheduled fleet, the scripts that run lanes and audits, the per-project contracts a non-Claude writer reads, and the permission grants nobody uses.

Interview on 2026-09-10 (grill mode) fixed the goal to two results, in this order:

1. No silent failures. Every scheduled job's real health is visible in one place, and a job past its cadence reaches Anthony.
2. The freeze list cleared. The three tooling items deferred by the first pass are fixed so the next two product plans run clean.

Grounding found that the "five silent jobs" premise from the Automation Fleet Review (2026-09-01) was wrong. All five jobs wrote today: claudechatarchive to `archive-log.txt` (06:16), ai-usage-claude-refresh to `claude-refresh.log` (03:28), church-announcements and song-ingest to `/Users/anthony/Automation/heartbeats.jsonl` (07:04, 07:08), church-announcements-summary on its Friday schedule. The review had read launchd's `StandardOutPath`, which those scripts bypass. So the defect is that nothing reads each job's actual log or heartbeat, and a real death would be missed the same way a healthy job was called dead. That is the silent failure this plan removes.

Out of this pass, each recorded in the Decisions log: product plans (preaching UI baseline, browser-shield SQLite collision, the diverged rooms-unification copies), surface reduction for its own sake, and the three permission grants Anthony keeps.

## Decisions locked

1. Goal: no silent failures, then the freeze list cleared. Nothing else is in scope.
2. Freeze ruling: scripts are not rules. The freeze on `/Users/anthony/.claude/policy/` and `/Users/anthony/.claude/skills/` covers rule text, not script behaviour, so `ledger-from-transcript.py` inside `codex-dispatch/scripts/` may be fixed now. No SKILL.md prose changes beyond a fact correction. Recorded in `decisions/` for promotion into the freeze text later.
3. Fleet: one health check, `scripts/fleet-health.sh` plus `scripts/fleet-manifest.json` in claude-config, listing every loaded `com.anthony.*` and `com.lvzion.*` job with its real evidence file (log path or heartbeat job name), its cadence, and the staleness limit. All five "silent" jobs stay loaded. Nothing is unloaded or deleted in this pass.
4. Alerting: the daily brief carries one status line per job (printed by `daily-brief-collect.sh` from the health check's output file), and a job past its limit sends one phone ping per day through `/Users/anthony/Projects/scripts/orchestrator_notify.sh`, the same channel codex-dispatch uses for failures. Quiet when healthy.
5. Contracts: an `AGENTS.md` for the five projects with open plans only: preaching, preaching-rooms-s7, personal-plaud, personal-flow, browser-shield. Where a `CLAUDE.md` exists (preaching, preaching-rooms-s7, personal-plaud) the new file names it as the canonical contract and adds only what a non-Claude writer needs. preaching-curriculum's existing pointer stays as it is. The other 31 projects get nothing.
6. Permissions: remove the 32 `agy ... --dangerously-skip-permissions` grants from `/Users/anthony/Projects/.claude/settings.local.json` and the 7 dead scratchpad entries from the Codex trust list in `/Users/anthony/.codex/config.toml`. The `/Users/anthony` trust root and the `sudo systemsetup`, `crontab`, and `python3` auto-approvals in `/Users/anthony/.claude/settings.local.json` stay, Anthony's deliberate choice on 2026-09-10. Coordinator glue with SHA-256 backups and a rollback line, as in the first pass.
7. Uncommitted work: before any lane launches the coordinator commits, content unchanged, Anthony's two skill edits in claude-skills (`anthony-projects-map/SKILL.md`, `optimumedicine-billing/SKILL.md`) and, in the Projects repo, `README.md`, `docs/orchestrator-ledger.csv`, `docs/orchestrator-reports/notify-log.txt`, the seven daily briefs, and `docs/logs/`. The briefs and logs are grepped for patient identifiers first; a hit stops the commit and goes to Anthony. `/Users/anthony/.claude/settings.json` and `scheduled-tasks/` in claude-config stay uncommitted and protected.
8. Lane shape: four writer lanes at once under one coordinator, an exception to the two-or-three cap because every lane owns disjoint files and gets exactly one landing review. Recorded in the Decisions log.
9. Tooling debt, all three items: `test-audit.sh` rewritten against the current `audit-ai-system.sh` (about 150 asserts to delete or repoint, pre-existing breakage); `compile-lane-orders.mjs` gives a read-only critic a writable record path outside its read-only cwd, and for Antigravity lanes copies the plan and INDEX into `<worktree>/.lane/` and rewrites every Read first line to those copies; `ledger-from-transcript.py` gets an `--agent <id>` selector and `--latest` refuses to run while more than one subagent transcript is being written.
10. The monthly audit job also runs `test-audit.sh` once Lane 2 lands, so the harness cannot rot unnoticed again.
11. Reviews: one Sonnet 5 landing review per lane, read-only, one round plus one confirmation. Completion review at integration: Sonnet 5, one round. No Opus reviewer: nothing here holds other people's data. Lane 0 is one Sol critic.
12. Every agent run gets a ledger row: `ledger-from-transcript.py` by transcript path for Claude subagents (never `--latest` while two subagents are alive, until Lane 3 lands), `ledger-append.sh` for Codex and Antigravity.

## Settled interfaces

### Fleet manifest shape (Lane 1)

`/Users/anthony/.claude/scripts/fleet-manifest.json`, one entry per loaded job:

```json
{
  "label": "com.anthony.song-ingest",
  "evidence": {"kind": "heartbeat", "path": "/Users/anthony/Automation/heartbeats.jsonl", "job": "song-ingest"},
  "cadence_minutes": 5,
  "stale_after_minutes": 60,
  "owner_note": "ingest under /Users/anthony/tools/song-ingest"
}
```

`evidence.kind` is `heartbeat` (newest line whose `job` matches, `ok` must be true), `log_mtime` (file modification time), or `manual` (Anthony-triggered, never flagged, listed for completeness). The writer builds the manifest from the 30 loaded `com.anthony.*` and `com.lvzion.*` plists and must record, per job, where the evidence path came from (the script's own log line, the plist's stdout path, or the heartbeat file). Deliberately unloaded agents (the-room, claude-remote-control, academy-quiz-sync) are listed with `"loaded": false` and never flagged.

### Health check output (Lane 1)

`fleet-health.sh` writes `/Users/anthony/Automation/fleet-status.json` (one object per job: label, state `ok | stale | missing-evidence | unloaded`, last evidence time, minutes since) and prints the same as one line per job. Exit 0 always; the state is in the file. `daily-brief-collect.sh` prints a `## Fleet` block from that file, one line per job that is not `ok` and one summary line when every job is `ok`. The ping fires once per job per calendar day, tracked in `/Users/anthony/Automation/fleet-ping-state.json`, title `Fleet: <label> stale`, generic body, no paths that name patient data. The new LaunchAgent template `scripts/launchagents/com.anthony.fleet-health.plist` runs daily at 06:40 local, stdout and stderr to `/Users/anthony/Library/Logs/fleet-health.log`, and the manifest lists the health check itself.

### Critic record path and Antigravity copies (Lane 2)

`compile-lane-orders.mjs` writes, for every lane whose runtime is Antigravity, `<worktree>/.lane/PLAN.md` and `<worktree>/.lane/INDEX.md` (copies at compile time) and rewrites the order's Read first lines to those paths. `.lane/` is added to the worktree's `.git/info/exclude`, never committed. For a read-only critic lane the compiled order names `<record tree>/research/<lane-id>/` as the only writable destination and the dispatcher passes it as a writable mount; when the runtime cannot mount it, the order tells the critic to print its critique to stdout and the coordinator persists it, as the first pass did.

### Ledger selector (Lane 3)

`ledger-from-transcript.py --agent <agent-id>` resolves the transcript whose file name or first line carries that id. `--latest` exits 2 with a message naming the live transcripts when more than one subagent transcript was modified in the last 120 seconds. Existing positional path usage is unchanged. Self-test: three fixture transcripts, one still "live".

### AGENTS.md shape (Lane 4)

At most 60 lines. Sections in this order: what the project is (two sentences from the README), canonical contract (names `CLAUDE.md` where one exists, else this file), hard boundaries (deploy targets, shared Firebase projects and one-way data for the LV Zion apps per the `lv-zion-firebase-apps` skill, local-only or PHI notes if any), commands (run, test, deploy, copied from README or HANDOFF, not invented), where the docs are (README quick links, `docs/HANDOFF.md`, the open plan file), and what not to do (from HANDOFF traps). No em or en dash. Nothing that is not already stated in the project's own files.

## Model, effort, agent, and reviewer block

- Coordinator: Claude / Fable 5.1. Compiles orders, commits Anthony's uncommitted work, launches lanes, runs the permission glue, reviews diffs, integrates, reports. Authors no lane content.
- Lane 0 critic: Codex / gpt-5.6-sol · high, read-only. Standing plan critic. Secondary: Claude / Sonnet 5 · high. One critic only.
- Lane 1 (fleet health, shell plus JSON plus one block in daily-brief-collect.sh): Antigravity / Gemini 3.8 Flash · high. Bounded, contract settled. Secondary: Codex / gpt-5.6-luna · high.
- Lane 2 (test-audit rewrite and compile-lane-orders changes): Claude / Sonnet 5 · high. 2,044 lines of shell test logic plus a 1,466 line Node compiler with fixtures; judgment-heavy; Claude weekly at 15 percent at planning time. Secondary: Codex / gpt-5.6-luna · high.
- Lane 3 (ledger selector, Python): Antigravity / Gemini 3.8 Flash · high. Secondary: Codex / gpt-5.6-luna · high.
- Lane 4 (five AGENTS.md files): Antigravity / Gemini 3.8 Flash · medium. Mechanical from each project's own files. Secondary: Codex / gpt-5.6-luna · medium.
- Landing reviewer, every lane: Claude / Sonnet 5 · high, read-only, one round, one confirmation.
- Completion reviewer at Lane 6: Claude / Sonnet 5 · high, one round.
- Agents inside lanes: none. Each writer works solo.
- Concurrency: Lanes 0 to 4 launch together (decision 8).
- Preflight: the coordinator reads the pool line at session start and `/Users/anthony/Projects/ai-usage-dashboard/data/status.json` before each launch; unknown is not headroom.

## Lanes

### Lane 0: Attack this plan

Setup: gpt-5.6-sol · high (fallback: Sonnet 5 · high) · Lane: Codex · Review: none (read-only critic)
Worktree: none (read-only, cwd /Users/anthony/.claude)
Depends on: none
Agents: none

Mandate per the interview skill: all material objections, severity-ranked, evidence for each; fewer than five only with a plain statement of what was checked; approval alone is not an allowed output. Output to `/Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/research/attack-sol.md`; when the sandbox blocks that write the coordinator persists stdout there. Rulings go to `decisions/`, resolved by Lane 6 before the completion review.

#### Execution envelope
- Project / unit: Workflow Prune 2: Lane 0: Attack this plan
- Lane: Codex
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune-2.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/INDEX.md, /Users/anthony/.claude/docs/PLAN-workflow-prune.md
- In scope: the plan text, the settled interfaces, the manifest premise (are all 30 loaded jobs really covered by log-mtime or heartbeat evidence), the ownership boundaries between Lanes 1 and 2 inside one repository
- Protected / out of scope: no edits, no Git state
- Acceptance: a severity-ranked objection list with evidence, persisted in research/
- Verify: the coordinator checks the mandate; a nonconforming output is re-dispatched once naming the violation
- Completion output: the objection list
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/lanes/L0.md
- Board: pending
- Critique: this lane

### Lane 1: Fleet health check

Setup: Gemini 3.8 Flash · high (fallback: gpt-5.6-luna · high) · Lane: Antigravity · Review: sonnet-5 landing, one round
  Claude: Sonnet 5 · high (spill)
  Codex: gpt-5.6-luna · high (fallback)
  Antigravity: gemini-3.8-flash-high · high
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1 (claude-config, baseline: HEAD after the pre-launch commits)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1/scripts/fleet-health.sh
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1/scripts/fleet-manifest.json
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1/scripts/daily-brief-collect.sh
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1/scripts/launchagents/com.anthony.fleet-health.plist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1/scripts/fixtures/fleet-health/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1/scripts/test-fleet-health.sh
```

#### Execution envelope
- Project / unit: Workflow Prune 2: Lane 1: Fleet health check
- Lane: Antigravity
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune-2.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/INDEX.md, /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1/scripts/daily-brief-collect.sh
- In scope: the manifest, the health check, the LaunchAgent template, the `## Fleet` block in daily-brief-collect.sh, behaviour tests under fixtures/fleet-health/ (a fake heartbeat file and fake log files with set mtimes; the test drives the script against them, never against the live fleet). The manifest is built from `ls /Users/anthony/Library/LaunchAgents/com.anthony.*.plist /Users/anthony/Library/LaunchAgents/com.lvzion.*.plist` read through the worktree copy the coordinator places at `.lane/launchagents/` (the headless gate cannot read `~/Library`); each entry records the evidence source. The ping call is `bash /Users/anthony/Projects/scripts/orchestrator_notify.sh failure --title "Fleet: <label> stale" --message "<one generic line>"`, tested with `--dry-run`.
- Protected / out of scope: every other script; `~/Library/LaunchAgents` (the coordinator installs the plist and moves left-bar's log path at integration); the live heartbeat file and live logs are read-only inputs; audit-ai-system.sh; test-audit.sh (Lane 2); no policy or skill file
- Acceptance: `bash scripts/test-fleet-health.sh` passes with at least these cases: healthy heartbeat job, stale heartbeat job, `ok:false` latest heartbeat, healthy log-mtime job, stale log-mtime job, missing evidence file, unloaded job never flagged, ping fires once per day per job; `bash scripts/fleet-health.sh --manifest scripts/fleet-manifest.json` against the real evidence paths prints one line per manifest entry and writes fleet-status.json; the manifest covers every loaded plist and names its evidence source; `plutil -lint` passes on the template; daily-brief-collect.sh stays read-only per its own two hard rules and its existing output is unchanged when the status file is absent; no em or en dash in any file the lane wrote
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L1 && bash scripts/test-fleet-health.sh && bash scripts/fleet-health.sh --manifest scripts/fleet-manifest.json && plutil -lint scripts/launchagents/com.anthony.fleet-health.plist && bash scripts/daily-brief-collect.sh 2026-09-09 | grep -c "## Fleet"`
- Completion output: the manifest entry count versus loaded plist count, test output, one sample fleet-status.json, the brief block sample
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/lanes/L1.md
- Board: pending
- Critique: Lane 0

### Lane 2: Audit harness and order compiler

Setup: Sonnet 5 · high (fallback: gpt-5.6-luna · high) · Lane: Claude · Review: sonnet-5 landing, one round
  Claude: Sonnet 5 · high
  Codex: gpt-5.6-luna · high (fallback)
  Antigravity: gemini-3.8-flash-high · high (spill)
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2 (claude-config, same baseline as L1)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2/scripts/test-audit.sh
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2/scripts/compile-lane-orders.mjs
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2/scripts/lane-launch.mjs
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2/scripts/run-monthly-audit.sh
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2/scripts/fixtures/compile-lane-orders/
```

#### Execution envelope
- Project / unit: Workflow Prune 2: Lane 2: Audit harness and order compiler
- Lane: Claude
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune-2.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/INDEX.md, /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2/scripts/audit-ai-system.sh
- In scope: (a) test-audit.sh rewritten so every assert has a matching check in the current audit-ai-system.sh; asserts with no matching check are deleted, the deletions listed in the record file by former assert name; (b) compile-lane-orders.mjs per the settled interface (critic writable record path, Antigravity `.lane/` copies and Read first rewrite, `.git/info/exclude` entry), with fixture tests for an Antigravity lane, a Codex lane (unchanged output), and a critic lane; lane-launch.mjs only if it must pass the writable path through; (c) run-monthly-audit.sh runs test-audit.sh after the audit and records a second heartbeat line `ai-system-audit-harness`, failure of either notifies
- Protected / out of scope: audit-ai-system.sh itself (read-only input; a check the harness genuinely needs that the audit lacks is listed in the record file, not added); policy/ and skills/; daily-brief-collect.sh (Lane 1); the live monthly LaunchAgent
- Acceptance: `bash scripts/test-audit.sh` exits 0 against the worktree's own audit; the assert count and the deleted-assert list are in the record file; `node scripts/compile-lane-orders.mjs --check` (or the existing fixture runner) passes with the new cases; a compiled Antigravity order's Read first lines all begin with the worktree path; a compiled Codex order is byte-identical to its pre-change fixture; run-monthly-audit.sh dry run prints both heartbeat lines; no em or en dash in any file the lane wrote
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L2 && bash scripts/test-audit.sh; echo audit-harness=$? && node scripts/compile-lane-orders.mjs --check && grep -c "Read first" scripts/fixtures/compile-lane-orders/*antigravity*/expected/*.md`
- Completion output: assert counts before and after, deleted-assert list, compiler fixture results, the exact command the monthly job now runs
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/lanes/L2.md
- Board: pending
- Critique: Lane 0

### Lane 3: Ledger agent selector

Setup: Gemini 3.8 Flash · high (fallback: gpt-5.6-luna · high) · Lane: Antigravity · Review: sonnet-5 landing, one round
  Claude: Sonnet 5 · high (spill)
  Codex: gpt-5.6-luna · high (fallback)
  Antigravity: gemini-3.8-flash-high · high
Worktree: /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L3 (claude-skills, baseline: HEAD after the pre-launch commit)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L3/codex-dispatch/scripts/ledger-from-transcript.py
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L3/codex-dispatch/scripts/fixtures/ledger-from-transcript/
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L3/codex-dispatch/scripts/test-ledger-from-transcript.sh
```

#### Execution envelope
- Project / unit: Workflow Prune 2: Lane 3: Ledger agent selector
- Lane: Antigravity
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune-2.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/INDEX.md, /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L3/codex-dispatch/scripts/ledger-from-transcript.py
- In scope: the `--agent <id>` selector and the `--latest` live-transcript refusal per the settled interface; fixtures and a test script; the usage comment at the top of the script. Freeze ruling (decision 2): this is a script fix, not a rule change. No SKILL.md edit.
- Protected / out of scope: every other file in codex-dispatch, including SKILL.md and references/; the live ledger CSV; the real transcript directory (fixtures only)
- Acceptance: `bash codex-dispatch/scripts/test-ledger-from-transcript.sh` passes: `--agent` finds the right fixture, `--agent` with an unknown id exits non-zero with a clear message, `--latest` refuses while two fixtures are "live", `--latest` works with one; positional path usage produces the same CSV row as before the change; no em or en dash in any file the lane wrote
- Verify: `cd /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L3 && bash codex-dispatch/scripts/test-ledger-from-transcript.sh && python3 codex-dispatch/scripts/ledger-from-transcript.py --help`
- Completion output: test output, the new usage text
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/lanes/L3.md
- Board: pending
- Critique: Lane 0

### Lane 4: Project contracts for the five open-plan projects

Setup: Gemini 3.8 Flash · medium (fallback: gpt-5.6-luna · medium) · Lane: Antigravity · Review: sonnet-5 landing, one round over all five diffs
  Claude: Sonnet 5 · medium (spill)
  Codex: gpt-5.6-luna · medium (fallback)
  Antigravity: gemini-3.8-flash-high · medium
Worktrees (one per repository, five sub-orders run one after another by the same writer):
  /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/preaching (baseline c6ed463)
  /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/preaching-rooms-s7 (baseline 7d76ac0)
  /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/personal-plaud (baseline 3e3d13a)
  /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/personal-flow (baseline 02905cf)
  /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/browser-shield (baseline 6e591ae)
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high read-only on landing, one round covering all five files

```allowlist
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/preaching/AGENTS.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/preaching-rooms-s7/AGENTS.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/personal-plaud/AGENTS.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/personal-flow/AGENTS.md
/Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/browser-shield/AGENTS.md
```

#### Execution envelope
- Project / unit: Workflow Prune 2: Lane 4: Project contracts for the five open-plan projects
- Lane: Antigravity
- Read first: /Users/anthony/.claude/docs/PLAN-workflow-prune-2.md, /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/INDEX.md, then per repository its README.md, docs/HANDOFF.md, CLAUDE.md where present, and the open plan file (browser-shield: docs/PLAN-1-browser-shield-rebuild.md; personal-flow: docs/PLAN-QUALITY-PARITY-RELAUNCH.md; personal-plaud: docs/PLAN-PERSONAL-PLAUD-V2.md; preaching and preaching-rooms-s7: docs/PLAN-ROOMS-UNIFICATION.md, noting the two copies differ and that the plan is not reconciled here)
- In scope: one AGENTS.md per repository per the settled shape, at most 60 lines, every statement traceable to a file in that repository. For preaching and preaching-rooms-s7 the boundaries section copies the shared-Firebase and one-way-Sheet rules the `lv-zion-firebase-apps` skill names, as they appear in the repository's own CLAUDE.md. The worship cutover is never mentioned.
- Protected / out of scope: every other file in every repository; no README edits; no plan reconciliation; no deploy
- Acceptance: five files exist; each is at most 60 lines; each names its canonical contract correctly (CLAUDE.md for preaching, preaching-rooms-s7, personal-plaud; itself for personal-flow, browser-shield); every command in each file appears verbatim in that repository's README or HANDOFF (the writer lists the source line for each); no em or en dash; the reviewer spot-checks every boundary statement against its source
- Verify: `for r in preaching preaching-rooms-s7 personal-plaud personal-flow browser-shield; do wc -l /Users/anthony/.claude/worktrees/2026-09-10-workflow-prune-2/L4/$r/AGENTS.md; done` and the writer's source-line table
- Completion output: the five files' line counts and the source-line table
- Record file: /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/lanes/L4.md
- Board: pending
- Critique: Lane 0

### Lane 6: Integration

Setup: Fable 5.1 (coordinator) · Lane: Claude · Review: sonnet-5 completion, one round
Worktree: main checkouts (`/Users/anthony/.claude`, `/Users/anthony/.claude/skills`, the five project repositories)
Depends on: L0 L1 L2 L3 L4
Agents: completion reviewer Claude / Sonnet 5 · high, read-only

Owns, in this order:

1. Rule on every Lane 0 objection in `decisions/`; accepted ones are corrected in the owning lane's worktree before merge.
2. Merge L1 then L2 into claude-config (disjoint files; a conflict is a planning gap and goes to Anthony), L3 into claude-skills, the five L4 branches into their repositories. Push every repository.
3. Glue, each with the original copied to `research/glue-backups/` with a SHA-256 line and a rollback command in `decisions/`: install `com.anthony.fleet-health.plist` into `~/Library/LaunchAgents` and bootstrap it; change `com.anthony.left-bar.plist` stdout and stderr from `/tmp/left-bar.log` to `/Users/anthony/Library/Logs/left-bar.log` and re-bootstrap; remove the 32 agy grants from `/Users/anthony/Projects/.claude/settings.local.json` and validate with `python3 -c 'import json,sys;json.load(open(sys.argv[1]))'`; remove the 7 dead scratchpad `[projects."..."]` blocks from `/Users/anthony/.codex/config.toml` and validate with `codex --version`; run `bash /Users/anthony/.claude/scripts/fleet-health.sh` once by hand and confirm one line per job.
4. Update the freeze list: append to `/Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/decisions/` one file saying which deferred items this plan closed; add the "scripts are not rules" ruling to this plan's `decisions/` as a candidate rule change for later promotion.
5. Completion review (Sonnet 5, read-only): every acceptance item across lanes, the glue rollback lines, and the ledger rows. One round; blocking-class findings only keep the gate open.
6. Ledger: every agent run in this plan has a row before the completion report. Update README quick links in the five projects only if a link to AGENTS.md is missing (one line each, coordinator glue). Remove merged worktrees and lane branches.

## Order and runner facts

Coordinator runner. Pre-launch glue first: commit Anthony's uncommitted work (decision 7, PHI grep on the briefs and logs first), create the record tree, create the seven worktrees, copy the LaunchAgent plists into `L1/.lane/launchagents/` for Lane 1's read. Then L0, L1, L2, L3, L4 launch together. Each lane gets one landing review when it lands; the writer corrects in its own worktree; one confirmation. L6 runs when every other lane is landed or recorded blocked with a reason.

Antigravity gate: `/Users/anthony/.gemini/antigravity-cli/settings.json` now allows reads under `/Users/anthony/.claude/docs/**` and `/Users/anthony/Projects/docs/runs/**` (added 2026-09-10 with Anthony's approval), so the plan and INDEX reads in Lanes 1, 3, 4 pass the gate. Anything under `~/Library` does not; hence the `.lane/launchagents/` copy. Confirm the thirteen entries before every agy launch; if any is missing, spill to Sonnet 5 and record the gate as unmet.

## Verification (end to end)

After L6: `launchctl list | grep fleet-health` shows the job loaded; `cat /Users/anthony/Automation/fleet-status.json` lists every loaded job with a state; `bash /Users/anthony/.claude/scripts/daily-brief-collect.sh` prints a `## Fleet` block; `bash /Users/anthony/.claude/scripts/test-audit.sh` exits 0; `bash /Users/anthony/.claude/scripts/run-monthly-audit.sh` writes two heartbeat lines; `python3 /Users/anthony/.claude/skills/codex-dispatch/scripts/ledger-from-transcript.py --help` shows `--agent`; compiling one Antigravity lane order from this plan produces Read first lines inside the worktree; `grep -c dangerously-skip-permissions /Users/anthony/Projects/.claude/settings.local.json` prints 0; each of the five repositories has AGENTS.md on main and pushed.

## Kickoff

Lane orders are compiled to `/Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune-2/orders/L<id>.md` by `compile-lane-orders.mjs` (the current version; Lane 2's improvements apply to later plans) and launched by the coordinator.

## Decisions log

- 2026-09-10: Goal fixed to "no silent failures" plus "clear the freeze list". Product plans (preaching UI baseline, browser-shield SQLite collision, the diverged ROOMS-UNIFICATION copies) are cut because touching them inside a workflow plan would stop those runs counting toward the freeze's two untouched product plans. Each gets its own kickoff afterwards.
- 2026-09-10: Freeze ruling, scripts are not rules. Anthony's answer to the coordinator's question; recorded here and in `decisions/` for promotion into the freeze text once the freeze lifts.
- 2026-09-10: The "five silent jobs" premise was disproven during grounding: all five wrote today to their own logs or the heartbeat file. Anthony had first unticked song-ingest on the false premise; corrected to keep all five loaded. The lane became an observability check rather than four fixes.
- 2026-09-10: Alerting is daily brief plus phone ping on a stale job, Anthony's choice over brief-only or ping-only.
- 2026-09-10: Contracts only for the five open-plan projects; 31 stub files rejected as surface without a reader. preaching-curriculum's AGENTS.md pointing at CLAUDE.md is not a defect and stays.
- 2026-09-10: Permissions: Anthony removes the 32 agy grants and 7 dead trust paths, keeps the `/Users/anthony` trust root and the sudo systemsetup, crontab, python3 auto-approvals. Deliberate; not to be raised again unless he asks.
- 2026-09-10: All uncommitted work may be committed by the coordinator before launch, content unchanged, PHI grep first.
- 2026-09-10: Four concurrent writer lanes plus a critic, exceeding the cap of two or three, because every lane owns disjoint files and gets one review round; rulings in one sitting are one attack list and four one-round reviews.
- 2026-09-10: The codex-dispatch fact correction (eleven versus thirteen allow entries) was found already applied during grounding; Lane 3 shrank to the ledger selector only.
- 2026-09-10: Defaults recorded as immaterial: health check home in claude-config scripts/; daily brief block printed by daily-brief-collect.sh; left-bar log path moved by glue; monthly job runs the harness; Sonnet 5 for Lane 2, Gemini elsewhere; academy-quiz-sync stays unloaded and its /tmp path is not touched.

## Build log

| Date | Entry |
| --- | --- |
| 2026-09-10 | Plan written after a grill-mode interview (nine questions). Baselines to be stamped by the coordinator after the pre-launch commits: claude-config (657c422 before commits), claude-skills (a26c896 before commits), preaching c6ed463, preaching-rooms-s7 7d76ac0, personal-plaud 3e3d13a, personal-flow 02905cf, browser-shield 6e591ae. Record tree created. Nothing launched. |
| 2026-09-10 | Coordinator (Fable 5.1) launched the run. Pre-launch commits, content unchanged, PHI grep clean: claude-skills a55946f, Projects 1d65dbf, claude-config 58106e4 (plan file only; settings.json and scheduled-tasks/ stay uncommitted). Baselines stamped in INDEX.md. Seven worktrees created; plist copies and loaded-label list placed at L1/.lane/. Orders compiled to orders/ with a coordinator addendum each. Preflight pools: Claude weekly 17, Fable 21, Codex primary 79, Gemini 5h 6 and weekly 40. Ruling before launch (decisions/2026-09-10T15-20Z): the Antigravity command gate cannot run bash, python3, or plutil and cannot read the evidence paths, so Lanes 1 and 3 took the plan's gate-unmet route and run as Sonnet 5 helpers; Lane 4 runs on Gemini 3.8 Flash as planned; Lane 0 on Sol read-only; Lane 2 on Sonnet 5 as planned. L0, L1, L2, L3, L4 launched together at 15:15Z. |
| 2026-09-10 | Anthony's ruling applied mid-run (decisions/2026-09-10T15-35Z-anthony-haiku-underused.md, promoted into routing.md at 15:45Z): every hygiene sweep before a landing or completion review runs on Haiku 4.5 low; mechanical coordinator glue goes to Haiku. Sweeps launched on Haiku for L1, L3, L4 (L1's Sonnet landing review had already started; its sweep findings fold in before merge); L2 and L6 get theirs when they reach review. A Haiku helper is rebuilding the INDEX.md Lanes table, which the coordinator corrupted at 15:11Z with an over-broad replace of the placeholder row. Lane runtimes unchanged: L0 Sol, L1 to L4 Sonnet 5. Status: L3 and L4 reviewed and corrected; L1 landed, review running; L0 and L2 running. |
| 2026-09-10 | Run resumed at 22:15Z by a fresh coordinator chat after the launching chat ended at about 15:45Z with L2's helper and L1's landing review lost mid-run (L2 worktree diff present, no result recorded; L1 review had no verdict). Resume order: Haiku 4.5 low completeness check of L2 against its order; Sonnet 5 high applies L0 rulings 1, 2, 4, 11 in the L1 worktree; then Haiku sweeps and Sonnet landing reviews for L1 and L2; then L6. Pools at resume: Claude weekly 24, Codex primary 97 (Sol and Luna unavailable for new work), Gemini 2. |
| 2026-09-10 | Resumed run complete at 23:05Z. L2 finished by a Sonnet 5 helper (monthly job, rulings 4, 6, 8, deleted-assert list); L1 corrected for rulings 1, 2, 4, 11 (28 tests); Haiku 4.5 sweeps clean before every review; L1 and L2 landing reviews PASS. Merged and pushed: claude-config 623f481, claude-skills 35eef39, browser-shield ee9424a, personal-flow 1261597 (cherry-picked onto main; phase/4-command-mode lacks the file), preaching 051f199 and personal-plaud 4becc19 (README links; contracts pre-existing), preaching-rooms-s7 579f726 on its tracked branch. Glue: 32 agy grants and 7 dead trust blocks removed with SHA-256 backups; fleet-health run once live (32 jobs, 8 stale, 9 pings). Not done, classifier refused writes under ~/Library/LaunchAgents: fleet-health install and left-bar log move, one script for Anthony in the record tree's research/. Completion review PASS; one should-fix corrected (ledger rows for the lost morning runs). Eight worktrees and all lane branches removed. Follow-ups recorded in the freeze-list decision file. |
| 2026-09-10 | 23:25Z: Anthony ran the LaunchAgent script; a bootout/bootstrap race on left-bar stopped it, the coordinator re-bootstrapped left-bar and installed com.anthony.fleet-health. Both loaded. Every end-to-end verification item holds. Plan complete. Open follow-ups live in /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/decisions/2026-09-10T22-47Z-workflow-prune-2-closed-deferred-items.md. |
