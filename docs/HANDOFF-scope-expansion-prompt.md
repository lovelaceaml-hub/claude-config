# Kickoff prompt: expand the prune to the rest of the system

Paste everything inside the fence into a fresh Claude Code chat opened in /Users/anthony/Projects.

```text
Plan the next pass of the workflow prune: expand the scope beyond instruction files and skills. This is a planning session. Use the interview skill in grill mode and end with a locked plan file and the Parallel, Steps, or Full project question. Do not implement anything in this chat.

Read first, in this order:
1. /Users/anthony/.claude/docs/PLAN-workflow-prune.md (the completed pass; read its Build log and Decisions log)
2. /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/INDEX.md and every file under /Users/anthony/Projects/docs/runs/2026-09-10-workflow-prune/decisions/
3. /Users/anthony/.claude/policy/SHARED-INSTRUCTIONS.md (now 1,724 words; the rules you operate under)
4. /Users/anthony/.claude/skills/parallel-runner/SKILL.md and /Users/anthony/.claude/skills/lane-handoff/SKILL.md (how a multi-lane plan is run and handed off after the split)

Standing facts:
- The rule freeze is in force: /Users/anthony/.claude/policy/ and /Users/anthony/.claude/skills/ are not edited until two product plans have run through the workflow untouched. A fact correction (a wrong path or a stale count) is allowed; a rule change is not. Wanted rule changes go into the run's decisions/ folder and are promoted once, later.
- Everything pre-prune is on branch archive/2026-09-10-pre-prune in both claude-config and claude-skills.
- Every agent run gets a ledger row: /Users/anthony/.claude/skills/codex-dispatch/scripts/ledger-from-transcript.py for Claude subagents (pass the transcript path, never --latest while more than one subagent is alive), ledger-append.sh for Codex and Antigravity.
- Antigravity headless lanes read only inside /Users/anthony/.claude/worktrees/** (the allow list in /Users/anthony/.gemini/antigravity-cli/settings.json). An order whose Read first points outside that path is auto-denied. Either add read_file entries for /Users/anthony/.claude/docs/** and /Users/anthony/Projects/docs/runs/** to that allow list with Anthony's approval, The two read_file entries were added on 2026-09-10 with Anthony's approval, so Antigravity lanes can now read the plan and record tree directly.
- The live-app-release skill (added 2026-09-10 at Anthony's direction) governs any change to a project with a live URL: branch first, then Anthony chooses full replace or an opt-in switch at release time. Plans that touch deployed apps must route their release step through it.
- Default writer is Gemini 3.8 Flash with Luna as the alternate; Sonnet 5 is a fine choice for judgment-heavy prose when the Claude weekly pool has headroom (check the session start pool line). No Opus reviewers without a named reason. One landing review per lane, one completion review.

Candidate scope for this pass, to be grilled and cut, not accepted as a list:
- Scheduled automations: 37 LaunchAgents (34 loaded). Five silent-but-exit-0 jobs (claudechatarchive, church-announcements, church-announcements-summary, ai-usage-claude-refresh, song-ingest) have written nothing for weeks; two log to /tmp; the monthly audit runs only audit-ai-system.sh. See the Automation Fleet Review of 2026-09-01 in the Claude artifact gallery.
- Open project plans: preaching (LV Zion, needs a new UI baseline after the /private/tmp snapshot was lost), personal-plaud, personal-flow, browser-shield (its rebuild plan is stalled; its archive agents were staggered on 2026-09-10 but the SQLite collision is only avoided, not fixed), the two preaching-rooms-s7 plan copies that diverged.
- Per-project contracts: 36 projects with docs/ and no AGENTS.md, including browser-shield; preaching-curriculum inverts the CLAUDE.md to AGENTS.md pointer.
- Permissions: the Projects allowlist holds 32 agy --dangerously-skip-permissions grants that the codex-dispatch skill says are never used; the Codex trust list still names /Users/anthony as a trusted root plus 7 deleted paths; ~/.claude/settings.local.json auto-approves sudo systemsetup, crontab and unrestricted python3. All three are Anthony's calls and were deliberately left alone.
- Tooling debt on the freeze list: scripts/test-audit.sh in claude-config has about 150 asserts with no matching audit check (broken before the prune; the monthly job never runs it); ledger-from-transcript.py needs an agent selector; compile-lane-orders.mjs should give a read-only critic a writable record path and copy the plan into the worktree for Antigravity lanes.
- Anthony's uncommitted work: anthony-projects-map/SKILL.md and optimumedicine-billing/SKILL.md in claude-skills; README.md, docs/orchestrator-reports/notify-log.txt and the daily briefs in /Users/anthony/Projects. Ask before committing any of it.

Interview me on what I actually want from this pass before proposing lanes. Then write the plan to /Users/anthony/.claude/docs/PLAN-workflow-prune-2.md with the record tree at /Users/anthony/Projects/docs/runs/<plan-id>/, annotate every lane with model, effort, lane, review and agents, and stop at the Parallel, Steps, or Full project question.
```
