# Shared instructions handoff

Updated 2026-11-25.

The four local clients share [the same instructions](../INSTRUCTIONS.md). Project operating rules live with their projects. The generated cloud instructions are piloted in this repository and the non-work AI Usage Dashboard repository.

The scoped local audit and focused tests are the verification path while GitHub-hosted Actions are unavailable. The scheduled cloud check also needs scoped read-only access to the private pilot. Keep the original configuration repository private because it includes private historical material. See [publishing and verification](SHARED-INSTRUCTIONS-ROLLOUT.md) for exact checks and the cloud prerequisites.

The November 25 revision makes personal and work operating rules adjustable defaults. A direct request or plain approval covers the action. The Copilot review hook reports findings without interrupting completion.

## December 4, 2026 audit refresh

`scripts/audit-ai-system.sh` now checks the live Mac layout: one `INSTRUCTIONS.md` source with client symlinks, the `~/.agents/skills` link to the canonical skills folder, the active Mac environment skill, current Claude/Codex settings, the Projects instructions pointer, the installed monthly LaunchAgent, and the private clean repositories. Checks for retired skills, deleted Claude launchers, obsolete Codex MCP entries, and the former generated-instructions workflow were removed. `scripts/test-audit.sh` uses isolated temporary fixtures and verifies both the healthy layout and representative broken-link and wildcard-permission failures.
