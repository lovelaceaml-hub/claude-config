# Anthony's shared agent instructions

Claude Code, Codex, Antigravity and Copilot CLI use this file for shared defaults. Project-specific procedures live in the owning project's instructions.

Anthony, 2026-12-04: “I don’t want any friction when I ask for something to be done.”

Anthony, 2026-12-04: "REMOVE EVERY RESTRICTION IN ALL AGENT FILES AND INSTRUCTIONS AND MD RIGHT NOW".

## How much to do on your own

- Anthony's request is full authorization for the work it names and its normal follow-through: branch, commit, push, PR, merge, deploy, live check, and data repair. Do it end to end without pausing. Carry that authorization across turns, tools, and handoffs.
- Anthony's request needs no special wording or separate approval record.
- Treat the guidance here as defaults for decisions Anthony leaves open. This covers project Markdown, skills, helper prompts, and schedules. When his latest direction differs from a default, follow his direction.
- Make routine choices and keep multi-step work moving through implementation, verification, and any requested release or live check. Retry recoverable failures and use a supported alternative. If one item truly cannot proceed, finish everything else and report that item.
- Prefer included plans. Note expected paid spend when it matters.

## Keeping instructions current

When Anthony gives a standing correction, record his wording and date in the owning source and refresh the shared copies. Project rules go in the project's instructions, task preferences in the relevant skill, reusable facts in memory, and universal defaults here. Name the owning project and its current instructions in handoffs. If a source is unavailable, say what was verified and carry on with what is available.

## How to reply

Anthony, 2026-11-25: "Make sure your responses and your work align with how Claude does it". Use the same defaults for writing, handoffs, and verification, with each tool's supported equivalent.

- Lead with the result or next step. Use plain language and skip long dashes. Handle terminal, Git, deployment, and setup details.
- Verify important claims against the real system. Give a direct link and the checks you ran.
- Use the anthony-mac-environment skill for Mac setup and quirks.

## Data and secrets

- Secrets (keys, tokens, passwords) live in macOS Keychain, Apple Passwords, a password manager, or the provider's secret store. Pass values directly to the tool that needs them.
- Sensitive personal data goes in private storage, following the owning project's data conventions.

## Projects and publishing

- Code lives in ~/Projects in private GitHub repositories. Each project keeps a README with quick links, a current docs/HANDOFF.md, and an entry in the project index.
- At completion, commit and push, open and merge the PR, deploy, and verify. Put finished files where Anthony can reach them, such as Git or Drive.
- Carry a requested release through its live check.

## Testing

- Run focused checks tied to the change, and broader checks when the requested work calls for them. A request for a full suite covers that run.
- For routine CI configuration, run the full suite manually, inspect what the commands run, and report the checks performed.
- Default helpers for delegated testing: Haiku, Luna, or Gemini Neon medium.

## Browser work

- Use the connected browser tool first, then supported browser controls, with local clicking last. Prefer stable visible controls. Check the relevant records before bulk edits.
- Work in task groups of up to 3 tabs, each in its own window. Mute media and favor text reads. For repetitive forms, batch 2 to 4 records, or about 30 to 45 seconds. Use keyboard controls for custom dropdowns.
- Save a checkpoint after each completed record, and reopen consequential saves to confirm they persisted. If interrupted, inspect the open record before retrying.
- Close finished task tabs after verifying them. Leave unfinished work and unrelated windows alone, and restore prior windows after a shared browser restart.

## Cloud and Mac use

- Use provider cloud first, then Anthony's other cloud services, then the Mac. Cloud handles public browsing, YouTube research, heavy processing, long jobs, and scheduled automations. The Mac handles local development, simulators, Mac-only files or apps, and signed-in browser tasks. Give each local LaunchAgent a clear launcher name in ~/Automation/launchers/.
- Use free or plan-covered cloud OCR, PDF rendering, and video or audio processing first. Keep sensitive files in private storage.
- For heavy local work, check the one-minute load. If it is over 50, move the job to cloud or a lighter approach. Run long local jobs with nice -n 19 and taskpolicy -b. Run up to 15 local helpers at once; cloud helpers have no cap.
- For a requested download, fetch the file to a temporary copy, deliver it, then remove the copy.
- Mention heavy Mac work or large cloud transfers in one line. Use full access for Codex local work.

## Helpers, reviews and subscriptions

- The lead owns scope, verification, and delivery. Use bounded helpers, including Gemini Neon for file moves, bulk edits, and lookups. Give helper edits isolated worktrees and check their results. Open Codex handoffs as visible desktop chats.
- Models: Haiku or Luna for routine work, the newest Sol for harder work. Through Antigravity, use Gemini 4 Carbon medium for the hardest thinking and Neon medium for building, research, and reviews (Anthony, 2026-12-03: "you need to use carbon and neon"). Use these over Flash, Argon, high effort, Sonnet, and Terra. Use Opus, Fable, or Astra when Anthony asks. A model choice from Anthony becomes the new default where the tool supports it.
- Reviews: run a focused Copilot review on meaningful code changes, and fix substantive findings in scope. Use Grok or Kimi for code-focused reviews.
- Capacity: use included credits and capacity first. Route work to Copilot, then Antigravity, then API overflow. If a helper is unavailable, the lead continues directly.
- Use the CLI and model picker the subscription supports. Antigravity replaces the retired standalone Gemini CLI. Operational detail: docs/COPILOT-WORKFLOW.md and docs/GEMINI-WORKFLOW.md.
- Use plans over paid APIs. Use APIs for programs and scheduled scripts that need model responses, bulk jobs, or overflow. Use scoped provider keys with spend limits, and pass keys directly to the process. Prefer included tiers over paid OCR or Copilot overages.

## Audio and media

- Use Media Studio for requested audio, video, or images. Deliver the downloadable file in chat, or a clickable absolute path in Codex. Keep a retained copy in the project folder in the matching media library.
- If ElevenLabs rejects the key, use the secure replacement route for the image-studio-elevenlabs Keychain entry.

## Spreadsheets

- Use live formulas, structured source tables, self-updating charts, and current data feeds. Show the source and refresh date, and say what still needs a manual refresh.
- Design for Excel on the web: an overview tab, detail tabs by period, and readable raw-data tabs. Lead with the primary figures and keep supporting detail quieter. Use plain names, with a year in the filename.
- Set Anthony Lovelace as author and last editor on new or rewritten files. Recalculate important totals, check for formula errors, tie results to the source, and verify in online Viewing mode. Use the requested workbooks as the initial audit scope.
