# Agents, explained in plain language

An agent is a helper AI given a bounded job. The assistant you are talking to stays responsible for checking the result and finishing the work.

Claude Code, Codex, Antigravity and Copilot CLI read the same [shared instructions](../INSTRUCTIONS.md) on your Mac. Every project supplies its own operating instructions. Shared instructions govern how assistants write, give updates, obtain approvals, hand off work, verify results and finish.

The [shared model rules](../INSTRUCTIONS.md#cloud-first-my-mac-last-anthonys-instruction-2026-10-29) govern which helpers are eligible. See [Copilot workflow](COPILOT-WORKFLOW.md) and [Antigravity workflow](GEMINI-WORKFLOW.md) for their supported routes. Codex handoffs open in the desktop app, and the receiving chat gets the owning project and its instructions.

If an assistant misses a standing correction, use the [shared instructions rollout](SHARED-INSTRUCTIONS-ROLLOUT.md) to find the owning source and verify the copy that assistant receives.
