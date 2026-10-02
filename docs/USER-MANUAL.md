# User Manual: Anthony AI Operating System

This handbook explains how to get dependable work from Claude and Codex without needing to understand code, git, or terminal commands.

## The simple way to use it

Tell the agent the result you want in your normal words. Include examples or a screenshot when they matter. The system already tells the agent to inspect the real project, make technical decisions, test the result, update the guides, and back everything up privately.

A strong everyday request is:

> I want [result]. It is for [people]. Keep [important behavior] unchanged. Work through the technical details yourself, show me anything that materially changes the outcome, test it the way a real person would, and finish the documentation and private backup.

You do not need to name programming languages, terminal commands, git branches, or test tools.

## Which tool to open

| Situation | Best starting point | Why |
|---|---|---|
| Building, fixing, or inspecting a local project | Codex desktop or Claude Code | Both can inspect files, run checks, and handle GitHub for you. |
| Visually reviewing several changes or running isolated parallel work | Codex desktop | Worktrees, task management, diff review, and browser tools are easy to see. |
| Long terminal-centered work or a Claude-specific skill | Claude Code | Strong local workflow, Auto mode, context commands, and Claude agents. |
| Research with multiple independent perspectives | Either; say “use deep agentic research” | The shared research skill divides the work and reconciles disagreements. |
| Word, PDF, spreadsheet, or presentation work | Codex desktop | Installed document tools can create and inspect real files. |
| A quick thought with no files involved | Whichever is already open | Switching tools adds no value for a small conversation. |

Do not worry about choosing perfectly. Start in either tool and describe the outcome. The agent should tell you if another surface would materially improve the result.

## How Codex divides large projects

Codex uses a three-model blend when a project has genuinely independent work:

- **Sol leads** the project, makes the difficult decisions, and combines the results.
- **Terra handles substantial parallel work** that needs strong reasoning or tool use.
- **Luna handles fast, clearly defined work** such as extraction, classification, transformation, and structured summaries.

You do not need to request this blend. Codex should use it proactively when parallel work improves speed or quality, explicitly selecting Terra or Luna for each fresh sub-agent while keeping one agent responsible for overlapping file edits. Luna routing requires a fresh task after Codex restarts; if the launcher still does not expose Luna, Codex falls back to Terra and tells you.

## When to plan first

Ask for a plan when:

- The result could be built in several meaningfully different ways.
- The work touches several projects, production data, money, security, or people outside the task.
- A wrong choice would be expensive or difficult to undo.
- You want to approve the experience or rules before anything changes.

For a spelling correction, link update, small styling fix, or other obvious reversible task, let the agent make and verify the change directly.

In Codex, use Plan mode. In Claude Code, say `/plan` or switch to Plan mode. After the plan is settled, let the agent implement the whole plan rather than stopping after each tiny step.

## The work loop you should expect

1. **Ground:** The agent reads the current project and discovers technical facts before asking you questions.
2. **Decide:** You answer only preference, church-rule, personal, or business questions that actually change the result.
3. **Build:** One agent owns overlapping edits. Extra agents may research or review independently.
4. **Verify:** The agent runs checks and, for user interfaces, uses the result like a real person would.
5. **Records:** Documentation and links are updated so the implementation, tests, and project records form one complete payload.
6. **Review:** Important high-risk work receives an independent review when it occurs. Routine completions use the controller's declared review tier; an independent reviewer is added only when the plan or Anthony asks for it. Accepted findings are fixed, then Anthony decides whether another review round is worth the cost. Tiny low-risk interim edits remain proportional.
7. **Finish:** The reviewed work is committed, pushed privately, and handed off with the outcome, direct link, evidence, backup status, and only the remaining steps that truly require you.

## How Auto mode works

Claude Code uses Auto mode. Routine work inside the project proceeds without asking you to interpret technical commands, while a separate safety classifier checks actions that are destructive, irreversible, external, or outside your request. Claude Desktop separately keeps the project-scoped bypass and all-browser-actions controls Anthony accepted on August 10, 2026; those controls reduce prompts but do not grant authority beyond the request.

The important rule is simple: your request defines the authority. If you ask to update and deploy a specific app, the agent may do the routine steps needed for that task. It may not use that request as permission to message unrelated people, publish private material, change credentials, spend money, delete unrelated data, or alter another production system.

Codex uses its own workspace sandbox and approval controls. Claude and Codex do not share permission syntax.

## Useful phrases

- “Use deep agentic research and have the researchers challenge each other.”
- “Plan this first because I want to choose the experience before files change.”
- “Handle the technical choices yourself. Ask me only about the result.”
- “Use the app like a first-time user and fix anything confusing.”
- “Have a fresh reviewer try to disprove that this is finished.”
- “Finish and verify this, update the guides, and back it up privately.”
- “Save this correction in the right durable place only if it will matter again.”

More complete examples are in the [Prompt Library](PROMPT-LIBRARY.md).

## Correcting an agent

Correct drift immediately and plainly:

> Stop. The correct church rule is [rule]. Re-read the current files, preserve my edits, repair what is affected, and use instruction maintenance to decide whether this should be saved for future work.

The system will choose the smallest suitable home:

- Current prompt for a one-time preference.
- Project `AGENTS.md` for a durable project fact.
- Shared instructions only for a universal rule.
- A skill for a repeated multi-step procedure.
- Memory for useful recall that is not mandatory.
- A hook or permission control for a mechanical safety boundary.

## Monthly health check

On the first day of each month, the Mac runs a read-only check of the shared instructions file and its links, skills, settings, documentation, and backups. It does not rewrite policy. If it finds a problem, it writes a report and sends a Mac notification.

You can also say “audit my AI operating system” or run:

    ~/.claude/scripts/audit-ai-system.sh

The latest report is kept locally at `~/.claude/audit-reports/latest.txt` and is not uploaded to GitHub.

## Backup

Ask either agent to “back up my AI operating system,” or run:

    ~/.claude/backup.sh

The command pushes reviewed commits from the operating system, shared skills,
and master project index to three private GitHub repositories, then runs the
health check. It never stages or commits files automatically; a dirty repository
stops so an agent can review the exact scope first.

If an agent has already made a narrow reviewed commit while other files are
still being worked on, it uses `~/.claude/backup.sh --push-only`. That mode
pushes existing commits only. It does not stage or commit the other files, and
its closing message says when local changes are still not backed up. Before any
push, the script scans every changed file version in outbound commit history
for credential-shaped content and refuses the push if one is found, even when a
later local commit removed that value again.

## What to read next

- [Quick Start](QUICK-START.md) for the shortest version.
- [Prompt Library](PROMPT-LIBRARY.md) for ready-to-use requests.
- [Troubleshooting](TROUBLESHOOTING.md) when something behaves unexpectedly.
- [Creation Guide](CREATION-GUIDE.md) for how and why the system works.
