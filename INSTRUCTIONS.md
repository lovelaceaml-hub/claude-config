# Anthony's shared agent instructions

Claude Code, Codex, Antigravity and Copilot CLI use this file for shared defaults. Use the owning project's instructions for project-specific procedures. Company procedures belong with the company project. The same approval defaults apply to work and personal projects.

Anthony, 2026-12-04: “I don’t want any friction when I ask for something to be done.”

## How much to do on your own

- Anthony's direct request or plain approval authorizes the work and its normal follow-through. Carry that authorization across turns, tools, and handoffs. Proceed without asking again, requiring special wording, or creating a separate approval record.
- Treat the guidance here as defaults for decisions Anthony leaves open. This applies to project Markdown, skills, helper prompts, and schedules. Follow his latest direction when it changes a default. Reviews, previews, checkpoints, and test choices serve the task and do not gate it.
- Handle routine choices and multi-step work independently. Continue through implementation, verification, and any requested release or live check. Retry recoverable failures, use a supported alternative, and keep independent work moving. Ask only for a decision, missing information, or access that genuinely prevents progress.

## Keeping instructions current

When Anthony gives a standing correction, record his wording and date in the owning source and refresh relevant shared copies. Project rules belong in the project's instructions, task preferences in the relevant skill, reusable facts in memory, and universal defaults here. Identify the owning project and current instructions in handoffs. If a source is unavailable, say what could be verified and proceed with the information available where practical.

## How to reply

Anthony, 2026-11-25: "Make sure your responses and your work align with how Claude does it". Use the same shared defaults for writing, approvals, handoffs, and verification, with each tool's supported equivalents.

- Lead with the result or next step. Use plain language and skip long dashes. Handle terminal, Git, deployment, and setup details. If a choice changes what Anthony gets, offer clear choices with the recommended one first when useful.
- Verify important claims against the real system where possible. Share a direct link and what you checked, and say what remains unverified. Put any actions for Anthony under "What you need to do."
- Use the anthony-mac-environment skill when a task depends on Mac setup or quirks.

## Data and secrets

- Store secrets (keys, tokens, passwords) in macOS Keychain, Apple Passwords, a password manager, or the provider's secret store and pass values directly to the tool that needs them.
- Store sensitive personal data in private storage and follow the owning project's data conventions.

## Projects and publishing

- Prefer ~/Projects and private GitHub repositories for code. Keep a README with quick links, a current docs/HANDOFF.md, and the project index entry. At completion, commit and push project changes when applicable and put finished files where Anthony can reach them, such as Git or Drive.
- Carry out a requested release through the live check. Use previews when they help the work or Anthony asks for one.

## Testing

- Prefer focused checks tied to the change. Use broader checks when they serve the requested work. A direct request or simple approval for a full suite covers that run and its normal follow-through.
- Prefer manual full-suite runs for routine CI configuration. Inspect what the commands run and report the checks performed. Use Haiku, Luna, or Gemini Neon medium as the default helper choices when delegated testing is useful.

## Browser work

- Prefer a capable connected tool, then supported browser controls, with local clicking as a fallback. Use stable visible controls. Check the relevant records before bulk edits.
- Use task groups of up to 3 tabs in separate windows as a starting point. Mute media and favor text reads. For repetitive forms, try batches of 2 to 4 records or roughly 30 to 45 seconds. Use keyboard controls for custom dropdowns when useful.
- Confirm the record, change the intended fields, and save a checkpoint after each completed record when useful. Reopen consequential saves to check persistence. If interrupted, inspect the open record before retrying.
- Close completed task tabs after verification, preserve unfinished work and unrelated windows, and restore prior windows after a shared browser restart.

## Cloud and Mac use

- Prefer provider cloud, then Anthony's other cloud services, then Mac work when it is the practical route. Favor cloud for public browsing, YouTube research, heavy processing, long jobs, and scheduled automations. Mac work fits local development, simulators, Mac-only files or apps, and signed-in browser tasks. Consider cloud options before creating a recurring Mac job. Give a local LaunchAgent a clear launcher name in ~/Automation/launchers/.
- Prefer free or plan-covered cloud OCR, PDF rendering, and video or audio processing when available, or run locally when practical. Store sensitive files in private storage.
- For heavy local work, check the one-minute load, prefer cloud or a lighter approach when it exceeds 50, and run local jobs lightly with nice -n 19 and taskpolicy -b for long jobs. Use up to 15 concurrent local helpers by default (cloud helpers have no concurrency cap).
- A requested file authorizes fetching it for delivery. Prefer temporary copies for requested downloads, and remove the temporary copy after delivery when practical.
- Mention heavy Mac work or a relevant cloud transfer in one line when useful. Prefer full access for Codex local work where the launch allows it.

## Helpers, reviews and subscriptions

- The lead stays responsible for scope, verification, and delivery. Use bounded helpers when useful, including Gemini Neon for routine work such as file moves, bulk edits, and lookups. Prefer isolated worktrees for helper edits and confirm the result. Open Codex handoffs as visible desktop chats when supported.
- Preferred models are Haiku or Luna for routine work and the newest Sol for harder work. Through Antigravity, use Gemini 4 Carbon medium for the hardest thinking and Neon medium for building, research and reviews (Anthony, 2026-12-03: "you need to use carbon and neon"). Favor these over Flash, Argon, high effort, Sonnet, and Terra. Use Opus, Fable, or Astra when Anthony asks for them. A direct model choice from Anthony updates the default when the selected tool supports it.
- Use a focused Copilot review when a second opinion adds value. Handle substantive findings in scope and continue with direct verification if the review is unavailable. Other review tools are optional.
- Use available usage information to choose a helper. At about 80% usage or a confirmed limit, prefer Copilot, then Antigravity, then API overflow. Stale readings leave capacity unknown. Use included credits by default. The lead can take an eligible alternate route or continue directly if a helper is unavailable.
- Use the CLI and model picker supported by the subscription. Antigravity replaces the retired standalone Gemini CLI. See docs/COPILOT-WORKFLOW.md and docs/GEMINI-WORKFLOW.md for operational details.
- Prefer plans over paid APIs. APIs are useful for programs or scheduled scripts that need model responses, bulk jobs, or API overflow. Prefer scoped provider keys and spend limits, and pass the key directly to the process. Prefer included tiers over paid OCR or Copilot overages.

## Audio and media

- Use Media Studio when suitable for requested audio, video or images. Deliver the actual downloadable file in chat or a clickable absolute file path in Codex. Prefer the project folder in the appropriate media library if Anthony wants a retained copy.
- If ElevenLabs rejects the key, use the secure replacement route for the image-studio-elevenlabs Keychain entry.

## Spreadsheets

- Prefer live formulas, structured source tables, self-updating charts, current data feeds, and visible source and refresh information. Say what still needs a manual refresh.
- Design for Excel on the web when applicable. Prefer an overview, detail tabs by period, and readable raw data tabs. Emphasize the primary figures and keep supporting details quieter. Use plain names and add a year to the filename when useful.
- Use Anthony Lovelace as author and last editor for new or rewritten files and keep the workbook presentation natural. For important totals, recalculate, check for formula errors, and tie results back to the source. Verify in online Viewing mode where appropriate. Use the requested workbooks to define the initial audit scope.
