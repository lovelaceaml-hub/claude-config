# Agents, explained in plain language

Last checked: 2026-08-22

## What is an "agent"?

An agent is a helper AI given one small, bounded job — like "search these files and tell me what you find" or "write this one feature." The main AI you're chatting with stays in charge. It hands out jobs, checks the results, and reports back to you. You never talk to the helpers directly.

## What is "fan-out"?

Fan-out means using many helpers at once instead of one. It's worth it for big, wide jobs — checking dozens of files, a full audit, a broad research sweep. For a normal small task, one worker (no fan-out) is faster and simpler.

## Codex's three named helpers

Codex (the coordinator app) uses three tuned roles:

- **Sol** — the leader. Plans the work, reviews the finished code, makes the final call. Never delegates its own judgment away.
- **Luna** — the builder. Actually writes the code, one bounded piece at a time.
- **Terra** — the supervisor. Manages a group of Lunas working on one self-contained chunk, but never edits files itself. It also does read-only document reviews when asked.

## Codex fan-out: opt-in, with safety rails

Codex can spin up helpers only when you explicitly ask or an approved plan names them — never merely because a task is wide. Four rules keep an authorized fan-out safe:

1. Only one leader (Sol) is ever in charge — no two bosses.
2. Supervisors (Terra) never edit files themselves — only Luna workers write code.
3. Two helpers never write the same file at the same time.
4. If the system is busy, Codex automatically shrinks the helper count: 100 → 50 → 24 → 12.

## Claude fan-out: opt-in, but pool-aware

Claude Code stays solo by default. Type `ultracode` when you explicitly want multi-helper work; a plan may also name the exact helpers.

If you authorize fan-out, Claude checks its own weekly usage pool first. It only widens out while that pool is under 80% used. Above that, it stays solo to protect your remaining weekly capacity.

You can still type **`ultracode`** in any Claude chat to force full multi-helper mode, even above 80%.

## Antigravity: still asks first

Antigravity (the backup runtime) never fans out on its own. If a job would benefit from multiple helpers, it will recommend that to you and wait for a yes.

## A gap we found and tested (2026-08-22)

When a Claude chat sends work over to Codex through the "codex-dispatch" handoff, that dispatched Codex run gets **zero helpers** — it runs as a single worker, even though Codex normally can fan out on its own.

Why: the dispatch command includes a flag (`--ignore-user-config`) that strips out the setting that turns on Codex's helper tools. We tested it directly — the exact dispatch command showed no "spawn helper" tool available. Adding one extra flag (`--enable multi_agent_v2`) to that same command brought the tool back, and a test helper spawned and replied correctly. So the capability exists and works — it's just switched off in the dispatch path today. This is a fact worth knowing, not a bug that's being fixed by this document.

## Where these settings actually live

- Codex's helper settings: [`/Users/anthony/.codex/config.toml`](file:///Users/anthony/.codex/config.toml) — look for the `[agents]` and `[features.multi_agent_v2]` sections.
- Codex's three named roles (Sol, Luna, Terra): [`/Users/anthony/.codex/agents/`](file:///Users/anthony/.codex/agents/)
- The rulebook all three runtimes follow for fan-out and review: [`/Users/anthony/.claude/skills/steps/SKILL.md`](file:///Users/anthony/.claude/skills/steps/SKILL.md)
- Each runtime's own extra rules: [`/Users/anthony/.claude/policy/`](file:///Users/anthony/.claude/policy/) (`CLAUDE-ADAPTER.md`, `CODEX-ADAPTER.md`, `AGY-ADAPTER.md`)

## If something looks wrong

Run the checker: `/Users/anthony/.claude/scripts/audit-ai-system.sh`. It catches drift between what these files say and what's actually configured. If it flags something, that's the thing to fix — not this document.
