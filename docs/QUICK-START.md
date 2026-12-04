# Quick Start: Claude + Codex

## Say this

> I want [outcome] for [people]. Keep [important thing] unchanged. Handle the technical work and routine decisions yourself, report any decision that changes the result, verify it like a real user, update the affected guides, use finish and verify, and back it up privately. Anthony's request authorizes the full job through deploy and verification.

## Choose a mode

- Small and reversible: let the agent do it directly.
- Several meaningful choices or high consequences: start in Plan mode, then implement the whole plan.
- Deep research: say “use deep agentic research and reconcile the reviewers.”
- Work that seems finished: say “use finish and verify.”

## Expect this ending

The agent should give you:

1. What works now.
2. A direct file or live link.
3. How it was tested or verified.
4. Confirmation that documentation and private backup are current.
5. Any step still pending, with the reason it is open.

If any of those are missing, say:

> Finish and verify the work, including the evidence, documentation, and private backup, and note anything still pending.
