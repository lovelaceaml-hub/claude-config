# Agents, explained in plain language

Last checked: 2026-10-01

## What is an "agent"?

An agent is a helper AI given one small, bounded job, like "search these files and tell me what you find" or "write this one feature." The AI you're chatting with stays in charge: it hands out jobs, checks the results, and reports back to you. You never talk to the helpers directly.

## What is "fan-out"?

Fan-out means using many helpers at once instead of one. It's worth it for big, wide jobs (checking dozens of files, a full audit, a broad research sweep). For a normal small task, one worker is faster and simpler.

## Who does the work

Since the fresh start on 2026-09-29 there is no default split: whichever AI you are talking to (Claude, Codex or Gemini) does the work itself. Plans with several parts follow the `steps` skill.

## Claude

- Every Claude helper runs on **Opus 5.5** (your ruling, 2026-10-01). Sonnet, Haiku and Fable are retired.
- Claude uses helpers when the task is wide enough to benefit, or when you or an approved plan ask for them. Type `ultracode` to ask for full multi-helper mode.
- There are no custom Claude helper files in your setup. The only ones left are in the archived project at `/Users/anthony/Projects/Archive/preaching-curriculum/.claude/agents/`.

## Codex

- The old named helper files (Sol, Luna, Terra) were retired on 2026-09-29. The names survive only as nicknames for models: Luna is `gpt-6-luna` (building), Terra is `gpt-6-sol` (fact and document checks), Sol is `gpt-6-astra` (critic).
- Codex uses its own built-in helpers, and only when you or an approved plan ask for them. Every Codex helper runs on Luna (`gpt-6-luna`), your choice on 2026-10-01; up to 100 at once, two levels deep.
- When a Claude chat hands work to Codex through the `codex-dispatch` skill, that Codex run gets no helpers of its own. The dispatch command switches them off (`--ignore-user-config`); adding `--enable multi_agent_v2` would bring them back. Tested 2026-08-22.

## Gemini (Antigravity)

Gemini never fans out on its own. Gemini 3.8 Flash is also the one non-Opus model allowed for mechanical jobs (link checks, tidy-up sweeps).

## Where these settings live

- The one rulebook all three read: [`/Users/anthony/.claude/INSTRUCTIONS.md`](file:///Users/anthony/.claude/INSTRUCTIONS.md)
- Planning, helpers and reviews: [`/Users/anthony/.claude/skills/steps/SKILL.md`](file:///Users/anthony/.claude/skills/steps/SKILL.md) and its routing table [`references/routing.md`](file:///Users/anthony/.claude/skills/steps/references/routing.md)
- Codex helper settings: [`/Users/anthony/.codex/config.toml`](file:///Users/anthony/.codex/config.toml) (the `[agents]` and `[features.multi_agent_v2]` sections)

## If something looks wrong

Run the checker: `/Users/anthony/.claude/scripts/audit-ai-system.sh`. It catches drift between what these files say and what's actually configured.
