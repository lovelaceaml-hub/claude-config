# Run: Sample Widget Plan

Plan ID: sample-widget-plan
Plan file: /Users/anthony/.claude/plans/sample-widget-plan.md
Runner: coordinator (one sample chat)
Started: 2026-09-01T10:00Z
Coordinator: Sample Coordinator

## Baselines

| Repo | Path | Branch | Baseline HEAD |
|---|---|---|---|
| sample-app | /Users/anthony/Projects/sample-app | main | abc1234 |

## Lanes

| Lane | Title | State | Model | Worktree | Review | Depends on |
|---|---|---|---|---|---|---|
| L0 | Attack the sample plan | landed | opus-5 | none (read-only) | none | none |
| L1 | Frontend widget <script>alert(1)</script> & test | running | sonnet-5 | /Users/anthony/.claude/worktrees/sample-widget-plan/L1 | fable | none |
| L2 | Backend API | reviewed | gemini-3.8-flash | /Users/anthony/.claude/worktrees/sample-widget-plan/L2 | fable, opus-5 | none |
| L3 | Design polish | merged | gemini-3.8-flash | /Users/anthony/.claude/worktrees/sample-widget-plan/L3 | fable | none |
| L4 | Legacy data migration | blocked | sonnet-5 | /Users/anthony/.claude/worktrees/sample-widget-plan/L4 | fable | none |
| L5 | Integration | planned | fable | main checkouts | opus-5 | L0, L1, L2, L3, L4 |
| L6 | Malformed front matter example | running | sonnet-5 | none | fable | none |

<!-- lane: L0 state: landed model: opus-5 worktree: none review: none updated: 2026-09-01T10:05Z -->
<!-- lane: L1 state: running model: sonnet-5 worktree: /Users/anthony/.claude/worktrees/sample-widget-plan/L1 review: fable updated: 2026-09-01T10:10Z -->
<!-- lane: L2 state: reviewed model: gemini-3.8-flash worktree: /Users/anthony/.claude/worktrees/sample-widget-plan/L2 review: fable updated: 2026-09-01T10:20Z -->
<!-- lane: L3 state: merged model: gemini-3.8-flash worktree: /Users/anthony/.claude/worktrees/sample-widget-plan/L3 review: fable updated: 2026-09-01T10:22Z -->
<!-- lane: L4 state: blocked model: sonnet-5 worktree: /Users/anthony/.claude/worktrees/sample-widget-plan/L4 review: fable updated: 2026-09-01T10:24Z -->
<!-- lane: L5 state: planned model: fable worktree: main checkouts review: opus-5 updated: 2026-09-01T10:05Z -->
<!-- lane: L6 state: running model: sonnet-5 worktree: none review: fable updated: 2026-09-01T10:26Z -->

## Folders

- lanes/: one file per lane (work order, result, review). Front matter fields: lane, title, state, model, runner, worktree, review, depends_on, updated.
- research/: attacker output and critique briefs.
- decisions/: decisions log and integration rulings.
- logs/: coordinator events, one file per event.
- board/: rule diagram page and generated lane board.

## Artifacts

- Rule diagram: pending
- Lane board: pending
