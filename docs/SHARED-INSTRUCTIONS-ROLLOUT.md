# Shared instructions rollout

[INSTRUCTIONS.md](../INSTRUCTIONS.md) is the editable source for rules that apply everywhere. Claude Code, Codex, Antigravity and Copilot CLI use that same source through their home instruction links. Keep project rules and procedures in the owning project's instructions and skills. Keep operational records in their owning systems.

When Anthony gives a standing correction, record his wording and date in the owning source and update any superseded rule there. A general correction uses the shared file. A project correction stays in the project. For a new cloud-facing rule, add its narrow excerpt to the allowlist in the generator. The generated revision changes only when the shared excerpt changes.

## Publish and verify

1. Refresh this repository's generated block with `python3 scripts/shared-policy.py --write AGENTS.md`. The generator also accepts the path to the non-work pilot's existing `AGENTS.md`. It preserves everything outside the generated block.
2. Review and publish the source and both generated blocks in their private repositories. Run the generator without `--write` against each published file. The printed revisions must match. The pilot's Claude adapter imports its project instructions. A cloud task brief carries the same revision and identifies its project's instructions.
3. Test a fresh session with a harmless scenario. Ask it to name where a project-only correction belongs and where it will verify the correction. Record the result and revision. Check resumed sessions separately. Chat-only surfaces need a supported, private source or a current brief.
4. Use the existing Mac audit for local links and the local pilot copy. The GitHub check verifies the central published copy weekly, on manual dispatch, and on scoped pull requests. Its private pilot check requires a repository-scoped read-only `POLICY_PILOT_READ_TOKEN`. Until that access exists, verify the published pilot with the existing GitHub connector. Never replace a credential with a token in a file or prompt.

To roll back, revert the source change, regenerate both blocks, and verify the previous revision. Keep unrelated edits in place. Prefer focused checks. Anthony’s direct request or simple approval covers a full suite.

## When Actions cannot run

Run `python3 scripts/test-shared-policy.py` and check both published files with `scripts/shared-policy.py` using their GitHub copies. If GitHub requires a status check, wait for that check to pass. GitHub-hosted Actions were blocked by the account budget on 2026-11-25. Keep this repository private because it includes private historical material. A public runner repository would need a fresh history and synthetic fixtures. Use a private execution service for reading the actual private copies.
