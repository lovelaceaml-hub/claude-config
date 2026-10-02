# Creation Guide: how the AI operating system works

Last verified: October 1, 2026 (architecture and Codex sections updated for the 2026-09-29 fresh start; see `docs/DECISIONS-instructions-restart-2026-09-30.md`)

## Why this system exists

Anthony has built a large set of apps, automations, documents, and recurring workflows without needing to become a programmer. The earlier setup already had strong standing rules, private GitHub backups, project documentation, custom skills, a project map, Plaud integration, and Mac automations.

The weakness was duplication. Three copies of the same standing rules could drift, five overlapping AI guides had become outdated, Codex was still described as a planning-only sandbox even though the desktop app now controls local projects, and Claude used unrestricted permission bypass on the everyday Mac.

The operating system preserves the successful habits while giving each kind of guidance one authoritative home.

## Research method

Three independent research lanes examined:

1. Current official Claude and Claude Code guidance.
2. Current official Codex guidance and the current Codex manual.
3. Cross-platform instruction architecture, automation, review, and failure modes.

The Claude and Codex researchers then reviewed each other's recommendations. Local inspection compared those findings with the actual Mac, configuration, skills, project index, backup design, and existing guides. The dated primary-source bibliography is in [Research Sources](RESEARCH-SOURCES.md).

## Architecture: one shared file, no adapters

Until 2026-09-29 this was a shared policy plus three per-runtime adapters
rendered into generated files. Anthony replaced all of it with one short file
(old files remain in git history at commit `5ee76f8^`).

```text
~/.claude/INSTRUCTIONS.md         the one shared rulebook (about 500 words)
        ├── ~/.claude/CLAUDE.md     symlink
        ├── ~/.codex/AGENTS.md      symlink
        └── ~/.gemini/GEMINI.md     symlink

~/.claude/skills/                 canonical shared skill repository
        ├── ~/Projects/.agents/skills/          symlinks
        └── project customization folders       symlinks

Each owned repository:
        AGENTS.md                 canonical project contract
        CLAUDE.md                 contains only @AGENTS.md
        docs/HANDOFF.md           current state and next work
        docs/PLAN-*.md            numbered plan plus Build log

Native settings stay separate:
        ~/.claude/settings.json
        ~/.codex/config.toml
```

Persistent non-sensitive project artifacts use the configured Google Drive
account `lovelace.aml@gmail.com` through the mounted root recorded in
`/Users/anthony/Projects/docs/STORAGE-PATHS.json`. Projects keep active code,
dependencies, live databases, credentials, and app state local for reliability;
their README and affected guides link both the exact mounted storage path and
the observed Google Drive folder URL whenever the project uses Drive outputs.
The file-by-file migration tool lives in
`/Users/anthony/Projects/docs/storage_migrate.py`. The historical broad
migration manifest is
`/Users/anthony/Library/Application Support/Anthony/storage-migration/manifest-2026-08-03.tsv`;
the verified Section 12 move uses
`/Users/anthony/Library/CloudStorage/GoogleDrive-lovelace.aml@gmail.com/My Drive/Anthony Mac Storage/Backups/Section 12 Storage Move Manifest 2026-08-11.json`.
The observed [Anthony Mac Storage Drive folder](https://drive.google.com/drive/folders/1rwJkIJ6hn8zNxh5DsYloB4DNFfuHGTz1)
and current path map are recorded in
`/Users/anthony/Projects/docs/STORAGE-PATHS.json`.

The shared policy contains only behavior that genuinely applies everywhere: plain-language communication, scope and authority, agent-lane boundaries, owned-project backup and slim documentation, verification, preservation of work, durable-guidance routing, provenance, and completion reporting. Verification avoids taking over Anthony's live mouse, keyboard, or focus unless he is warned first and approves one batched check. Codex is the default implementation lane; Claude implements by assignment; Antigravity is the backup. A plan and its Build log carry state across deliberate section-boundary switches.

For new apps and future redesigns, it also carries one concise completion rule: the agent interviews Anthony in short groups, shows relevant references and assets, supplies a complete clickable phone/desktop model, records the hosting decision, freezes the approved direction, and blocks completion until the real production build passes fidelity, accessibility, function, and performance checks. The detailed process and free Playwright-based packages live in the shared `build-polished-apps` skill so they load only for interface work.

That skill also owns the external asset and motion system. Its reviewed source catalog and adoption gate load only for interface work, while the shared 21st.dev CLI lives in the user-owned `~/.local` tools folder and keeps its sign-in in an owner-only local file. Claude and Codex call the same CLI and login; search and retrieval are the default boundary, while paid generation and external publishing or mutation require a separate explicit request. The monthly audit checks the connector, credential permissions, skill routing, and fail-closed catalog policy without storing the token in Git.

The skill now also owns a deterministic hosting recommender. Firebase App Hosting Blaze is the initial full-stack React/Next.js recommendation, Firebase Hosting Spark is the static default, proven Vercel/Supabase stacks are preserved without a clear migration benefit, and sensitive personal apps remain local/Tailscale unless public hosting is explicitly approved. Current official plan terms, pricing, quotas, and regions still must be checked for each project.

Claude and Codex adapters contain product-specific behavior. This avoids pretending that Claude permissions, Codex sandboxes, hooks, worktrees, memory, or scheduled tasks use the same syntax or precedence.

## Why procedures became skills

Always-loaded instructions consume context on every task, including tasks where the procedure is irrelevant. The four shared skills hold detailed work only when needed:

- `deep-agentic-research`: independent lanes, primary evidence, disagreement reconciliation, and cross-review.
- `project-lifecycle`: project intake, the canonical per-repository contract, private backup, slim documentation, and master-index maintenance.
- `finish-and-verify`: evidence, real-user validation, review, documentation, GitHub backup, and handoff.
- `instruction-maintenance`: choosing the smallest durable surface for a correction.

This follows both vendors' progressive-disclosure guidance and keeps the universal policy small.

## Default operating loop

The shared loop is risk-based rather than ceremonial:

1. Inspect the actual environment.
2. Ask only questions whose answers materially change the result.
3. Plan when uncertainty or consequences justify it.
4. Execute routine reversible work directly.
5. Verify with deterministic or visible evidence.
6. Give important high-risk interim work its declared independent review. At project or full-plan completion, run the plan's declared controller review; add an independent review only when the plan or Anthony requests it.
7. Repair and re-verify accepted findings once. Ask Anthony before any second review round, then commit, push, and hand off.

Interface work adds a permanent design-to-build loop:

1. Ask only one to three unanswered design or hosting questions at a time.
2. Present at least five exact candidates for each relevant reference or asset category, then audition only the best one to three.
3. Make all three directions clickable on phone and desktop; expand the chosen direction into the complete primary journey and important states.
4. Record the provider, plan, access, cost, region, caching, runtime, and measurable upgrade triggers in `HOSTING-DECISION.md`.
5. Freeze privacy-safe references and hashes, build with deterministic content, compare the real app at matching viewports, and correct unexplained differences.
6. Run the production performance gate, including mobile, repeat, cold/warm, transfer-size, and 50-simultaneous-user evidence.

Agents may not refresh references from a weaker implementation merely to make a check pass. Missing clickability, phone/desktop evidence, references, hosting decisions, performance evidence, or unexplained mismatches blocks completion.

Parallel agents are valuable for genuinely independent workstreams, large read-heavy exploration, or reviewers with different rubrics. They are not automatically better for linear work. Concurrent writers need disjoint absolute-path ownership; shared files and interfaces keep one sequential owner.

## Codex model routing and review

The Codex chat Anthony is talking to does the work itself (its default model is whatever `~/.codex/config.toml` names) and stays solo unless Anthony or an approved plan names helpers; it then uses Codex's built-in sub-agents. The custom role files in `~/.codex/agents/` were retired on 2026-09-29. At completion, follow the plan's declared review tier and add an independent reviewer only for high-risk or explicitly requested work. When a required review does not pass, automatically correct in-scope findings, rerun verification, rebuild the isolated payload, and retry while meaningful progress continues. Ask Anthony only after five consecutive unsuccessful review results for that gate, or earlier when only he can answer or new authority is required.

Codex-to-Claude reviews cross one intentional operating-system boundary. Claude stores subscription credentials in the macOS Keychain, which Codex's workspace sandbox cannot read. Codex therefore launches the already tool-free, history-free review through `/Users/anthony/.claude/scripts/run-codex-claude-review.sh` with an explicitly escalated shell call. The launcher pins the native Claude executable, validates the owner-only isolated payload, keeps every model-visible tool disabled, validates structured non-empty output, and atomically preserves the verdict in an owner-only result file before exit. A failed sandboxed `claude auth status` check is treated as unknown, not as evidence that Anthony must sign in again.

Bounded Claude agent analysis uses the parallel `scripts/run-codex-claude-agent.sh` boundary. It permits only `Read`, `Glob`, and `Grep` inside one canonical project root, requests structured non-empty output, preserves the result in an owner-only file, and disables shell commands, edits, web access, connectors, customizations, and persistence. Implementation is never smuggled through that read-only bridge; it requires a declared Claude lane.

Whoever writes never grades their own work: Claude grades Codex's diffs, and Claude-side agents run Opus 5.5 only (Anthony's ruling, 2026-10-01). The stable intent is recorded in `config/codex-config-baseline.toml`; machine-generated Codex state remains only in the live `~/.codex/config.toml`.

Lane and model selection became **pool-aware** in August 2026. The providers bill to six independent quotas, and Claude's shared weekly is consistently the scarce one while Codex and Antigravity sit near idle, so each job routes to a pool with headroom and Claude's pool is reserved for plan authoring, code-diff review, and adjudication. The routing table, the continuous 80/95/100 rule, and the retry ladder live in `skills/steps/references/routing.md`; `scripts/check-routing-models.py` verifies during the monthly audit that every model it names still exists. A Claude-only `SessionStart` hook surfaces live utilization as a convenience, it cannot bind Codex or Antigravity, so the table, not the hook, is the runtime-neutral record.

## Permission decision

Claude Code host settings use Auto mode. It performs routine in-project work with few prompts while a separate classifier reviews shell, network, destructive, and external actions. The configuration keeps Anthropic's built-in `$defaults`, adds Anthony's private GitHub organization and workspace as trusted context, and records explicit soft boundaries.

Claude Desktop is a separate accepted trade: Anthony chose project-scoped `bypassPermissions` dispatch and `allowAllBrowserActions` on August 10, 2026. Those controls reduce prompts but do not expand task authority, protected paths, confirmation requirements, or the permitted project root, and agents must not copy them to new roots automatically.

The user request remains the source of authority. A precise request can authorize a normally sensitive action; vague cleanup language cannot. Denials should be reviewed or clarified, never tunneled around.

Codex retains its native project trust, sandbox, and approval system. Its live `config.toml` is not copied into Git because it contains auto-generated paths, hashes, and surface state. A small reviewed baseline records only stable intent.

## Backup design

The existing three-repository design remains:

- `claude-config`: allow-listed operating-system files. Claude auto-memory is
  deliberately local and excluded from Git history.
- `claude-skills`: canonical personal skills.
- `projects-index`: the master list at `~/Projects/README.md`.

The config repository still ignores everything by default. Only explicitly
reviewed policy, configuration, templates, scripts, scheduler source, and
documentation are invited. Transcripts, auto-memory, tokens, caches, local
settings, and private reports remain excluded. On August 10, 2026, the private
repository history was rewritten to remove all earlier `projects/` memory
objects. Clean post-rewrite encrypted recovery bundles and their verification
record remain local; no rollback bundle containing the removed sensitive
history is retained.

## August 2026 streamlining pass

The first full pruning pass kept the shared kernel and thin adapters, removed
obsolete local memory/workflow/automation state behind verified recovery gates,
separated current LV Zion instructions from its older authentication history,
removed unused or redundant Codex and Anti-Gravity integrations, and rewrote the
two private histories that contained retired memory or fixed-credential rules.

The exact actions, holds, recovery locations, and private commit records are in
[AI System Streamlining, Implementation Result](AI-SYSTEM-CLEANUP-RESULT-2026-08-10.md).

## Monthly audit

The audit is intentionally read-only. It verifies adapters, symlinks, settings, skill discovery, Codex baseline facts, documentation dates, private remotes, and backup state. It reports drift but does not rewrite global policy.

This distinction matters: an unattended agent that “fixes” its own instructions could spread one mistaken inference across every future project. Repairs remain a reviewed task.

## Updating the system

When Anthony corrects recurring behavior:

1. Run `instruction-maintenance`.
2. Choose the smallest correct surface.
3. Update the canonical source, not a generated adapter or symlink.
4. Render adapters and run the audit.
5. Test the behavior in the affected tool.
6. Commit and push the appropriate private repositories.

Review the system monthly for drift and quarterly for pruning. Remove duplicated, obsolete, vague, or contradictory guidance before adding more.

## Record tree and lane board

A parallel plan (see the `steps` skill's Parallel mode) keeps a record tree
of Markdown files instead of leaving research, decisions, and events only
in chat history, and a coordinator can turn that tree into a live HTML
lane board at any point.

`scripts/new-run-tree.sh <project-docs-dir> <plan-id> <plan-path>` creates
the tree. It reads the plan file for every `### Lane N: Title` header (the
lane id is `L<N>`, the title is the rest of the header) and builds
`<project-docs-dir>/runs/<plan-id>/` with five folders (`lanes/`,
`research/`, `decisions/`, `logs/`, `board/`) plus an `INDEX.md` that links
the plan file, lists every lane in a table, and repeats the same facts as
one machine-readable HTML comment per lane in the exact form
`<!-- lane: L2 state: planned model: pending worktree: pending review:
pending updated: <UTC time> -->`. It also seeds one `lanes/L<n>.md` per
lane with the same front matter shape the coordinator fills in as the lane
runs (`lane`, `title`, `state`, `model`, `runner`, `worktree`, `review`,
`depends_on`, `updated`), using `pending` for anything not yet known. Runs
for a single project live at `docs/runs/<plan-id>/` inside that project;
runs that touch more than one repository live at
`/Users/anthony/Projects/docs/runs/<plan-id>/` instead, matching Decision I
in the speed-first parallel plan. The script only fills in files that do
not already exist, so running it again after the coordinator has started
updating lane files never overwrites live state: a second run against an
otherwise unchanged plan file leaves the tree byte-identical to the first.
It needs only bash, coreutils, grep, sed, and awk, and runs under the
bash 3.2 that ships with macOS.

`scripts/lane-board.mjs <run-tree-dir> <out.html>` reads that same tree
(INDEX.md's title, plan path, runner, and baselines table; each
`lanes/*.md` file's front matter, with the lane file winning over the
`INDEX.md` comment block whenever both exist; every file under
`decisions/` and `logs/` by its first heading and first paragraph) and
writes one self-contained HTML fragment: a coordinator box at the top,
one column per lane in swimlane form colored by state, inline SVG arrows
drawn from each lane's `depends_on` into the integration lane, the
integration lane spanning the bottom, a decisions panel, and an event
log. All record-tree text is treated as untrusted data and escaped before
it reaches the page. The fragment has no `<!doctype>`, `<html>`, `<head>`,
or `<body>` tag of its own, so the coordinator hands the file straight to
the Artifact tool (which supplies that wrapper) to publish or republish
the board; per Decision H, republish at each lane start, review landed,
merge, and deploy event rather than only once at the end. `lane-board.mjs
--check` renders the bundled fixture at
`scripts/fixtures/lane-board-sample/` and exits non-zero on any assertion
failure, which is the fast way to confirm the generator still produces a
valid fragment after an edit. The script needs Node and no packages
beyond what Node ships with.

## Limits

- Persistent instructions strongly influence behavior but do not guarantee it.
- Models and product surfaces change; date-stamped claims must be rechecked against official sources.
- A second agent can repeat the first agent's assumptions. Tests and real evidence remain the final gate.
- Claude cloud/Cowork does not automatically inherit every local personal skill.
- Symlinks share content on this Mac but must be recreated on a new Mac.
