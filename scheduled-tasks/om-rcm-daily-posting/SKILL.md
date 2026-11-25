---
name: om-rcm-daily-posting
description: Recovery entry for the OptimuMedicine desktop Daily Posting task.
---

The current desktop task runs the Deposit_Pending check first, then Daily Posting. Restore its prompt through the task inventory and the owning project's current instructions:

- Project: lovelaceaml-hub/om-revenue-cycle-management
- Task inventory: `docs/RECOVERY.md`, under the Claude app's scheduled tasks
- Task setup and rollout: `docs/workflows/ai-instructions.md`
- Current project and posting rules: `AGENTS.md` and `docs/ADVANCECLAIM-POSTING.md`

The desktop launch prompt is at `~/.claude/scheduled-tasks/om-rcm-daily-posting/SKILL.md`. It reads `_merged-parts/om-rcm-deposit-pending-check.md` and `_merged-parts/om-rcm-daily-posting.md` under the same scheduled-tasks directory. The separate Claims Review decisions task reads the Daily Posting answers procedure. Use the current owning project instructions when restoring a task and verify its prompt and referenced files before enabling it.
