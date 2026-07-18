# Quick Start — Claude + Codex

## Say this

> I want [outcome] for [people]. Keep [important thing] unchanged. Handle the technical work yourself, ask me only about decisions that change the result, verify it like a real user, have an independent reviewer check important work, update the guides, and back it up privately.

## Choose a mode

- Small and reversible: let the agent do it directly.
- Several meaningful choices or high consequences: use Plan mode first.
- Deep research: say “use deep agentic research and reconcile the reviewers.”
- Work that seems finished: say “use finish and verify.”

## Expect this ending

The agent should give you:

1. What works now.
2. A direct file or live link.
3. How it was tested or verified.
4. Confirmation that documentation and private backup are current.
5. Only the remaining step that truly requires you.

If any of those are missing, say:

> Finish and verify the work. Do not call it complete until the evidence, documentation, and private backup are done or you explain the exact blocker.
