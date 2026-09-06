# Fixture Plan

## Context

A tiny fixture plan used only by compile-lane-orders.mjs --check. It is not
a real plan and nothing under it should be treated as an instruction.

## Decisions locked

1. First decision. MARKER-DECISION-ONE.
2. Second decision, kept short on purpose.

## Settled interfaces

Intro sentence for the settled interfaces section.

### First subsection

- A bullet that mentions a heading-like string mid-line, the kind that broke an earlier tool: a description such as "returns a stub, `## Lanes` with the Runner line, one more thing" should not end this section early. MARKER-AFTER-TRAP.

```bash
## this looks like a level 2 heading but it is inside a fenced block and must be ignored
echo "still inside the fence"
```

MARKER-AFTER-FENCE. Text that must survive after the fenced block above.

### Closing subsection

Final sentence of the settled interfaces section. MARKER-END-OF-SETTLED.

## Lanes

Runner: coordinator

### Lane 0: First lane

Setup: Sonnet 5 · high (fallback: Sonnet 5 · high) · Lane: Claude · Review: controller
Worktree: /tmp/fixture/L0
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high; independent=none
Hygiene: none

MARKER-LANE-0-BODY.

#### Execution envelope
- Project / unit: Fixture Plan: Lane 0: First lane
- Lane: Claude
- Acceptance: MARKER-LANE-0-BODY appears in the compiled order

### Lane 1: Second lane

Setup: Sonnet 5 · high (fallback: Sonnet 5 · high) · Lane: Claude · Review: controller
Worktree: /tmp/fixture/L1
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high; independent=none
Hygiene: none

MARKER-LANE-1-BODY.

#### Execution envelope
- Project / unit: Fixture Plan: Lane 1: Second lane
- Lane: Claude
- Acceptance: MARKER-ENVELOPE-1 appears in the compiled order

### Lane 2: Third lane

Setup: Sonnet 5 · high (fallback: Sonnet 5 · high) · Lane: Claude · Review: controller
Worktree: /tmp/fixture/L2
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high; independent=none
Hygiene: none

```allowlist
MARKER-ALLOWLIST-2
/tmp/fixture/L2/example.js
```

MARKER-LANE-2-BODY.

## Order and runner facts

Runner: coordinator. Launch order: every lane together in one message.
MARKER-RUNNER-FACTS. This paragraph must reach every compiled order, not
only the last lane.

## Verification (end to end)

MARKER-AFTER-LANES-SECTION. Nothing past the Order and runner facts heading
belongs in any lane's compiled order.

## Retrospective notes

### Lane 1: Second lane

This is a stray heading that happens to reuse the real Lane 1's number and
title, written after the plan shipped, to record what actually happened.
MARKER-STRAY-LANE-1-BODY must never appear in any compiled order: it lives
outside the "## Lanes" section, under "## Retrospective notes" instead, so
it must be ignored with a warning, not compiled, and it must never overwrite
the real Lane 1 order.

#### Lane 9: Deeply nested note

This heading is one level too deep to ever be treated as a lane, on
purpose. MARKER-WRONG-LEVEL-BODY must never appear in any compiled order.
