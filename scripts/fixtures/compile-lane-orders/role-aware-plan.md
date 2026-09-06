# Role Aware Fixture Plan

## Context

A tiny fixture plan used only by compile-lane-orders.mjs --check to prove
renderPreamble is role aware (finding A and finding B, wave 1 round 5,
2026-09-06 completion review). It is not a real plan and nothing under it
should be treated as an instruction.

## Lanes

Runner: coordinator

### Lane 0: Attack this plan

Setup: Opus 5 · high · Lane: Claude · Review: none
Worktree: none (read-only)
Depends on: none
Agents: one read-only Opus 5 subagent
Reviewers: controller=none (this lane is the reviewer); independent=none
Hygiene: none (read-only critic lane)

MARKER-ROLE-CRITIC-BODY.

#### Execution envelope
- Project / unit: Role Aware Fixture Plan: Lane 0: Attack this plan
- Lane: Claude
- Acceptance: MARKER-ROLE-CRITIC-BODY appears in the compiled order

### Lane 1: An ordinary writer lane

Setup: Sonnet 5 · high · Lane: Claude · Review: controller
Worktree: /tmp/fixture-role-aware/L1
Depends on: none
Agents: none
Reviewers: controller=Claude/Fable 5.1 reads the diff on landing; independent=none
Hygiene: none

MARKER-ROLE-WRITER-BODY.

### Lane 6: Integration

Setup: Fable 5.1 · high · Lane: Claude · Review: controller + independent
Worktree: shared, single writer (dashboard main)
Depends on: L0, L1
Agents: none
Reviewers: controller=Claude/Opus 5 · high completion review of the cumulative diff; independent=none
Hygiene: none

MARKER-ROLE-INTEGRATION-BODY.
