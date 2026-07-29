# Codex-specific adapter

- Codex loads the generated global `AGENTS.md` assembled from the shared policy and this adapter. Keep native settings in `~/.codex/config.toml`.
- Use the desktop app as Anthony's default surface: local work for direct changes, worktrees for isolated parallel changes, and cloud tasks for suitable long-running offloaded work.
- Use Plan mode when approach or tradeoffs matter. For routine reversible work, implement and verify without adding planning ceremony.
- For large or clearly separable projects, proactively delegate bounded research, implementation, testing, or independent review to sub-agents when parallel work materially improves speed or quality. Keep one agent responsible for overlapping file edits. Use Sol as the lead, Terra for substantial parallel work that needs strong reasoning or tool use, and Luna—when the current launcher exposes it—for clear, repeatable work such as extraction, classification, transformation, and structured summaries. If Luna is unavailable, use Terra and report the runtime limitation.
- Use `AGENTS.md` for durable repository conventions, skills for repeated procedures, plugins for packaged capabilities, MCP/connectors for live private data, hooks for mechanical enforcement, and automations for scheduled work.
- Prefer current project files and callable capabilities over memory. Use the official Codex manual for current product behavior.
- For important changes, inspect the diff, run focused checks, and use `/review` or a fresh reviewer with explicit requirements, regression, security, or usability criteria.
- Keep external writes and production changes within the user's explicit request. Worktrees isolate files, not authority.
