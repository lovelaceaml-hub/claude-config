# Research Sources — Claude + Codex operating practices

Last verified: July 17, 2026

Only current official Anthropic and OpenAI sources were used for product claims. Local recommendations also use direct inspection of Anthony's Mac and repositories.

## Anthropic

- [Claude Code best practices](https://code.claude.com/docs/en/best-practices) — explore, plan, implement, verify, context, and parallel work.
- [Claude Code memory and instructions](https://code.claude.com/docs/en/memory) — `CLAUDE.md`, imports, auto memory, and instruction size.
- [Claude Code skills](https://code.claude.com/docs/en/skills) — progressive disclosure and reusable workflows.
- [Claude Code subagents](https://code.claude.com/docs/en/sub-agents) — isolated roles, permissions, and context.
- [Claude Code permissions](https://code.claude.com/docs/en/permissions) — modes, rule precedence, path behavior, and bypass warning.
- [Claude Code permission modes](https://code.claude.com/docs/en/permission-modes) — Plan, Auto, Accept Edits, and Auto-mode requirements.
- [Configure Auto mode](https://code.claude.com/docs/en/auto-mode-config) — trusted environment, `$defaults`, soft blocks, and validation commands.
- [Claude Code hooks](https://code.claude.com/docs/en/hooks-guide) — deterministic lifecycle enforcement and hook risks.
- [Claude Code MCP](https://code.claude.com/docs/en/mcp) — connector scope and tool context.
- [Effective context engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) — context as a finite attention budget.
- [Effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents) — incremental milestones and end-to-end testing.
- [How Anthropic contains Claude](https://www.anthropic.com/engineering/how-we-contain-claude) — approval fatigue and layered containment.
- [Agentic coding and expertise](https://www.anthropic.com/research/claude-code-expertise) — outcome decisions, domain expertise, and verifiable success.

## OpenAI

- [Codex prompting](https://learn.chatgpt.com/docs/prompting) — goal, context, output, boundaries, planning, and verification.
- [Codex best practices](https://learn.chatgpt.com/docs/codex/best-practices) — durable context, testing, review, skills, and automations.
- [AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md) — global-to-project instruction hierarchy.
- [Build skills](https://learn.chatgpt.com/docs/build-skills) — progressive disclosure and reusable procedures.
- [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents) — bounded delegation and orchestration.
- [Code review](https://learn.chatgpt.com/docs/code-review) — scoped, read-only review and iterative confirmation.
- [Environment modes](https://learn.chatgpt.com/docs/environments/modes) — local, worktree, and cloud choices.
- [Git worktrees](https://learn.chatgpt.com/docs/environments/git-worktrees) — isolated parallel changes.
- [MCP and connectors](https://learn.chatgpt.com/docs/extend/mcp) — live private systems and tool scope.
- [Agent approvals and security](https://learn.chatgpt.com/docs/agent-approvals-security) — approvals, network, and workspace boundaries.
- [Sandboxing](https://learn.chatgpt.com/docs/sandboxing) — filesystem and network containment.
- [Automations](https://learn.chatgpt.com/docs/automations?surface=app) — scheduled local and cloud work.
- [Codex manual](https://developers.openai.com/codex/codex-manual.md) — consolidated current Codex behavior; fetched and checked during this research.

## Evidence policy

- Date-stamp feature claims and recheck them before changing configuration.
- Prefer official pages over remembered behavior or third-party advice.
- Separate documented behavior from local inference.
- When official documentation and a verified current-session capability disagree, record the difference and prefer verified behavior for that installed environment.
