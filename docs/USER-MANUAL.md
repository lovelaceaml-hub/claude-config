# User Manual: Anthony AI Operating System

This handbook explains how to get dependable work from Claude and Codex without needing to understand code, git, or terminal commands.

## The simple way to use it

Tell the agent the result you want in your normal words. Include examples or a screenshot when they matter. The system already tells the agent to inspect the real project, make technical decisions, test the result, update the guides, and back everything up privately.

A strong everyday request is:

> I want [result]. It is for [people]. Keep [important behavior] unchanged. Work through the technical details yourself, report anything that materially changes the outcome, test it the way a real person would, and finish the documentation and private backup.

There is no need to name programming languages, terminal commands, git branches, or test tools.

## Which tool to open

| Situation | Best starting point | Why |
|---|---|---|
| Building, fixing, or inspecting a local project | Codex desktop or Claude Code | Both can inspect files, run checks, and handle GitHub for you. |
| Visually reviewing several changes or running isolated parallel work | Codex desktop | Worktrees, task management, diff review, and browser tools are easy to see. |
| Long terminal-centered work or a Claude-specific skill | Claude Code | Strong local workflow, Auto mode, context commands, and Claude agents. |
| Research with multiple independent perspectives | Either; say “use deep agentic research” | The shared research skill divides the work and reconciles disagreements. |
| Word, PDF, spreadsheet, or presentation work | Codex desktop | Installed document tools can create and inspect real files. |
| A quick thought with no files involved | Whichever is already open | Switching tools adds no value for a small conversation. |

Either tool is a fine starting point. Start in either tool and describe the outcome. The agent should tell you if another surface would materially improve the result.

## How Codex divides large projects

When a project has genuinely independent work, Codex splits it like this:

- **The main Codex session leads** the project (it runs whichever model is picked in the Codex app, normally the newest Sol, `gpt-6.2-sol` since 2026-11-23), makes the difficult decisions, and combines the results.
- **Helpers run on `gpt-6-luna`** when a plan or task benefits from parallel help. One agent stays responsible for any files that overlap.
- **`gpt-6-astra` is the critic** that reviews plans and looks for gaps; it focuses on review rather than building.

## When to plan first

Plan first when:

- The result could be built in several meaningfully different ways.
- The work touches several projects, production data, money, security, or people outside the task.
- A wrong choice would be expensive or difficult to undo.
- You want to set the experience or rules before anything changes.

For a spelling correction, link update, small styling fix, or other obvious reversible task, let the agent make and verify the change directly.

In Codex, use Plan mode. In Claude Code, say `/plan` or switch to Plan mode. After the plan is settled, let the agent implement the whole plan rather than stopping after each tiny step.

## The work loop you should expect

1. **Ground:** The agent reads the current project and discovers the technical facts first.
2. **Decide:** The agent settles technical details itself. Preference, church-rule, personal, or business decisions that change the result are recorded and reported to you.
3. **Build:** One agent owns overlapping edits. Extra agents may research or review independently.
4. **Verify:** The agent runs checks and, for user interfaces, uses the result like a real person would.
5. **Records:** Documentation and links are updated so the implementation, tests, and project records form one complete payload.
6. **Review:** Important high-risk work receives an independent review when it occurs. Routine completions use the controller's declared review tier; an independent reviewer is added when the plan or Anthony's request calls for it. Accepted findings are fixed and re-verified, and another review round runs while meaningful findings remain. Tiny low-risk interim edits remain proportional.
7. **Finish:** The reviewed work is committed, pushed privately, and handed off with the outcome, direct link, evidence, backup status, and any steps still pending with their reasons.

## How Auto mode works

Claude Code uses Auto mode. Routine work inside the project proceeds without asking you to interpret technical commands, while a separate safety classifier checks actions that are destructive, irreversible, external, or outside your request. Claude Desktop separately keeps the project-scoped bypass and all-browser-actions controls Anthony accepted on August 10, 2026; those controls reduce prompts for the configured project roots.

Your request defines the scope: if you ask to update and deploy a specific app, the agent handles the steps needed for that task and stays focused on that scope.

Codex uses its own workspace sandbox and approval controls. Claude and Codex do not share permission syntax.

## Useful phrases

- “Use deep agentic research and have the researchers challenge each other.”
- “Plan this first because I want to choose the experience before files change.”
- “Handle the technical choices yourself and report the result.”
- “Use the app like a first-time user and fix anything confusing.”
- “Have a fresh reviewer try to disprove that this is finished.”
- “Finish and verify this, update the guides, and back it up privately.”
- “Save this correction in the right durable place only if it will matter again.”

More complete examples are in the [Prompt Library](PROMPT-LIBRARY.md).

## Correcting an agent

Correct drift immediately and plainly:

> The correct church rule is [rule]. Re-read the current files, preserve my edits, repair what is affected, and use instruction maintenance to decide whether this should be saved for future work.

The system will choose the smallest suitable home:

- Current prompt for a one-time preference.
- Project `AGENTS.md` for a durable project fact.
- Shared instructions only for a universal rule.
- A skill for a repeated multi-step procedure.
- Memory for useful recall.
- A hook or permission control for a mechanical safety boundary.

## Monthly health check

For the current shared and cloud setup, see [Shared instructions rollout](SHARED-INSTRUCTIONS-ROLLOUT.md). On the first day of each month, the Mac runs a read-only check of the shared instructions file and its links, skills, settings, documentation, and backups. It does not rewrite policy. If it finds a problem, it writes a report and sends a Mac notification.

You can also say “audit my AI operating system” or run:

    ~/.claude/scripts/audit-ai-system.sh

The latest report is kept locally at `~/.claude/audit-reports/latest.txt` and is not uploaded to GitHub.

## Backup

Ask either agent to “back up my AI operating system,” or run:

    ~/.claude/backup.sh

The command pushes reviewed commits from the operating system, shared skills,
and master project index to three private GitHub repositories, then runs the
health check. It pushes existing commits without auto-staging files, so
uncommitted work stays local until committed.

If an agent has already made a narrow reviewed commit while other files are
still being worked on, it uses `~/.claude/backup.sh --push-only`. That mode
pushes existing commits only. It does not stage or commit the other files, and
its closing message says when local changes are still not backed up. Before any
push, the script scans every changed file version in outbound commit history
for credential-shaped content and flags any match before pushing, even when a
later local commit removed that value again.

## What to read next

- [Quick Start](QUICK-START.md) for the shortest version.
- [Prompt Library](PROMPT-LIBRARY.md) for ready-to-use requests.
- [Troubleshooting](TROUBLESHOOTING.md) when something behaves unexpectedly.
- [Creation Guide](CREATION-GUIDE.md) for how and why the system works.
