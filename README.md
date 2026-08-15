# Anthony AI Operating System — Claude + Codex + Antigravity

## Quick links

- **Website:** none — this is the configuration and handbook that runs Claude, Codex, and Antigravity on this Mac
- **Status:** Live
- **Backs up to:** [claude-config](https://github.com/lovelaceaml-hub/claude-config) (the operating system), [claude-skills](https://github.com/lovelaceaml-hub/claude-skills) (shared skills), and [projects-index](https://github.com/lovelaceaml-hub/projects-index) (the project list)
- **Docs:**
  - [Quick Start](docs/QUICK-START.md) — the shortest path to a good result
  - [User Manual](docs/USER-MANUAL.md) — how to use Claude and Codex
  - [Setup Guide](docs/SETUP-GUIDE.md) — how to restore the full system
  - [Creation Guide](docs/CREATION-GUIDE.md) — how the system works
  - [Prompt Library](docs/PROMPT-LIBRARY.md) — ready-to-say requests
  - [Section 8 verdicts](docs/SECTION-8-SKILLS-PLUGINS-CONNECTORS-VERDICTS-2026-08-10.md) — approval table for skills, plugins, and connectors
  - [Section 9 result](docs/SECTION-9-SKILLS-UNIVERSALIZATION-RESULT-2026-08-10.md) — active skill roster, plugin/profile changes, rollback paths, and verification
  - [Section 10 result](docs/SECTION-10-MEMORY-AUDIT-RESULT-2026-08-10.md) — memory classifications, durable pointer migration, and privacy boundaries
  - [Section 11 result](docs/SECTION-11-AUTOMATIONS-AUDIT-RESULT-2026-08-10.md) — live automation roster, maintenance recovery paths, and verification
  - [Section 12 storage result](docs/SECTION-12-STORAGE-OVERHAUL-RESULT-2026-08-11.md) — verified Drive moves, recovery manifests, protected local boundaries, and deferred cleanup · [Storage mount](</Users/anthony/Library/CloudStorage/GoogleDrive-lovelace.aml@gmail.com/My Drive/Anthony Mac Storage>) · [Drive folder](https://drive.google.com/drive/folders/1rwJkIJ6hn8zNxh5DsYloB4DNFfuHGTz1)
  - [Active overhaul plan](docs/PLAN-agent-lanes-overhaul.md) — canonical Build log and section handoffs
  - [Section 13 verification](docs/SECTION-13-VERIFICATION-RESULT-2026-08-14.md) — live checks, independent review, remediation, and private backup evidence
  - [Protected credential classification](docs/SECTION-13-CREDENTIAL-CLASSIFICATION-2026-08-14.md) — value-free evidence for local Claude history candidates
  - [Credential remediation](docs/SECTION-13-CREDENTIAL-REMEDIATION-2026-08-14.md) — provider rotation, exact protected-history rewrite, recovery boundary, and limitations
  - [All documents →](docs/)

---

## What this is

This private repository is the versioned source of truth for the way Claude and
Codex, and Antigravity work for Anthony. It contains one small shared policy, separate native
adapters for each tool, reusable skills, plain-language guides, prompt templates,
and a read-only monthly health check.

The live tools stay separate:

- Claude loads `CLAUDE.md`, Claude settings, memory, and Claude-specific behavior.
- Codex loads a generated `AGENTS.md` adapter and keeps its own `config.toml`.
- Antigravity loads the generated `GEMINI.md` adapter and keeps its own runtime configuration.
- Shared multi-step workflows live in `~/.claude/skills`, backed up separately in
  the private `claude-skills` repository and symlinked into the workspace.

This separation prevents one tool's configuration syntax from silently breaking
the other while keeping Anthony's actual working preferences consistent.

## Backing up and checking it

To check the three repositories and push commits that an agent already reviewed,
open Terminal and paste:

    ~/.claude/backup.sh

The ordinary command never stages or commits files; it stops on a dirty
repository so an agent can review the exact scope. If reviewed commits are ready
but unrelated files must remain local, the agent can use
`~/.claude/backup.sh --push-only`. That mode pushes the commits and reports every
repository that still has Mac-only changes. Both modes scan every changed file
version in outbound commit history for credential-shaped content before
pushing. The command also runs
the read-only system audit after the backup. A monthly Mac
job runs the same audit automatically and only asks for attention when something
has drifted.

## Private information stays out

Conversation transcripts, tokens, caches, plans, and `settings.local.json` remain
excluded. The repository uses an allow-list, so a newly created Claude file is
private by default until it is deliberately reviewed and invited into backup.
