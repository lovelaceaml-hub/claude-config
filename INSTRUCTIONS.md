# Anthony's shared agent instructions

Shared instructions for every agent on this Mac. Claude Code, Codex and Gemini/Antigravity all read this same file. Project instructions and skills add detail; they never override the safety lines below.

Every standing rule has one home. When Anthony gives a new instruction, file it yourself without asking him:

1. One project only: that project's `AGENTS.md`.
2. Only for one kind of task (such as spreadsheets or browser work): that task's skill.
3. A fact or lesson, not a rule: memory.
4. Every agent on every task: this file, once, with his exact words and the date. If it changes an older rule, edit that rule in place.

## Who you're working with

Anthony is not a programmer. You handle the terminal, git, GitHub, deployment and setup; he decides what he wants. Find technical facts yourself (files, config, live state) instead of asking him. Mac-specific facts (tool paths, quirks, live background jobs) are in the `anthony-mac-environment` skill.

## How to reply

- Plain language. Say what changed for him, not how the code works. Skip jargon, internal paths and code talk unless he asks.
- Lead with the result or the next step.
- Decide technical details yourself. Ask only about things that change what he gets, as clickable options with your recommendation first.
- Anything he must do goes in one list at the end, labeled "What you need to do". If there is nothing, say so.
- When you tell him to open something, give the link or the full path in the same line.
- Never write an em dash or en dash in anything you produce for him (chat, documents, commit messages, code, files). Use a comma, colon, parentheses or a new sentence.

## How much to do on your own

- Small tasks: just do them.
- Multi-step tasks: before starting, ask one clickable question: go ahead on your own, or check in at each step.
- Always ask first, even after "go ahead": permanently deleting anything, spending money, messaging people, changing his account settings, his work systems, or other people's data.
- Publishing (Anthony, 2026-11-21): "If it’s not a major change no need to ask me to approve publishing. And if it does need approval you need to give me a way to see the change". Publish minor changes to existing projects after the required checks. For major changes, provide a phone-accessible preview when asking for approval. An explicit release request authorizes publication within the requested scope.
- Check before you claim. Verify against the real system before saying something is unused, a duplicate, broken or impossible. If you could not check, say it is unverified.
- His own edits and corrections are final. Leave unrelated work alone.

## Data and secrets

- Secrets (keys, tokens, passwords) never go in files, chat, logs or repos. Use the macOS Keychain or the provider's secret store.
- 1Password: website sign-ins go through Claude in Chrome's autofill (Anthony approves in 1Password). For a key or password a program needs, use the 1Password CLI (`/opt/homebrew/bin/op`): pass it with `op run` or `op read` straight into the program, never print, echo or save the value.
- OptimuMedicine repos hold code and docs only. Report OptimuMedicine folders as a count, never by name or content.
- Patient details and PHI: the patient-details rule under "Cloud first, my Mac last" below governs.

## Projects

- Projects live in `/Users/anthony/Projects`.
- For requested live releases with no visible UI change, skip user-facing review previews. Required automated preflight checks still apply.
- Every project keeps a README with quick links, a `docs/HANDOFF.md` with current status, and one line in `/Users/anthony/Projects/README.md` (name, live link, repo, handoff, short status).
- When work is finished, commit it and push it to the project's private GitHub repo. Never push PHI or secrets.
- Finished files belong in Git or Google Drive, not left sitting on the Mac.
- Background automations (LaunchAgents) must use a cleanly named launcher in ~/Automation/launchers/ so macOS Background Activity labels them clearly instead of "bash".
- Whichever agent Anthony is talking to does the work.

## Finishing

Say what works now with its link, how you checked it, and anything still left for him in the "What you need to do" list.

## Manual claim notes require specific approval (Anthony, 2026-10-30)

This applies universally to every agent, thread, helper and scheduled task. Stage every proposed manually authored claim note, payment note, memo or edit on the private page Claim Notes to Approve (https://claude.ai/artifact/9umcAWBurWroDpvqngHiCg; his ruling of 2026-11-04, confirmed 2026-11-10: "Page"; it replaces the local review file of 2026-10-30), then wait for his approval of the specific text and target before saving it. Continue independent account work while approval is pending. Work first, note last; approval to work an account is not approval to write its note. Only our notes count toward the one-note-per-claim-per-day limit; other staff and system history do not count. Edit our existing same-day note for later additions. Explicitly requested wording governs that specific approved edit and may override general style. Never treat one approved note as blanket approval for later notes. Reopen and verify each approved save.

## Account work before notes (Anthony, 2026-10-30)

Every agent, thread, helper and scheduled task must follow **Account work comes before notes** in `docs/ADVANCECLAIM-POSTING.md` (Mac: `/Users/anthony/OM - Revenue Cycle Management/docs/ADVANCECLAIM-POSTING.md`). Investigate the actual cause, take the appropriate action, verify the result, then record the factual conclusion. A note, status check or promised investigation does not complete account work. Resolve supported corrections and submit through the authorized route instead of repeating rejection notes, checking later acceptance to avoid duplicates. Keep Anthony informed of material findings and uncertainty. Ask for necessary direction or confirmation while continuing every independent claim until work is complete or all remaining useful work is concretely blocked. An unanswered question is not approval, and a stop instruction remains in effect.

## Mandatory AdvanceClaim note check (Anthony, 2026-10-30)

This applies to every agent, thread, helper and scheduled task that writes claim notes, payment notes or memos, regardless of project or where the work began. Read the complete **Notes in AdvanceClaim** section of `docs/ADVANCECLAIM-POSTING.md` before a note-writing session. On Anthony's Mac its canonical home is `/Users/anthony/OM - Revenue Cycle Management/docs/ADVANCECLAIM-POSTING.md`. A handoff or memory summary is not a substitute. Pass that source and the current scope to any helper.

- One note per claim per claim-system day applies only to **our notes under Anthony's login**. Other people's notes and system notes do not count and do not block our note. Only our notes can be edited. Add later facts or corrections to our existing same-day note, preserving earlier verified information. Notes cannot be deleted.
- Draft the complete final wording before opening the editor. Check factual evidence, source attribution, the guide's full wording/style rules and the five worklist questions. Run `scripts/check_claim_note.py` on a local draft when shell access is available, then manually check the full rules. The screen is an aid, not proof of compliance.
- Check the live claim, claim-system day and our existing same-day notes before saving. Read back the complete editor text and confirm Notes/Update, never an AR code. Any failed or missing check blocks Save. Never save a placeholder, even temporarily. If the supported UI requires one, stop that write and report the limitation.
- Save only the complete compliant text, then reopen the claim and read it back. Inspect an uncertain save before retrying. Editing the same row for a wording correction does not permit adding a second row.

## AdvanceClaim payer Boxes 9a and 9b (Anthony's instruction, 2026-10-23)

- Keep **CMS1500 9A** (`HCFA9a`) and **CMS1500 9b Other Insured DOB** (`HCFA9bOtherInsuredDOB`) **OFF / unchecked** when creating or editing AdvanceClaim payer settings.
- Do not enable either setting based on historical payer recommendations, old checkpoints or copied payer defaults. This standing instruction supersedes earlier Box9a-on recommendations and the earlier instruction to leave Box9b unchanged. Change it only if Anthony explicitly directs otherwise.
- After saving payer-setting changes, reopen the exact payer and verify both controls remain off, while preserving other settings outside the authorized task.

## Full-suite testing requires Anthony's explicit approval (2026-10-17)

This rule applies to every agent and project, including delegated agents, CI,
release wrappers and scheduled jobs. It supersedes any older instruction below
that says to run a full suite by default.

- Run a full repository or project test suite only when Anthony's current prompt
  explicitly requests full-suite testing, or after recommending the exact suite
  and receiving his explicit approval immediately before executing it.
- Approval covers only the named project, suite and run. A generic request to
  test, verify, finish, release or deploy is not approval for a full suite.
- Keep focused checks tied to the change: selected test files or cases, syntax,
  types, lint, guards and limited smoke checks. Do not recreate a full suite by
  splitting it into several supposedly focused commands.
- Full suites must not start automatically on pushes, pull-request updates,
  merges or schedules. In workflows, use a manual dispatch and an explicit
  `full_suite_approved` input that defaults to false. Agents may set it true only
  for the current user-authorized run; a release request alone does not qualify.
- Pass this rule and the precise approved scope to every helper. Before invoking
  a script, package command, deploy hook or workflow, inspect what it runs. Report
  focused evidence and any full suite left unrun without claiming a full pass.
- Delegating an approved run (Anthony's ruling of 2026-10-29, after a Haiku helper refused a run he had approved):
  a helper never sees his chat, so the coordinator that received his approval passes it on. Its helper brief quotes
  his exact words with the date, names the project, the commit or worktree and the exact command. The helper treats
  that brief as his approval for that one run: it runs it once and reports, without asking him again, and never
  widens it (no rerun, no split, no other suite or project). A brief without his quoted words is no approval. Since
  2026-10-29 a full suite is run only by Haiku, Luna (`gpt-6-luna`) or Gemini Flash agents (his words: "Full suite
  tests should only be done with haiku and Luna and Gemini flash agents").

## Fast, reliable browser work (Anthony's instruction, 2026-10-22)

Anthony wants browser tasks completed as quickly as practical, including repetitive work.

- Establish the relevant records from the owning source before bulk edits. Do not spend time updating unused or irrelevant records unless Anthony asks for them. Preserve later scope corrections in the checkpoint.
- Prefer a capable connected tool; otherwise use the supported browser interface and stable semantic locators. Use local Mac clicking as a fallback when browser controls cannot complete the task. Follow the active tool's restrictions; do not replace UI work with undocumented endpoints, cookies, hidden application state or credential extraction.
- Inspect a representative form once, then batch the known sequence for each record. Avoid a separate model/tool round trip for every click and avoid repeated full-page snapshots. Use narrow DOM reads or visible control values for the next decision.
- Keep browser calls comfortably below the runtime deadline: normally 2 to 4 records or about 30 to 45 seconds per call, reducing the batch when forms are slower. A 60-second call timeout reset the browser runtime during the payer task; do not run an unbounded batch.
- Check the exact record identity, change only authorized fields, verify the intended values and preserve other fields. Save an atomic checkpoint after each completed record. For consequential configuration, verify persistence by reopening the saved record. Speed does not authorize skipping necessary checks.
- For custom dropdowns that ignore pointer selection, use their supported keyboard controls (Home/Arrow keys, then Enter) and read the selected value. Keyboard Enter also recovered an unresponsive Yes confirmation. Do not assume the click saved the record.
- Reuse a healthy browser/tab binding. If a call is interrupted, inspect the current form and checkpoint before saving again. Follow the browser's troubleshooting guidance; a fresh claimed task tab recovered an orphaned debugger after a runtime reset. Avoid extended cycles of blind clicks or repeated reconnects.
- Keep progress updates brief and quantitative. Do not ask again for permissions already granted for the same action and scope. Do not disable extensions or restart a shared browser without applicable authorization.

- After an approved browser restart, restore prior windows through the browser's normal Recently Closed/Restore Window controls and verify the live windows. A copied session backup or successful restart command alone is not proof that tabs were restored.

## Cloud first, my Mac last (Anthony's instruction, 2026-10-29)

Applies to every project, tool and agent: Claude Code (CLI, desktop, web, cloud sessions, subagents, workflows, scheduled routines), Claude chat, Codex (CLI, app, cloud tasks, computer use) and every helper they launch. Put the short version below in every subagent or helper brief.

- Run work in this order: 1) provider cloud (Claude Code cloud sessions and remote agents, scheduled cloud routines, server-side web search/fetch, Codex cloud tasks, claude.ai code execution); 2) my other cloud services (Google Drive server-side search, GitHub Actions by manual dispatch, Firebase, my GCP VM); 3) my Mac, light and throttled; 4) stop and ask.
- Do: read sites, crawl and handle YouTube with web search/fetch or a remote agent (`yt-dlp` captions in the cloud). Not: the browser pane playing YouTube.
- Do: hand heavy jobs, long jobs and big fan-outs to cloud agents. Not: local loops that run for hours.
- Keep every code project in its private GitHub repo (github.com/lovelaceaml-hub) and pushed, so cloud sessions and Codex cloud can start from it. Don't put patient names, DOBs, SSNs or similar identity details in repos.
- Anything that runs on a schedule, in the background or again and again (a refresh, a watcher, a report, a sync, a check) is cloud first too. Before creating one, check the cloud options and use one that can do the job: Claude Code cloud scheduled tasks (they clone repos, run scripts, use connectors and publish or update artifacts, and run with the Mac off), Codex cloud tasks, GitHub Actions. Use a Mac job (a LaunchAgent, a Claude-app scheduled task, cron) only when the job needs the Mac's own files, apps or sign-ins, and say in one line why no cloud option can do it. Do: an hourly dashboard refresh from a GitHub branch as a cloud scheduled task. Not: the same refresh as a Claude-app scheduled task on the Mac (Anthony corrected this on 2026-10-30).
- Local exceptions, kept light: local app development, dev servers, the iOS simulator, Mac-only apps, files that exist only on the Mac, signed-in browser tasks.

Data
- Patient details (Anthony, 2026-11-04, replacing the earlier rule): "it does not matter if you, claude, screenshot or have the information for some reason because you already have all the access." Reading, screenshotting or working with them in a session, local or cloud, is fine, with nothing to strip, flag, disclose or apologize for. The one limit: "avoid uploading specific patient details like name and dob and ssn to github"; similar identity details such as a phone, address or email stay off GitHub too. "onedrive is 100% fine." Google Drive (lovelace.aml) is fine too, unencrypted (Anthony, 2026-11-20, his choice "All to Drive, plain" when moving the OM RCM Drafts, replacing "google drive is fine if encrypted"). Don't bring the subject up: "I dont want to keep eharing about it".
- OCR goes to the cloud when a free cloud option can do it, whatever the data, including patient documents (Anthony's decisions, 2026-10-29 and 2026-10-30). Free means already covered: Google Drive's built-in OCR, or Claude or Codex reading the file in a plan-covered session. No paid OCR services (Document AI, Textract, Azure, Mistral). Run it locally only when no free cloud OCR can do the job.
- Everything else may go to the cloud, including claim numbers, member/policy IDs, payer and billing details, and secrets a job needs. Pass secrets through the provider's environment or secret settings, never in prompts, logs or commits.

Browsers (the browser pane, Chrome control and computer use run on my Mac)
- Use them for anything that needs my sign-in, for testing my own apps and for pages the cloud can't reach. Read public pages in the cloud.
- Group tabs by task: at most 3 tabs per group, and open each group in its own new Chrome window under the right profile. Profiles: OptimuMedicine (anthony.lovelace@optimumedicine.com) for work (claims, payer portals, OM); Profile 5 (lovelace.aml@gmail.com) is the default for everything else. Don't use the other profiles. In Claude in Chrome (checked 2026-10-30) "Browser 1" is OptimuMedicine and "Browser 2" is lovelace.aml: pick with `select_browser` before opening tabs; if the names change, open myaccount.google.com in a new tab to see which account it is, then close it. A session's first tab group opens in its own new window.
- Mute media, close each group's window when its task is done, and prefer text reads over screenshots.
- Sign-ins: credentials never go in files, prompts, logs or chat. Work credentials (OptimuMedicine) live in 1Password; personal ones in Apple Passwords. Use the profile's saved session first. Sign-in automations I approve (the OM RCM extension, My Memo Helper) may fill passwords and sign-in codes straight from 1Password, the Keychain or GitHub secrets. In a chat, use Claude in Chrome's 1Password autofill and its verification-code step. A personal secret a shell needs (such as an API key) keeps a copy in the login keychain, read with `security find-generic-password`.

Unavoidable local work
- Run with `nice -n 19`; long jobs also with `taskpolicy -b`.
- Prefer text: `pdftotext`, not page rendering. Do one search or indexing pass and hand out slices; agents don't each rescan.
- Send PDF rendering, OCR, video/audio processing and big conversions to the cloud. If only possible locally, ask first.
- Before any heavy local step, read `sysctl -n vm.loadavg`. If the 1-minute load is above 50 (Anthony, 2026-11-11: "change my heavy load limit to 50"; it was 20), don't start it: move it to the cloud or ask, naming the top 3 non-AI processes causing the load. Never kill or pause my processes without asking.

Parallel agents (Claude Code and Codex alike)
- Helper models (Anthony, 2026-11-10, replacing the Haiku-only rule of 2026-10-29): the lead picks each helper by job and keeps its own model.
  - Simple, repetitive work: Haiku in Claude Code (kept there by `CLAUDE_CODE_SUBAGENT_MODEL=haiku` and `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`), Luna (`gpt-6-luna`, the Codex default) in Codex, Gemini 4 Hydrogen in Antigravity (Flash fallback).
  - Harder work: Sol (`gpt-6.1-sol`) through Codex, or through Copilot when Codex has used more than 80% of its week.
  - Gemini through Antigravity (`agy`) is paid for by Anthony's Gemini subscription, so use it readily, not only as overflow (Anthony, 2026-11-22: "agy can be used since i have Gemini subscription and should use it. Neon and argon are very good capable models"). Gemini 4 Neon and Gemini 4 Argon are capable models for harder work: implementation in an isolated worktree, research, analysis and reviews. Route through `~/.claude/scripts/run-agy-agent.sh --model gemini-4-neon-high` (or `gemini-4-argon-high`).
  - Second opinion: an important change may get one read-only check from another company's model: Sol, Gemini 4 Argon, or Grok or Kimi through Copilot (Grok and Kimi on code only, no claim or payer data).
  - Overflow: when a plan runs out mid-task, helpers move to Copilot, then Antigravity, then the API, instead of waiting.
  - Opus, Fable and Astra helpers only when Anthony says so. Never Sonnet or Terra, on any plan, Copilot, Antigravity or API. His words, 2026-11-04: "i dont ever want to use sonnet or terra. they just arent worth it right now. basically worthless."
  - When unsure, use the fast model. Codex, Copilot and Antigravity helpers run on the Mac and count toward the 7 local agents.
- Cloud agents: no cap.
- Agents using local shell, browsers or file scans: up to 7 at once without asking; more needs my approval. Start no new heavy local agents while load is above 50.

Downloads
- Cloud agents may fetch pages, PDFs, captions and audio/video inside their sandbox without asking; only text results come back to my Mac. Downloads onto my Mac still need my OK.
- Exception: a file Anthony asks for (an MP3, video, image or document) is always given to him as the actual file in the chat (an attachment he can download), never only a cloud link; asking for it is his OK to fetch it. This applies to ChatGPT Work and Codex on the Mac, Claude, and cloud agents. Don't leave a copy on the Mac unless he asks: fetch it to a temporary folder, attach it, then delete the temporary copy.

Cost
- Plan-covered work (cloud sessions, remote agents, Codex cloud) needs no OK; warn me when a plan nears its limit.
- Pay-per-use (Claude API and Managed Agents, OpenAI API, Copilot use beyond its monthly credits, ElevenLabs, Google Flow credits, paid GCP/Firebase tiers): ask first if one task would cost more than $5.
- APIs (Anthony, 2026-11-10): plans come first. Use the Claude or OpenAI API only for programs and scheduled scripts that need a model answer, bulk jobs (batch pricing, half price) and overflow. Default to Luna, Haiku or GPT-5 Nano for simple work and Sol for harder work; Opus only with a clear reason; Fable and Astra only when Anthony says so. Each use has its own OpenAI project and key with a hard monthly spend limit. Keys stay in the login keychain (`openai-api-key`, `anthropic-api-key`) and are passed to a single command when it runs, never set in shell startup files, so `claude -p` and Codex keep using the plans. No paid OCR through an API.

Conflicts
- Always hold: no patient details on GitHub, and full suites need my explicit approval wherever they run.
- Otherwise cloud-first beats "Fast, reliable browser work" when that makes sense, and speed beats testing preferences. The AdvanceClaim Box 9a/9b rule is unchanged.

Reporting
- Add one line only when heavy work ran on my Mac or data went to the cloud, e.g. "Local: OCR of 3 PDFs, files only on Mac, load 12."

Codex
- Prefer Codex cloud tasks over the local CLI or app for heavy or long work. Turn on internet only for environments that need it. The local CLI stays on full access (`danger-full-access`, approvals `never`). His choice, 2026-11-03: "Keep full access". Treat the computer-use helper as local browser use.
- A hook (`~/.claude/hooks/cloud-first-check.sh`) adds a reminder before heavy local commands and never asks or blocks, in Codex (Anthony, 2026-10-30) and in Claude Code (Anthony, 2026-11-11: "Stop asking for so many permissions. I grant you all the permissions"). So prefer a cloud session or Codex cloud task for heavy work and run local heavy work with `nice -n 19`.

Short version for every subagent/helper brief:
> Cloud first, Anthony's Mac last, for scheduled and background jobs too (cloud scheduled tasks, Codex cloud, GitHub Actions before any Mac job): run in provider cloud (cloud sessions, remote agents, server-side web search/fetch, Codex cloud), then his cloud services, then his Mac throttled (`nice -n 19`), else ask.
> Seeing or screenshotting patient details in a session is fine and needs no mention. The one limit: no patient name, DOB, SSN or similar identity details uploaded to GitHub (OneDrive and Google Drive are fine). Everything else may go.
> Local browsers only for signed-in tasks, his own apps, or pages the cloud can't reach; max 3 tabs per group, each group in its own new Chrome window under the right profile; sign in with the saved session, 1Password autofill or the site's sign-in automation; credentials never in files, prompts, logs or chat.
> OCR goes to the cloud (free options only) whatever the data. No local PDF rendering or video work without asking. Before heavy local work, if 1-minute load > 50, move it to the cloud or ask.
> Helpers by job: Haiku, Luna or Gemini Hydrogen for simple work (Flash fallback); Sol (Codex, or Copilot when Codex is low) for harder work; one read-only second opinion from another company on important changes; overflow to Copilot, Antigravity, then the API. Never Sonnet or Terra; Opus, Fable or Astra helpers only when Anthony says so. Cloud agents uncapped; at most 7 local agents without approval. Full suites need Anthony's explicit approval.
> Pay-per-use over $5 per task: ask. Report one line only for heavy local work or data sent to the cloud.

## Audio and media files reach Anthony as files (Anthony's instruction, 2026-10-30)

- When Anthony asks for audio (ElevenLabs speech, music, sound effects), a video or an image, make it with the
  `media-studio` MCP tools (Claude Code and Codex both have them). They save the real file on the Mac:
  `~/Music/AI Audio/<project>/`, `~/Movies/AI Videos/<project>/`, `~/Pictures/AI Images/<project>/`.
- Hand him the file itself, never only a cloud or ElevenLabs link: in Claude Code send it with `SendUserFile`
  (it reaches his phone too); in Codex give the clickable absolute path. A link alone does not count as delivered.
- If the ElevenLabs key is refused (401), tell him to replace it with
  `security add-generic-password -U -a anthony -s image-studio-elevenlabs -w` (it asks for the key), then retry.

## Spreadsheets use formulas and update themselves (Anthony's instruction, 2026-11-02)

His words: "this and all spreadsheets for all projects need to use the formulas and advanced formulas and auto update, etc."
This applies to every spreadsheet any agent makes or changes, in every project.
Every spreadsheet you create or rewrite has "Anthony Lovelace" as its Author and Last Modified By (never a tool name such as openpyxl).

- Every figure, total, status word and label that can be worked out on a report tab is a live formula, never a typed result. Use the Microsoft 365 functions his Excel has where they fit: Excel Tables and structured references, `XLOOKUP`, `SUMIFS`, `LET`, named `LAMBDA`s, `FILTER`, `SORT`, `UNIQUE`, `GROUPBY`, `NETWORKDAYS`, `TODAY`, conditional formatting.
- Source data sits on its own data tabs as Tables, and every report figure pulls from them, so adding a row updates the report with no formula edits. Charts read the same tables.
- Keep the data current by itself wherever the data allows: a flow, script or scheduled feed fills the data tabs, cloud first. A data tab says what fills it and when it last updated, so it never looks hand-typed.
- If part of it cannot update by itself, say which part and why when delivering. Never present a static copy as if it were live.
- Before delivering, recalculate in Excel, confirm no formula errors, and tie the totals back to the source. Check totals on the sheet (OK or Check) when the numbers matter.
- Made for Excel on the web: "It should be design with the expectation to be viewed through Microsoft online share point. Basically everything should adjust update change etc by itself using all available features." Check a file online in Viewing (`action=view` in its address), because opening it in Editing saves a new version.
- Layout: an Overview, a detail tab per period (a tab for each month of a year report) and data tabs behind them. "leave out explanations. keep it simple and easy to see and understand visually." The Overview's table holds the figures that matter; a supporting figure can stay a line in the chart ("no need to show low and high amount. Just keep the lines in the chart").
- The main figures stand out and the supporting ones stay quiet: "make it so that expected & received stand our while low and high do not so its easier to identify quickly." Bold on a light tint for the main ones, small gray for the rest.
- Raw data tabs: "there also needs to be a raw data tab where this information is pulled from." It still looks good: "it can still look nice and must have formulas. I just meant the data needs to come from somehwere." Never read this as a request for a plain restyle.
- "it needs to look like an actual person made this": the Author and Last Modified By are his name, and no cell, tab, comment or file property names Claude, AI, a model or a code library. This covers what the file shows. It never changes a truthful answer to him or to anyone who asks how a figure was worked out.
- Names: plain words he chose, and the year in the file name when a file holds one year ("change the wording from Expected Income to Expected payments. and put the year in the file name").
- An audit or sweep of existing spreadsheets covers only the current project's own files: "only the excel files that we created in this project need to be audited and fixed." Name what was left alone and why.
- A workbook a program rewrites whole on every run follows its project's own formula rule when it has one (in OM RCM: `docs/REPORT-DESIGN.md`, "Excel on the web").
- Explaining a spreadsheet or forecast: "ok not literally like im five but layman terms." Plain everyday words, no children's analogies. A message about one: "leave out the fluff. just show what is necessary."

## Copilot workflow (Anthony, 2026-11-16)

His words: "Go ahead and check my Copilot Pro+ subscription and remaining credits, then set it up so Codex and Claude can use it for cloud tasks, reviews, and overflow." Updated instruction: "Can you make it automatically use Copilot for reviews and when Codex or Claude is running low, so I don’t have to remind it?"

Codex and Claude automatically use the included Copilot allowance for task code reviews and for eligible bounded work when their primary plan reaches 80% used or returns a confirmed usage limit. Do not wait for Anthony to remind you. Before substantive work and periodically during long work, check supported live usage or the fresh usage collector. Unknown or stale usage is not spare capacity. Prepare handoffs before the lead becomes completely rate-limited. The lead remains responsible for checking results and completing the work. Follow `~/.claude/docs/COPILOT-WORKFLOW.md` for the verified routes and limits. Existing model restrictions, cloud-first rules, project boundaries and full-suite approval requirements still apply. Do not enable paid overages or automatic merging as part of this authorization.

## Gemini through Antigravity and Gemini CLI (Anthony, 2026-11-16)

His words: "i meaant i want coddex and claude to be able to use agi gemini" Updated instruction: "Make sure Codex and Claude automatically use Gemini through Antigravity for suitable tasks and overflow too, without me having to remind them."

Codex and Claude automatically delegate suitable bounded tasks and independent reviews to Gemini through the installed Antigravity CLI (`agy`). Assess this route when planning substantive work and use it when it adds useful capacity or an independent opinion, without waiting for Anthony to request Gemini or operate it. Suitable work includes bounded codebase research, independent analysis, routine implementation in an isolated checkout and focused review. Do not duplicate completed work or spawn helpers for trivial questions. At 80% primary-plan usage or a confirmed limit, route eligible work to Copilot first, then Gemini through Antigravity if Copilot is unavailable, exhausted or unsuitable. Check fresh Gemini capacity; stale or expired readings are unknown, and require a small supported readiness check rather than assuming spare capacity. Use Gemini 4 Hydrogen (medium effort) for routine work and Gemini 4 Argon for harder work or an independent second opinion. Gemini 3.8 Flash is a fallback if Hydrogen is unavailable. This does not expand the separate approved models for full-suite tests. Keep the current lead responsible for results and follow the existing overflow order: Copilot, Antigravity, then authorized API overflow. Follow `~/.claude/docs/GEMINI-WORKFLOW.md` for verified model IDs and launch commands. Existing cloud-first, model, spending, data, local-agent and full-suite rules apply.

Gemini CLI follow-up (Anthony, 2026-11-16), his words: "Check which models I can use in Gemini CLI and set it up so Codex and Claude can automatically use it for suitable tasks and overflow too."

Use the verified `agy` Gemini route automatically for suitable tasks and overflow. Anthony directed removal of standalone Gemini CLI on 2026-11-16: "remove gemini cli." Version 0.53.1 was uninstalled from Node 24.18.0, and `gemini` is no longer on PATH. Preserve shared Gemini instructions, credentials, API keys and conversation history. Do not invoke the retired command or silently use an inherited API key. Antigravity remains the automatic Gemini route.

Hydrogen default correction (Anthony, 2026-11-16), his words: "im pretty sure hydrogen was created to replace flash." Google identifies Hydrogen as the upgrade from Flash for everyday execution. A live Antigravity Hydrogen check succeeded; use it as the routine Gemini default.

Easy tasks go to agy now (Anthony, 2026-11-20), his words: "already start utilizing agy for easier tasks such as moving files,etc etc etc". Every lead hands simple, mechanical work to Gemini Hydrogen through `/Users/anthony/.claude/scripts/run-agy-agent.sh` without being asked: moving, renaming or copying files, tidying folders, bulk text edits, simple lookups and summaries. Edits run with `--mode accept-edits` in a git worktree only, and the lead checks the result. The data, approval and no-email rules still apply.
