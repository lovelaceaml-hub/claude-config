# Minimal Plan

A fixture with no Decisions locked section, no Settled interfaces section,
and no Order and runner facts section: only a "## Lanes" section holding a
single lane. Proves the compiler omits each optional wrapper cleanly
instead of guessing at content that is not there, while still requiring
the one mandatory section, "## Lanes", that tells a real lane heading apart
from a stray one.

## Lanes

### Lane 0: Only lane

Setup: Sonnet 5 · high (fallback: Sonnet 5 · high) · Lane: Claude · Review: controller
Worktree: /tmp/fixture-minimal/L0
Depends on: none
Agents: none
Reviewers: controller=Claude/Sonnet 5 · high; independent=none
Hygiene: none

MARKER-MINIMAL-LANE.
