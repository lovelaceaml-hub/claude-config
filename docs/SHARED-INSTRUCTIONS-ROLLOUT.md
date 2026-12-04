# Shared instructions rollout

[INSTRUCTIONS.md](../INSTRUCTIONS.md) is the editable source for shared preferences. Mac client entry points link to it. Each repository keeps its project directions in its primary instructions, with short pointers for other clients. The [Projects Index](https://github.com/lovelaceaml-hub/projects-index) records project owners, storage, automations, and rollout evidence.

## Publish and verify

1. Edit the canonical source, verify its wording and the local client links, then publish the commit on main.
2. In [agent-config](https://github.com/lovelaceaml-hub/agent-config), run `bash scripts/sync.sh <published-commit>` and `python3 -I scripts/check-rules.py`. Confirm the recorded source commit and blob against GitHub and publish the generated artifact.
3. Update the authorized saved Claude Cloud environments with the verified installer. Read back the template settings and use a fresh session to check the installed contents and pointer targets. Record separately what each other hosted surface actually loads.
4. Run `scripts/test-audit.sh` for the local fixture checks. The shared-instructions workflow checks the tracked source and client links on main, relevant pull requests, manual dispatch and its existing weekly schedule.

To roll back, revert the canonical source change, regenerate the Cloud artifact from the intended published commit, then verify the restored template and fresh session.
