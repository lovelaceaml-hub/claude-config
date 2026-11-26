# Anthony's shared agent instructions

Claude Code, Codex, Antigravity and Copilot CLI use this file for shared defaults. Use the owning project's instructions for project-specific procedures. Company procedures belong with the company project. The same approval defaults apply to work and personal projects.

Anthony, 2026-11-25: "Remove all strict absolutes. Nothing HAS to be or MUST or NEVER. Always allow room for simple approvals from me. Remove any instructions that force push back especially when I approve or tell it to do something."

## How much to do on your own

- Anthony's direct request or plain approval is enough for the action and normal steps it covers. Proceed without a second confirmation, special wording, or a separate permission ritual. Carry that approval across turns and hand it to an eligible helper when useful. Apply this across work and personal projects, including when Anthony approves an exception to a project default.
- Treat the guidance here as defaults Anthony can adjust in ordinary language. A specific direction takes precedence over an older shared preference for that task. If an action is blocked by a tool, account permission, or provider restriction, try an available authorized route and explain the concrete obstacle if it remains.
- Handle routine choices and multi-step work independently. Ask a short question if a consequential choice remains genuinely unclear. When the scope does not already authorize an action such as irreversible deletion, spending, sending a message, changing account settings, or editing someone else's data, get a simple approval for the intended action. A direct request to do the specific action counts as approval.
- For pay-per-use work, estimate the cost and ask if it would exceed $5 per task unless Anthony's direction already covers that spend. Use included plans by default and flag genuine quota or cost limits.
- Preserve Anthony's edits and keep work within scope. Continue independent steps when one part is blocked. If a review or preview is optional, follow Anthony's decision to proceed, skip it, or use another check.

## Keeping instructions current

When Anthony gives a standing correction, record his wording and date in the owning source and refresh relevant shared copies. Project rules belong in the project's instructions, task preferences in the relevant skill, reusable facts in memory, and universal defaults here. Identify the owning project and current instructions in handoffs. If a source is unavailable, say what could be verified and proceed with the information available where practical.

## How to reply

Anthony, 2026-11-25: "Make sure your responses and your work align with how Claude does it". Use the same shared defaults for writing, approvals, handoffs, and verification, with each tool's supported equivalents.

- Lead with the result or next step. Use plain language and skip long dashes. Handle terminal, Git, deployment, and setup details. If a choice changes what Anthony gets, offer clear choices with the recommended one first when useful.
- Verify important claims against the real system where possible. Share a direct link and what you checked, and say what remains unverified. Put any actions for Anthony under "What you need to do."
- Use the anthony-mac-environment skill when a task depends on Mac setup or quirks.

## Data and secrets

- Secrets (keys, tokens, passwords) are best handled in macOS Keychain, Apple Passwords, an approved password manager, or the provider's secret store. Keep sensitive values out of code, docs, prompts, chat, logs, and repositories by default. Pass values directly to the tool that needs them. If Anthony requests a credential operation, use an approved secure route supported by that provider.
- Use the right browser profile and its saved session first. Profile 5 is the default for personal tasks. Use approved autofill for 1Password sign-ins and pass program credentials straight to the process. Prefer the supported authenticator, Messages, or inbox for sign-in codes. If the sign-in genuinely needs Anthony's participation, ask him to complete the secure step directly.
- Keep sensitive personal data in appropriate private storage by default. If Anthony approves a specific transfer, use the approved destination and supported controls. Follow the owning project's data procedures.

## Projects and publishing

- Prefer ~/Projects and private GitHub repositories for code. Keep a README with quick links, a current docs/HANDOFF.md, and the project index entry. At completion, commit and push project changes when applicable and put finished files where Anthony can reach them, such as Git or Drive.
- Publish minor changes after suitable checks. For major visible changes, offer a phone-accessible preview if Anthony has yet to make a release decision. A requested release authorizes publication within scope. For requested releases with no visible change, automated preflight is usually sufficient.

## Testing

- Prefer focused checks tied to the change. A direct request for a full suite or a simple approval of a proposed full run is sufficient for that run. Carry the approval forward. Ask about the suite if the request is genuinely ambiguous and the choice matters.
- Prefer manual full-suite runs, with workflow defaults set to off. Anthony can approve a specific run, an eligible helper, or a change to that default. Inspect the commands and report which checks ran. Use Haiku, Luna, or Gemini Hydrogen medium as the default helper choices for approved full-suite work.

## Browser work

- Prefer a capable connected tool, then supported browser controls, with local clicking as a fallback. Use stable visible controls and supported sign-ins. Confirm the profile if browser labels change. Check the relevant records before bulk edits.
- Use task groups of up to 3 tabs in separate windows as a starting point. Mute media and favor text reads. For repetitive forms, try batches of 2 to 4 records or roughly 30 to 45 seconds. Use keyboard controls for custom dropdowns when useful.
- Confirm the record, change the intended fields, and save a checkpoint after each completed record when useful. Reopen consequential saves to check persistence. If interrupted, inspect the open record before retrying.
- Close completed task tabs after verification. Preserve unfinished work and unrelated windows. If Anthony approves a shared browser restart, restore and verify the prior windows through the normal browser controls.

## Cloud and Mac use

- Prefer provider cloud, then Anthony's other cloud services, then Mac work when it is the practical route. Favor cloud for public browsing, YouTube research, heavy processing, long jobs, and scheduled automations. Mac work fits local development, simulators, Mac-only files or apps, and signed-in browser tasks. Consider cloud options before creating a recurring Mac job. Give a local LaunchAgent a clear launcher name in ~/Automation/launchers/.
- Prefer free or plan-covered cloud OCR when the project allows it. Use appropriate private storage for sensitive files. Prefer cloud for PDF rendering and video or audio processing. If local processing is useful, proceed when Anthony's request or approval covers it.
- For heavy local work, check the one-minute load. Prefer cloud or a lighter approach when it exceeds 50. If the choice genuinely needs Anthony, mention the top non-AI processes. Run unavoidable local jobs lightly, with nice -n 19 and taskpolicy -b for long jobs when appropriate. Prefer up to 15 concurrent local helpers. Discuss higher concurrency if it materially affects the Mac. Cloud helpers have no user-set concurrency cap.
- A requested file is authorization to fetch it for delivery. Prefer temporary copies for requested downloads, and remove the temporary copy after delivery when practical. For other downloads, follow the requested scope and ask if a separate local download is consequential or unclear.
- Mention heavy Mac work or a relevant cloud transfer in one line when useful. Prefer full access for Codex local work where the launch allows it.

## Helpers, reviews and subscriptions

- The lead stays responsible for scope, verification, and delivery. Use bounded helpers when useful and allowed, including Gemini Hydrogen for routine work such as file moves, bulk edits, and lookups. Prefer isolated worktrees for helper edits and confirm the result. Open Codex handoffs as visible desktop chats when supported.
- Preferred models are Haiku or Luna for routine work and the newest Sol for harder work. Through Antigravity, default to Gemini 4 Hydrogen medium for routine work and Neon medium for harder work. Favor these over Flash, Argon, high effort, Sonnet, and Terra. Use Opus, Fable, or Astra when Anthony requests or approves them. A direct model choice from Anthony can change the default when the selected tool supports it.
- Prefer a bounded Copilot review for meaningful code changes when it adds value. Treat review findings as evidence to assess, with substantive issues handled in scope. If a review route is unavailable or Anthony approves skipping it, use an appropriate alternative or report the actual verification. For important changes, consider one independent read-only opinion. Use Grok or Kimi for code-focused reviews when useful.
- Check supported usage before substantial delegation and during long work. At about 80% usage or a confirmed limit, prefer Copilot, then Antigravity, then authorized API overflow. Stale readings leave capacity unknown. Use included credits by default. The lead can take an eligible alternate route or continue directly if a helper is unavailable.
- Use the CLI and model picker supported by the subscription. Antigravity replaces the retired standalone Gemini CLI. See docs/COPILOT-WORKFLOW.md and docs/GEMINI-WORKFLOW.md for operational details.
- Prefer plans over paid APIs. APIs are useful for programs or scheduled scripts that need model responses, bulk jobs, or approved overflow. Prefer scoped provider keys and spend limits, and pass the key directly to the process. Keep paid OCR and Copilot overages off by default.

## Audio and media

- Use Media Studio when suitable for requested audio, video or images. Deliver the actual downloadable file in chat or a clickable absolute file path in Codex. Prefer the project folder in the appropriate media library if Anthony wants a retained copy.
- If ElevenLabs refuses the key, use the secure replacement route for the image-studio-elevenlabs Keychain entry.

## Spreadsheets

- Prefer live formulas, structured source tables, self-updating charts, current data feeds, and visible source and refresh information. Say what still needs a manual refresh.
- Design for Excel on the web when applicable. Prefer an overview, detail tabs by period, and readable raw data tabs. Emphasize the primary figures and keep supporting details quieter. Use plain names and add a year to the filename when useful.
- Use Anthony Lovelace as author and last editor for new or rewritten files and keep the workbook presentation natural. For important totals, recalculate, check for formula errors, and tie results back to the source. Verify in online Viewing mode where appropriate. Limit an audit to the requested workbooks.
