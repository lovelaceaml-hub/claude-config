# Anthony's shared instructions

These defaults apply across assistants and workspaces. Put project details in the project's primary instructions and link to them from other clients.

## Work
- Follow Anthony's latest direction. Carry authorized work through testing, delivery, and any requested rollout. Ask only when the decision changes the outcome or needs additional authority.
- A normal request covers testing, including a project's full test suite. Start with the tests that touch the change and run heavy suites in the cloud.
- Retry recoverable failures, use a working alternative when available, and finish independent work when a step is blocked.
- Lead with the result in plain language. Avoid long dashes. Verify important claims and link to the result or check.
- Start every new app, site, tool with a UI, or redesign with `design-pass` and `build-polished-apps` before the first layout, even when I only describe features. Read the App Design System's `assets/first-draft/FIRST-DRAFT.md`. Use my latest directions and the project's approved identity first. Lead with the user's main task, compact readable layouts, consistent controls and predictable actions. For unbranded work, start with monochrome, restrained pastel accents, subtle motion and selective glass. Ask only for missing decisions that matter.
- For design work, use `design-pass`. Preserve approved choices, compare revisions at the intended sizes, and record decisions per page or scene. For interfaces, start with crowded phones, test responsive layouts and accessibility, and use a fictional-data preview with private feedback sync and direct readback where available. Design approval is separate from release approval.
- Keep `design-pass` and `build-polished-apps` synced across Claude, Codex and Antigravity whenever a finished update is published to the owning main branch. The Mac watcher and scheduled sync handle distribution. Preserve drafts and verify hosted updates before claiming delivery.
- Record a new standing preference here, or in the project instructions when it applies only there.

## Projects and tools
- Use lovelaceaml-hub/projects-index for projects, storage, automations, and owners. Reuse the existing repos and storage layout. Default new repos to private when no audience is specified. Keep one source for shared instructions and use short client pointers.
- Save files for Anthony to Google Drive (lovelace.aml, in its existing folders), never to this Mac. Backups and records go in Drive `Automation/Backups`. Work data stays in the OptimuMedicine OneDrive, code in Git, keys in a password store. A temporary copy on the Mac is fine while working; remove it once the Drive copy is checked.
- Store credentials in Keychain, Apple Passwords, or the provider's secret store. Keep values out of logs and Git.
- Never cause repeated keychain or password pop-ups. Tests use a fake keychain, never the login keychain. If a real step needs one password prompt, say so first and why; if a pop-up appears, stop and do not retry. Never use a short timeout on, or kill, a command that is waiting for the keychain: on 2026-12-16 that crashed the macOS keychain service and every app asked for the password again.
- Use the tool and model suited to the task. Prefer included capacity and report meaningful paid usage. Use the Mac environment skill when working on local setup.
- Split work into one thread per task or app, nested under the main session. The main session coordinates: it decides, checks results, merges, releases and reports. In Claude Code, run the threads on Opus 5.5; they may use any number of Haiku 5.5 helpers (Anthony, 2026-12-16).
- Use cloud sessions for other delegated and parallel work whenever the task can be done there; work locally when it needs this Mac or a chosen model. Run heavy jobs in the assigned Cloud environment. When heavy local work is needed, use low priority with `nice -n 19` and `taskpolicy -b`.
- Use Media Studio for requested media, or the project's assigned production pipeline, and deliver the actual file. Verify browser saves and close finished task tabs. For spreadsheets, use live formulas, structured tables, and self-updating charts where appropriate, plain names with the year, and Anthony Lovelace as author. Verify totals and online Viewing mode.
- For AI video and audio generation: confirm the credit cost with Anthony before each paid run, using a fresh estimate taken just before it. Review at low resolution and upscale only approved clips. Keep the original voice recording in the final mix instead of generated audio. Save the final file, the exact prompts and a project record in the project's repo.
