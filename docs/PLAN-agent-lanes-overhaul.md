# Agent Lanes + Complete System Overhaul

## Context

Anthony is (a) making Codex the default implementer with flexible per-project routing ("lanes"), (b) rebuilding the design workflow, and (c) ordering a complete overhaul of skills, docs, memory, automations, connectors, git, storage, and security: remove what he doesn't use, refine what he does, make everything universal across Claude, Codex, and Antigravity. Grounded by a three-agent read-only sweep of the entire environment (2026-08-10) and a triage of a ChatGPT research report (six ideas adopted, enterprise machinery rejected).

### Locked decisions (interview, 2026-08-10)

1. **Lanes.** Every plan declares a lane — who implements. Default **Codex-led**; Claude-led by exception. Anthony switches at ANY section boundary with one paste; plan file + Build log are the shared memory between runtimes; setup lines name all three runtimes' models. One runtime per project at a time; switches logged.
2. **Planning pipeline.** Claude drafts → Sol critiques (3+ sections / irreversible / real-people data) via `codex exec --sandbox read-only` briefed to argue AGAINST → Claude finalizes. Plans authored for **Luna to execute**: concrete, one-chat-sized, ambiguity closed at planning.
3. **Build (Codex lane).** Fresh Codex chat per step; Sol leads, delegates build to `executor_luna` (gpt-5.6-luna · max — role file exists and works despite the picker gap).
4. **Review (tiered).** Sol reviews every step (`/review`). **Opus joins** for user-facing / irreversible / real-people-data steps via `claude -p` read-only, auto-invoked; on failure print the brief as a copy-paste block. Never silently skipped.
5. **Ambiguity rule.** Executor hits design ambiguity → stop, ask Anthony ONE question, log it.
6. **Design workflow (rebuilt).** New UI: **2–3 visual directions → Anthony picks → clickable prototype → targets frozen into the plan**, during planning, Claude lane. Design artifacts are committed files (any runtime can implement). **Stitch demo first**, then Anthony decides keep-vs-archive (evidence: 10 Stitch calls ever; Figma/Canva zero).
7. **Docs slimmed.** Required: README (quick links) + `docs/HANDOFF.md` + plan with Build log. USER-MANUAL only for apps real people use; SETUP/CREATION on request.
8. **Limit routing.** Closing blocks read the AI Usage Dashboard's on-disk data and advise (downshift / switch lane / wait for reset — Heads Up pings resets). Anthony decides; mid-section work finishes first.
9. **Memory.** Repo files are truth: project-critical traps/rules migrate into each repo's `AGENTS.md`/HANDOFF; Claude memory keeps pointers + personal facts.
10. **Automations.** Stay Claude-run; every job audited, broken ones fixed or retired with approval.
11. **Git.** Direct-to-main stays; commits get real descriptions + provenance trailer (`Implemented-by: … · Reviewed-by: …`). Branches only for risky experiments.
12. **Storage.** Minimal local: everything durable in **git + Drive**, accessible anywhere. Local keeps only necessities (active working copies, regenerable caches — deleted not backed up, live DBs, Keychain, Signal). Existing copy→SHA-256→manifest→remove procedure. **No PHI anywhere**; sweep before anything gains a remote; real patient/claims data is flagged to Anthony, never auto-modified. Note: 110GB free — space is hygiene, not urgency.
13. **Security (from the sweep).** Fix all three credential exposures (keys → Keychain via the existing wrapper pattern; narrow Codex's 25 wholesale trust entries to actual project folders). **Keep** Desktop bypass-permissions/all-browser-actions as a documented, accepted trade.
14. **PHI.** NEW OPTIMUMEDICINE: **scrub first, then git** like everything else (Anthony's call, accepting the unprotected window — so this section runs early). Scrub = mock/redact where safe; anything resembling real patient/claims data → flagged, never auto-modified.
15. **Connectors.** Trim to what's used (browser, Supabase, Plaud, Drive, Gmail, Vercel, computer-use, sessions). Zero-use set removed (Figma, Canva, duplicate `claude_ai_*`, second Desktop Commander) — guided list, Anthony clicks.
16. **Hooks:** none (Claude-only, can't be universal); ADHD SessionStart hook deferred ("not yet"). **AGY:** backup runtime (sweep confirms near-dormant). **In-flight plans:** Anthony picks which migrate.

### Adopted from the ChatGPT report
Per-repo `AGENTS.md` canonical with repo `CLAUDE.md` = `@AGENTS.md`; roles-as-routing-policy; execution envelope (kickoff prompts: source-of-truth files, constraints, verify commands, required completion output); reviewer contract (don't edit; correctness→security→compatibility→tests→operability; structured findings; "passing tests are evidence, not proof"; no style nits); per-repo verify commands in AGENTS.md; provenance (Build log + commit trailer).

### Rejected as overkill (don't relitigate)
MLflow/trackers, OCI registries/signing, merge queues, PR-per-change, CI eval matrices, orchestration DB, worktree-per-agent, neutral orchestrator service. Also: `ultracode`/Workflow orchestration appears ~never in real usage (12 Workflow calls vs 538 Agent calls) — steps keeps recommending plain helper agents, full fan-out stays opt-in.

### Ground truth from the sweep (2026-08-10)

- **Broken now:** church-data-backup fails nightly (Firestore 403 on all four church projects — no church data backing up); academy-quiz-sync fails daily (source path gone; runs on Xcode Python 3.9); Watchman reports 2 false positives (docs-scout-weekly, ai-system-audit are actually healthy) alongside 2 true ones.
- **Credentials:** GEMINI_API_KEY plaintext in `~/.codex/config.toml` (exported to every Codex shell); Stitch key plaintext in `~/.gemini/config/mcp_config.json` AND in Desktop config argv; Codex Keychain wrapper (`stitch-mcp-keychain-wrapper.sh`) is the model fix.
- **PHI:** NEW OPTIMUMEDICINE 172M, no git/remote/backup, active. Legacy OptimuMedicine has a GitHub remote and PHI-adjacent files — include in sweep. Greathouse = one manifest file on Desktop only.
- **Waste:** ~7GB regenerable caches in Projects (~45%); Codex 1.2GB stale worktrees + 314MB logs sqlite; two Gemini skill trees (old `~/.gemini/skills` still exists); stale plists (`plaud-transcribe.plist.disabled`, song-ingest `.bak`); `config.toml.bak-2026-08-06` holds removed config; audit `latest.txt` stale; `~/Automation/heartbeats.jsonl` unrotated.
- **Git hygiene:** 4 projects parked on non-main branches (preaching, academy-quiz-app, wmc-academy-learning, personal-flow); docs-scout-archive 317 uncommitted; browser-shield 15; ~/Automation 8; the-room-teamtest-FWrJoB (no remote) + stray `node_modules` at Projects root.
- **Storage targets:** Desktop `Hymns to Share` 2.6G + diagnostics zip 205M + EVIDENCE BOOK 99M; `~/Documents/Codex` 1.4G; Drive mount healthy (~12G) but `Backups`/`Incoming`/`Project Outputs` folders empty; Aug 5 Drive backup leg failed (unmounted).
- **Healthy:** all skill symlinks intact across all four workspaces; generated policy files byte-current; Docs Scout daily+weekly green; master README's 54 links all resolve; Claude≈Codex activity (856 vs 768 sessions), AGY dormant.
- Skills usage: `steps` 66 · `anthony-mac-environment` 24 · `interview` 12 · project skills 5–10 · **zero:** 9 `stitch-*`, 7 `plaud-*`, shadcn-ui, react-vite-dashboard, remotion, design-md, enhance-prompt, taste-design, find-skills, make-images, docx-reports (cross-refs must be checked before archiving).

### Where rules live (answered)
**Instructions** = tiny always-loaded defaults (SHARED-INSTRUCTIONS + adapters → rendered). **Skills** = detailed procedures; `steps` is the pipeline's home. **Hooks** = none. **Per-repo AGENTS.md** = project truths all runtimes read.

## Sections

### Section 1 — urgent repairs: backups + credentials
Setup: frontier · high · Lane: **Codex (Anthony's choice, 2026-08-10)**
  Codex: gpt-5.6-sol · high, delegating build work to executor_luna (fallback: gpt-5.6-terra · high)
  Claude (if lane switches back): Opus 5 · high (fallback: Sonnet 5 · high)
Agents: none · Reviewer: yes (Section 13)

1. **Church data backup 403**: diagnose (service-account key/rules revoked?), restore nightly backups for all four church projects, verify one full successful run + restore-readability.
2. **Academy quiz sync**: fix or retire the missing-path job (with Anthony); move off Xcode Python if kept.
3. **Credentials → Keychain**: GEMINI_API_KEY out of config.toml (wrapper or env-from-Keychain); Stitch key out of Gemini config and Desktop argv using the existing wrapper pattern; verify all three runtimes still reach Stitch/Gemini.
4. **Codex trust list**: narrow to actual project folders; remove the deleted-scratchpad entry.
5. **Watchman false positives**: fix its docs-scout-weekly and ai-system-audit checks so green reads green.

### Section 2 — PHI scrub → git (NEW OPTIMUMEDICINE)
Setup: frontier · xhigh (fallback: frontier · high) · Lane: Claude
  Claude: Opus 5 · xhigh
Agents: none (PHI — no fan-out) · Reviewer: yes (Section 13)

1. Inventory the folder (172M: Company Documents, Management, Reference, Reports, SOP) without printing data contents.
2. Classify: safe as-is / scrubbable (mock/redact) / real patient-claims data → **flagged to Anthony, never auto-modified**.
3. Execute approved scrubs (mock-data standing rule); re-sweep until clean.
4. Then: git init, private GitHub repo, per-repo AGENTS.md, push. Include legacy OptimuMedicine in the sweep (it already has a remote). Note Greathouse pending items remain Anthony's (trash + logins).

### Section 3 — Stitch demo → design-tool decision (interactive, ~10 min of Anthony)
Setup: frontier · high · Lane: **Codex (Anthony's choice, 2026-08-10)**
  Codex: gpt-5.6-sol · high (fallback: gpt-5.6-terra · high)
  Claude (if lane switches back): Opus 5 · high (fallback: Sonnet 5 · high)
Agents: none · Reviewer: no

1. **Complete:** Generated a privacy-safe phone-first workout-pacing dashboard in Anthony's existing private Stitch project, then three reimagined variants: Start-first, Coach-led, and Split-focused. Screenshots and runtime-neutral HTML boards were shown to Anthony; no OptimuMedicine or other sensitive data was used.
2. **Verdict: `1K` (Anthony, 2026-08-10).** Keep Stitch lean and use **Start-first** as the chosen direction. Preserve the core design loop—Stitch MCP generation, design-system management, reference upload, and runtime-neutral export/handoff—while Section 8 maps the exact canonical skills/plugins and archives redundant wrappers or unused build helpers. This verdict feeds Sections 7–8.

### Section 4 — `skills/steps/SKILL.md`: lanes, pipeline, envelopes, limit advice
Setup: frontier · high (fallback: balanced · high) · Lane: **Codex (Anthony's choice, 2026-08-10)**
  Codex: gpt-5.6-sol · high (fallback: gpt-5.6-terra · high)
  Claude (if lane switches back): Opus 5 · high (fallback: Sonnet 5 · high)
Agents: none · Reviewer: yes (Section 13)

1. **Complete:** Added the **Lanes** section, adversarial Sol plan-review gate,
   author-for-Luna contract, one-question ambiguity stop, and logged lane switches.
2. **Complete:** Setup lines now carry `Lane:` and
   `Review: Sol | Sol + Opus`.
3. **Complete:** Added execution-envelope and read-only reviewer-contract shapes.
4. **Complete:** The closing block names lane + app and reads live usage advice
   from the AI Usage Dashboard. It promises reset pings only when enabled.
5. **Complete:** The Codex card specifies Sol → tuned `executor_luna`,
   `/review`, read-only Opus via `claude -p`, and explicit fallbacks.
6. **Complete:** Added the
   `Implemented-by: … · Reviewed-by: …` provenance trailer.

### Section 5 — policy files + per-repo contract + docs slimming
Setup: frontier · high (fallback: balanced · high) · Lane: Claude
  Claude: Opus 5 · high (fallback: Sonnet 5 · high)
Agents: none · Reviewer: yes (Section 13)

1. `SHARED-INSTRUCTIONS.md`: ≤6-line lanes block; slimmed docs rule; commit-trailer convention; updated storage boundary (decision 12).
2. `CODEX-ADAPTER.md`: Sol leads → executor_luna; `/review`; Opus via `claude -p` + fallback; read repo AGENTS.md on entry.
3. `CLAUDE-ADAPTER.md`: post-planning default handoff = Codex; Claude implements only when assigned; deferred-hook note; bypass-mode documented as accepted.
4. `AGY-ADAPTER.md`: backup-runtime line.
5. `project-lifecycle`: per-repo `AGENTS.md` canonical (orientation, plan+Build log paths, verify commands, traps) with `CLAUDE.md` = `@AGENTS.md`; slimmed docs.
6. Run `~/.claude/scripts/render-adapters.sh` + `audit-ai-system.sh`; fix the stale `audit-reports/latest.txt` pointer.

### Section 6 — Codex role files sanity pass
Setup: balanced · medium (fallback: frontier · high) · Lane: Claude
  Claude: Sonnet 5 · medium (fallback: Opus 5 · high)
Agents: none · Reviewer: covered by Section 13

1. Align `planner_sol`/`executor_luna` prompts with Lane/Review fields + envelope completion output; keep `reviewer_terra`; don't change the audited default model.
2. Housekeeping: review `config.toml.bak-2026-08-06` for anything valuable then archive it; delete the orphaned `.tmp` state file; note `logs_2.sqlite` (314MB) and stale worktrees (1.2GB) for Section 12's cleanup list.

### Section 7 — design workflow rebuild
Setup: frontier · high · Lane: **Codex (Anthony's choice, 2026-08-10)**
  Codex: gpt-5.6-sol · high (fallback: gpt-5.6-terra · high)
  Claude (if lane switches back): Opus 5 · high (fallback: Sonnet 5 · high)
Agents: none · Reviewer: yes (Section 13)

1. Rewrite `build-polished-apps` (or lean successor) around: interview → 2–3 directions (tool per Section 3 verdict) → pick → clickable prototype → freeze into plan → sections reference the frozen prototype. Keep his production fidelity/accessibility/function/performance gates.
2. Runtime-agnostic: design artifacts are committed files; executors never invent design. Note the skill is a symlink into `app-design-system` — keep that arrangement or inline it, whichever the audit favors.

### Section 8 — skills + plugins + connectors audit: verdicts (Anthony approves)
Setup: frontier · high (fallback: balanced · high) · Lane: **Codex (Anthony's choice, 2026-08-10)** · Review: Sol
  Codex: gpt-5.6-sol · high (fallback: gpt-5.6-terra · high)
  Claude (only if Anthony later switches): Opus 5 · high (fallback: Sonnet 5 · high)
  Antigravity (only if Anthony later switches): gemini-3.1-pro-high · high (fallback: gemini-3.6-flash-high · high)
Agents: `explorer` for read-only cross-reference mapping; Sol owns the verdict table and makes no removals

1. Inventory: 41 skills + 13 Claude plugins + 16 Codex plugins + Gemini skill trees + MCP servers/connectors across all four configs (roster in the sweep).
2. Evidence: invocation counts (have), cross-references, Codex/AGY-side usage, last-modified.
3. Classify keep / refine / merge / archive; plugins → uninstall list; **connector trim list** (decision 15) with exact claude.ai settings links for the ~5 min of clicking.
4. Archive never delete: `~/.claude/skills-archive/` in the claude-skills repo; symlinks removed. Also: delete the old `~/.gemini/skills` tree (keep `config/skills`); clear the two stale plugin temp clones.
5. Anthony approves every archive/uninstall/removal before Section 9 acts.

### Section 9 — skills refinement + universalization
Setup: frontier · high (fallback: balanced · high) · Lane: **Codex (Anthony's choice, 2026-08-10)** · Review: Sol
  Codex: gpt-5.6-sol · high (fallback: gpt-5.6-terra · high)
  Claude (only if Anthony later switches): Opus 5 · high (fallback: Sonnet 5 · high)
  Antigravity (only if Anthony later switches): gemini-3.1-pro-high · high (fallback: gemini-3.6-flash-high · high)
Agents: tuned `executor_luna` for bounded production edits; `explorer` may map references read-only; Sol remains the one-writer controller

1. Execute approved verdicts. Refine keepers by usage priority: dedupe (one home per rule), fix stale facts (e.g. Docs Scout "degraded" claims — it's green now), make runtime-agnostic.
2. Verify symlinks (never copies) across all four workspaces; update `skills-created` memory + claude-skills README.

### Section 10 — memory audit + migration to repo files
Setup: frontier · xhigh (fallback: frontier · high) · Lane: **Codex (Anthony's choice, 2026-08-10)** · Review: Sol + Opus
  Codex: gpt-5.6-sol · xhigh (fallback: gpt-5.6-sol · high)
  Claude (only if Anthony later switches): Opus 5 · xhigh (fallback: Opus 5 · high)
  Antigravity (only if Anthony later switches): gemini-3.1-pro-high · high (fallback: gemini-3.6-flash-high · high)
Agents: none — personal memory and PHI boundaries stay in the main context; Opus review is read-only and invoked from Codex

1. Read every memory file; classify project-critical vs personal recall.
2. Project-critical facts → that repo's `AGENTS.md`/HANDOFF; memory becomes pointers; PHI-boundary memories migrate only into local-only project docs. Update `MEMORY.md`.

### Section 11 — automations audit + roster
Setup: frontier · high (fallback: balanced · high) · Lane: **Codex (Anthony's choice, 2026-08-10)** · Review: Sol
  Codex: gpt-5.6-sol · high (fallback: gpt-5.6-terra · high)
  Claude (only if Anthony later switches): Opus 5 · high (fallback: Sonnet 5 · high)
  Antigravity (only if Anthony later switches): gemini-3.1-pro-high · high (fallback: gemini-3.6-flash-high · high)
Agents: none — live automation diagnosis and edits stay with one controller

1. Full roster documented in `~/Projects/docs/AUTOMATIONS.md` (33 loaded jobs + 8 daemons — sweep has the table): schedule, script, health, links.
2. Remaining fixes beyond Section 1: rotate/reset the song-ingest stale launchd log; remove stale plists (`plaud-transcribe.plist.disabled`, song-ingest `.bak`); add rotation for `heartbeats.jsonl`; make the Drive backup leg resilient to an unmounted Drive (retry/alert instead of silent fail).
3. Retire-or-fix decisions to Anthony where a job's purpose is unclear.

### Section 12 — storage overhaul: minimal local, git + Drive
Setup: frontier · xhigh (fallback: frontier · high) · Lane: **Codex (Anthony's choice, 2026-08-10)** · Review: Sol + Opus
  Codex: gpt-5.6-sol · xhigh (fallback: gpt-5.6-sol · high)
  Claude (only if Anthony later switches): Opus 5 · xhigh (fallback: Opus 5 · high)
  Antigravity (only if Anthony later switches): gemini-3.1-pro-high · high (fallback: gemini-3.6-flash-high · high)
Agents: `explorer` for the read-only inventory; Sol alone applies Anthony-approved moves, deletes, branch changes, and pushes; Opus review is read-only

1. Close the git gap: every clean owned project has a private remote and pushes current (docs-scout-archive's 317 uncommitted + browser-shield's 15 + Automation's 8 → commit or discard with approval; delete the-room-teamtest leftover + stray node_modules with approval).
2. Branch hygiene: merge-or-close the 4 parked non-main branches with Anthony.
3. Move to Drive (copy → SHA-256 → manifest → remove local): Desktop `Hymns to Share` 2.6G, diagnostics zip, EVIDENCE BOOK, `~/Documents/Codex` 1.4G triage, finished artifacts; populate the empty `Backups`/`Project Outputs` Drive folders per STORAGE-PATHS.
4. Delete regenerable caches (~7GB + Codex worktrees 1.2GB + logs sqlite) — approved list first. Report space reclaimed and what stays local with reasons.
5. Update `STORAGE-PATHS.json` / READMEs' Storage links.

### Section 13 — verify, independent review, back up
Setup: frontier · high (fallback: balanced · high) · Lane: **Codex (Anthony's choice, 2026-08-10)** · Review: Sol + Opus
  Codex: gpt-5.6-sol · high (fallback: gpt-5.6-terra · high)
  Claude (only if Anthony later switches): Opus 5 · high (fallback: Sonnet 5 · high)
  Antigravity (only if Anthony later switches): gemini-3.1-pro-high · high (fallback: gemini-3.6-flash-high · high)
Agents: fresh read-only `reviewer_terra` plus read-only Opus; rubric: cross-file consistency, no contradictions, generated files match sources, lane mechanics both directions, no orphaned references to archived skills/moved memories/moved files, credential fixes hold — no plaintext keys anywhere within Anthony's approved acceptance boundary

1. Live checks: `codex exec` round-trip; `claude -p` one-liner; symlink integrity; regenerated `AGENTS.md`/`GEMINI.md`; church backup green for 2 consecutive nights; Watchman has zero false positives under Anthony's approved acceptance meaning (genuine owner-project findings may remain); spot SHA-256 on moved files; grep active configs for plaintext keys → none; classify protected local history separately without exposing values.
2. Independent reviewer over the full diff; Codex read-back (Sol reads regenerated AGENTS.md + steps skill, confirms role).
3. Commit + push via `~/.claude/backup.sh` (never settings.local.json).

### Section 14 — in-flight plan migration (Anthony chooses)
Setup: balanced · medium (fallback: frontier · high) · Lane: **Codex (Anthony's choice, 2026-08-10)** · Review: Sol
  Codex: gpt-5.6-terra · medium (fallback: gpt-5.6-sol · high)
  Claude (only if Anthony later switches): Sonnet 5 · medium (fallback: Opus 5 · high)
  Antigravity (only if Anthony later switches): gemini-3.6-flash-high · medium (fallback: gemini-3.1-pro-high · high)
Agents: none — listing and re-annotating the plans is bounded, mechanical work

1. List open plans with unfinished sections (FINISH-LINE.md + Build logs + the 71 plan files' recency).
2. Anthony picks which switch to the Codex lane; re-annotate remaining sections; per-repo AGENTS.md added to migrated projects. Unchosen finish as-is.

## Build log

- **2026-08-10 — Planning complete.** Plan approved after two interview rounds + a 3-agent environment sweep. Mode: Steps. Anthony assigned **Section 1 to the Codex lane** (first live use of the lane mechanic — the very pipeline this plan builds). Not started yet; kickoff prompt handed to Anthony for Codex.
- **2026-08-10 — Section 1 complete.** Codex lane led by Sol; implementation delegated to `executor_luna`. Church LaunchAgent exited 0 with 7/7 sources; all 75 backup files decrypted/readable and seven newest local/offsite pairs were byte-identical. Academy’s canonical Drive/Python 3.13/account-scoped Keychain repair shipped; the exact legacy Vercel Production artifact is Ready after Anthony-approved encrypted `GEMINI_API_KEY` transfer, with the Next.js preset restored; starter backfill was deliberately deferred because separate lesson→Gemini approval was not granted. Plaintext Gemini/Stitch was removed from active configs, wrappers/runtime checks passed, Codex trust is exactly five roots, and Watchman passed 35/35 plus one real run; its follow-up dry-run had none of the Section 1 false positives (only unrelated local services/dirty repos). Commits pushed: church `2316b7b` on `main`, Academy `a739719` on existing `codex/academy-quiz-next-redesign` (not main/production), Watchman `e9862d7` on `main`, app-design-system `ad86cf5` on `main`. Section 1 stops here before Section 2.
- **2026-08-10 — Section 2 complete.** Anthony switched this section from its planned Claude lane to Codex by direct kickoff; Sol executed solo because PHI prohibited fan-out. NEW OPTIMUMEDICINE was inventoried locally without copying patient/claim values: real-data candidates (three populated current-report workbooks, the operational `.xlsb`, one populated received master workbook, its derived phone-payments CSV, and one ignored legacy sample export) were flagged in the ignored local register and never modified. A fail-closed allow-list now exposes only 329 reviewed files: root guidance, Reports Project docs/scripts/previously verified PHI-free mock and reserved-2031 synthetic output, and the team-facing SOP library; company, management, raw reference, real-report, SOP Manager/working, and audit areas remain ignored. The real-name cross-check compared 382 source patient-name values against the Git-visible surface and found zero matches; the privacy gate passed, 11 Python files parsed, 36 local Markdown links resolved, all 92 Power Query sources remained present, and the legacy repo’s existing allow-list/empty recoupment template were confirmed unchanged. Anthony explicitly approved the 329-file payload after the external-push risk gate. Private repo `lovelaceaml-hub/new-optimumedicine` reports private and local `HEAD`, `origin/main`, and remote `main` all equal `50fa266`; master projects index commit `5819496` is pushed. Greathouse trash/login items remain Anthony’s, unchanged. Setup-line deviation: planned Opus 5 · xhigh / Claude lane; actual gpt-5.6-sol / Codex lane, which was appropriate but required a fresh explicit approval at push time. Independent cross-system review remains required in Section 13. Section 2 stops here before Section 3.
- **2026-08-10 — Section 3 lane selected.** Anthony corrected the handoff: he is continuing in Codex, not Claude. Section 3 is now assigned to the Codex lane with gpt-5.6-sol · high (fallback gpt-5.6-terra · high). Not started; this is a routing correction only.
- **2026-08-10 — Section 3 complete.** Codex lane, gpt-5.6-sol · high, no agents and no reviewer. Using Stitch's Codex-accessible MCP, the demo reused Anthony's private, privacy-safe **The Pacing Project** design system and generated one mobile workout-pacing dashboard plus three materially different variants: Start-first (`ab104f1c18ae4bc7823d5cc632260571`), Coach-led (`1bd3e60be2e94fc38c72627cd35be770`), and Split-focused (`97c1af890ab54543ac30ea8452cbb707`). Screenshots and runtime-neutral HTML boards were downloaded and verified as readable; no OptimuMedicine or other sensitive data was used. Anthony chose **`1K`**: keep Stitch lean and carry **Start-first** into the rebuilt design workflow. Sections 7–8 should retain the core design loop (generation, design-system management, reference upload, and runtime-neutral export/handoff) and decide the exact canonical skill/plugin roster while archiving duplicate wrappers and unused build helpers. Section 3 stops here before Section 4.

- **2026-08-10 — Section 4 complete.** Anthony explicitly switched this
  section from its planned Claude lane to Codex at the section boundary.
  Actual setup was gpt-5.6-sol · high, agents none; independent cross-system
  review remains deferred to Section 13 exactly as planned. The canonical
  `/Users/anthony/.claude/skills/steps/SKILL.md` now defines lane ownership,
  logged boundary switches, the Claude→Sol adversarial planning gate,
  Luna-ready sections, and one-question ambiguity stops. It adds
  `Lane:`/`Review:` setup fields, execution-envelope and reviewer-contract
  templates, app-aware closing blocks, live continue/downshift/switch/wait
  advice, Sol→`executor_luna`, `/review`, read-only `claude -p` review,
  no-silent-skip fallbacks, and the provenance trailer. Live configuration
  contradicted the plan's reset-ping assumption:
  `notifications.notifyOnReset` is false by Anthony's August 10 choice, so
  the skill conditionally promises Heads Up only when enabled and otherwise
  prints the reset time. Verification passed strict YAML parsing, balanced
  Markdown fences, required-marker assertions, `git diff --check`, complete
  single-file diff inspection, and live CLI help checks for the documented
  Codex/Claude flags. Private backup commit `24b8bcb` is pushed to
  `lovelaceaml-hub/claude-skills`; local `main` and `origin/main` match.
  Section 4 stops here before Section 5.
- **2026-08-10 — Section 5 lane selected.** Anthony launched this section in
  Codex, explicitly switching it from the planned Claude lane at the section
  boundary. Actual setup is gpt-5.6-sol · high (fallback:
  gpt-5.6-terra · high), agents none; independent cross-system review remains
  deferred to Section 13. This entry records routing only; implementation has
  not started.
- **2026-08-10 — Section 5 complete.** Codex lane, gpt-5.6-sol · high,
  agents none; independent cross-system review remains deferred to Section 13
  exactly as planned. The shared policy now has a five-line lanes block,
  Codex-default/Claude-assigned/Antigravity-backup routing, logged
  section-boundary switches, the slim README + HANDOFF + plan/Build-log docs
  contract, provenance trailers, and the Git + Drive minimal-local storage
  boundary. The Codex adapter now reads repo `AGENTS.md` on entry, routes Sol
  to tuned `executor_luna` with reported Terra fallback, uses native
  `/review`, and defines read-only Opus plus its copy-paste fallback. The
  Claude adapter defaults post-planning implementation to Codex, limits Claude
  builds to assigned sections, preserves the deferred ADHD hook, and documents
  Anthony's accepted Desktop bypass/all-browser-actions trade separately from
  Claude Code Auto mode. The Antigravity adapter marks it as backup. The
  `project-lifecycle` skill now makes top-level `AGENTS.md` canonical,
  `CLAUDE.md` exactly `@AGENTS.md`, and requires orientation, the exact plan
  and Build log, verification commands, and project traps. Adapter rendering,
  generated-file checks, strict skill YAML parsing, shell syntax, diff checks,
  required-marker assertions, the complete diff inspection, and the audit
  fixture suite all passed. The fixture's stale broad Projects trust entry was
  aligned to the five approved roots; the live broad root that reappeared was
  removed, and the trust check now passes. The stale local
  `audit-reports/latest.txt` was refreshed at 17:45 PDT. Every Section 5 audit
  assertion passes; the full system audit has one protected, unrelated failure:
  the projects-index contains Anthony's pre-existing uncommitted
  `docs/SPEC-united-prayers-zoom.md`, which this section preserved and did not
  commit. Private backup commits `e68b7b7` (`claude-skills`) and `0b6adc2`
  (`claude-config`) are pushed on `main`; each local `HEAD` matches
  `origin/main`. Section 5 stops here before Section 6.
- **2026-08-10 — Section 6 lane selected.** Anthony chose to stay in Codex at
  the section boundary instead of using the planned Claude lane. Section 6 is
  assigned to gpt-5.6-terra · medium (fallback: gpt-5.6-sol · high), agents
  none; independent review remains deferred to Section 13. Not started; this
  entry records routing only.
- **2026-08-10 — Section 6 complete.** Codex lane, gpt-5.6-terra · medium,
  agents none; independent review remains deferred to Section 13 exactly as
  planned. The live and versioned copies of `planner_sol` and `executor_luna`
  now require explicit `Lane:` and `Review:` fields, a complete execution
  envelope, the preceding-section Build-log gate, the one-question ambiguity
  stop, and completion output covering Build-log facts, verification, review,
  commit/push, limitations, and handoff. `reviewer_terra.toml` was preserved.
  The audited role pins remain Sol/max, Luna/max, and Terra/high; the
  picker-managed live default was not changed. The old Codex configuration
  backup was reduced to the safe historical inventory at
  `config/codex-config-backup-2026-08-06-archive.md` for Section 8, then its
  plaintext-bearing original was removed. The exact orphaned state temp file
  was removed. Section 12 must clean up `~/.codex/logs_2.sqlite` (299 MB) and
  three stale `~/.codex/worktrees` directories (1.2 GB); neither was touched.
  TOML parsing and complete-diff inspection passed. The full
  `audit-ai-system.sh` run passed every Section 6 role/configuration check;
  before commit it also reported the expected dirty claude-config tree plus
  two protected unrelated items: the broad Projects trust entry that regressed
  after Section 5 and the pre-existing dirty projects-index document. Those
  are recorded for their owning sections and were not changed here. Private
  backup commits `6d6605d` (claude-config) and `943c667` (codex-workflow) are
  pushed on `main`; both local heads match `origin/main`. Section 6 stops here
  before Section 7.
- **2026-08-10 — Section 7 lane selected.** Anthony chose Codex at the
  section boundary instead of the planned Claude lane. Section 7 is assigned
  to gpt-5.6-sol · high (fallback: gpt-5.6-terra · high), agents none;
  independent review remains deferred to Section 13. Not started; this entry
  records routing only.
- **2026-08-10 — Section 7 complete.** Codex lane, gpt-5.6-sol · high,
  agents none; independent cross-system review remains deferred to Section 13
  exactly as directed. The canonical `build-polished-apps` workflow now runs
  during planning as interview → two or three privacy-safe Stitch directions
  → Anthony's explicit choice → one complete clickable phone/desktop prototype
  → committed runtime-neutral handoff → frozen plan targets. Each future UI
  plan must record a stable target ID, `DESIGN.md`, direction/prototype files,
  fidelity manifest and reference commit, deterministic fixture, states,
  viewports, and allowed deviations; every UI implementation section must cite
  those targets. Executors across Codex, Claude, and Antigravity may not invent
  or silently simplify design, and material ambiguity stops for one Anthony
  question plus a Build-log entry. The fail-closed design contract is now
  version 2: it accepts exactly two or three committed and unchanged direction
  artifact sets, requires Anthony's dated selection, and mechanically proves
  only the selected runtime-neutral prototype, four-or-more journey moments,
  important states, and approved motion. Fidelity, WCAG 2.2 AA, keyboard,
  function, production performance/load, human-craft, and first-time usability
  gates remain intact. The existing symlink arrangement was preserved across
  Claude, Codex, the Projects workspace, and Antigravity; the repository also
  gained its canonical `AGENTS.md`/`CLAUDE.md` contract and `docs/HANDOFF.md`.
  Verification passed 22 system/contract checks, 20 desktop/mobile Playwright
  checks, `git diff --check`, complete-diff inspection, private-remote/default-
  branch confirmation, and four-way symlink checks. The first sandboxed suite
  attempt could not bind its localhost fixtures (`EPERM`); the identical suite
  passed with approved local-test permissions. Private backup commit `eaf1aa4`
  (`app-design-system`) is pushed on `main`; local and remote heads match.
  The planned frontier/high setup was appropriate. Section 7 stops here before
  Section 8.
- **2026-08-10 — Sections 8–14 assigned to Codex desktop.** Anthony chose the
  Codex lane for every remaining section and asked that model and effort be
  recommended from the actual risk of each task rather than fixed globally.
  Sections 8, 9, 11, and 13 use gpt-5.6-sol · high for broad audits, live
  system changes, and verification; Sections 10 and 12 use
  gpt-5.6-sol · xhigh because personal/PHI boundaries and destructive storage
  operations need more pre-edit reasoning; Section 14 uses
  gpt-5.6-terra · medium because it is bounded plan inventory and annotation.
  Each section records its own fallback. Codex remains the implementation lane
  even where the existing safety contract calls a read-only Opus review from
  inside the Codex-led section. Section 8 is next and has not started.
- **2026-08-10 — Section 8 verdict audit complete; Anthony approval pending.**
  The Section 7 gate passed first: private backup commit `eaf1aa4` is pushed on
  `app-design-system` `main`, and local `HEAD` matched `origin/main`. Section 8
  used the Codex lane with gpt-5.6-sol · high, one read-only `explorer` for
  cross-reference mapping, and a fresh read-only Sol review. The approval
  document at
  `docs/SECTION-8-SKILLS-PLUGINS-CONNECTORS-VERDICTS-2026-08-10.md` records
  verdicts for all 41 canonical custom skills, all 12 installed Claude plugins
  (10 enabled), all 15 configured Codex plugin bundles plus 10 remote bundles,
  the Claude.ai connector set, and each local runtime MCP profile. Its four
  approval bundles cover custom-skill merges/archives, plugin uninstalls,
  connector/MCP normalization, and legacy Gemini/temp-cache cleanup. Sol's
  review found six material audit issues across three passes—runtime-profile
  ambiguity, incomplete rollback detail, insufficient reproducibility,
  installed-versus-enabled plugin ambiguity, omitted project-scoped MCPs, and
  non-literal connector names—and all six were corrected; the final re-review
  reported no material findings. `git diff --check`, complete 41-skill coverage,
  README-link presence, staged-scope inspection, and local/remote repository
  checks passed. Private backup commit `cf9141d` (`claude-config`) is pushed on
  `main`; local `HEAD` matches `origin/main`. The planned frontier/high setup
  was appropriate. No skill was archived, no plugin was uninstalled, no
  connector/MCP was removed, no credential was exposed, and no Section 9 work
  began. Section 8 remains at its explicit Anthony-approval gate; Section 9 is
  blocked until Anthony approves Bundles A–D or supplies edits.
- **2026-08-10 — Section 8 approved and complete.** Anthony replied `1` and
  approved Bundles A–D exactly as recommended in the Section 8 verdict
  document. This approval authorizes Section 9 to execute the named skill
  merges/archives, plugin uninstalls, connector/MCP normalization, and narrow
  duplicate-tree/temp-clone cleanup with the documented preservation and
  rollback conditions. Recording approval changed documentation only: no
  archive, uninstall, connector or profile edit, deletion, credential action,
  or Section 9 implementation occurred in this task. Approval record commit
  `df205e7` (`claude-config`) is pushed on `main`; local `HEAD` matches
  `origin/main`. Section 9 is now the next section and must begin in a fresh
  task.
- **2026-08-10 — Section 9 partial implementation; completion gate remains open.**
  The Section 8 gate passed before edits: `claude-config` local and remote heads
  both matched approved commit `df205e7`. The Codex lane used gpt-5.6-sol · high,
  a read-only `explorer` for reference mapping, tuned `executor_luna` for bounded
  production edits, and an independent read-only Sol review. Bundles A, C, and D
  are locally implemented: 30 active shared skills and 11 versioned archived
  skills; identical healthy symlink rosters in all four discovery roots; current
  local MCP profiles; and the approved duplicate Gemini tree plus two temp clones
  moved into recoverable Trash. Bundle B is incomplete. Six Claude plugins are
  removed with data preserved, three approved Stitch removals remain blocked on
  fresh shared-project-scope approval. The six removed Claude plugins and six
  removed configured Codex bundles have now each passed the verdict's one-item-
  at-a-time reinstall proof and were returned to the approved removed state with
  rollback caches retained. Figma and Outlook Email are uninstalled but their
  active caches are absent; the remote-app surface cannot reinstall them through
  the local CLI marketplace, so both need explicit temporary install/rollback
  repair, with Figma requiring fresh third-party-install approval. Anthony must still
  disconnect the five approved Claude.ai connectors at the documented settings
  page. Fresh Claude, Codex, and Antigravity skill-discovery checks passed;
  `app-design-system` system suites and 20/20 UI checks passed; the audit passed
  Section 9 skill-link and generated-policy checks while still reporting the
  protected pre-existing Codex trust-list regression, pre-commit dirty trees,
  the unrelated Projects-index change, and sandbox privacy warnings. The first
  Sol review found five accepted issues: incomplete safeguard migration, broken
  retained Stitch cross-links, incomplete rollback proof, provisional handoff
  text, and an accidental verification plan. Reusable safeguards now live in
  `project-lifecycle`, retained Stitch references resolve to the active portable
  core, locally reinstallable plugin proofs pass, this partial entry and the
  result document correct the handoff, and
  the accidental plan was moved to recoverable Trash. No Section 9 commit or
  push has occurred, Section 9 is not complete, and Section 10 has not begun.
  A focused Sol re-review then found one residual P2: the portable Stitch
  design-system skill referenced a metadata example absent from its local copy.
  The exact file was restored byte-for-byte from both preserved Stitch Design
  1.0.0 caches, the uploader documentation now links the real sibling skill and
  script, path/hash/diff checks pass, and final narrow Sol validation reported
  `P2 closed.` All locally actionable review findings are now closed; only the
  three explicit Anthony gates above remain before final staging and backup.
- **2026-08-10 — Section 9 closeout advanced; one confirmation remains.**
  Anthony explicitly approved removal of the three project-shared Claude Stitch
  registrations. Claude's CLI could not uninstall its own project-scope records,
  so the controller removed only the three exact enabled-plugin keys and the
  three isolated registry records; `claude plugin list --json` now excludes them,
  while all three versioned 1.0.0 cache trees remain intact. Figma was temporarily
  reinstalled at exact version 2.0.17, copied to the stable Section 9 Codex backup,
  verified byte-identical, and officially uninstalled. Codex later pruned the
  volatile inactive cache, so the stable backup is the authoritative rollback
  source. Anthony explicitly chose to skip Outlook Email rollback proof;
  it remains uninstalled. All four discovery roots expose the same 30 canonical
  symlinks with zero broken links, and fresh Codex and Antigravity sessions see
  the six portable Stitch skills with no configured/archive duplicates. The
  private backup commits pushed so far are `4de9799` (claude-skills), `ab3841b`
  (app-design-system), `f9c152e` (personal-flow), `ed26f1b` (plaud-workflow),
  `04bd9b8` (docs-scout), and isolated non-deploy branch commit `0528ddd`
  (preaching historical reference). The dirty live Preaching worktree and its six
  unrelated unpushed commits were not touched or pushed. The earlier numbered
  connector response was not accepted as explicit enough for the durable
  completion record, so Section 9 remains open only for Anthony to confirm in
  plain language that the five approved Claude.ai connectors were disconnected.
  Section 10 has not begun.
- **2026-08-10 — Section 9 final Sol state-review corrections applied.** A fresh
  Antigravity verification launch had regenerated the legacy 26-directory skill
  tree and re-added `notebooks`, `visualization`, and `data-agent-kit` to the CLI
  MCP profile. Sol caught both regressions. The regenerated directories were
  verified byte-identical to the corresponding active vendor directories and
  moved recoverably to the Section 9 Trash folder under
  `gemini-legacy-skills-runtime-recreated`; the CLI MCP roster is again exactly
  `context`, `plaud`, and `stitch`. Antigravity was not relaunched afterward.
  Sol also caught stale wording about Figma's volatile active cache; the stable
  exact-version backup is now documented as the authoritative rollback path.
  Sol's focused re-review closed all three findings. Private `claude-config`
  commit `001e346` is pushed on `main`, and local `HEAD` matches `origin/main`.
  The post-push audit passes every Section 9 skill, policy, private-repository,
  and clean-tree check. Its only two failures are the protected pre-existing
  Codex trust-list drift and Anthony's unrelated Projects-index edit. No Section
  10 work began.
- **2026-08-10 — Section 9 approved complete.** Anthony clarified the final
  Claude.ai connector choice: Figma and Canva are connected and retained;
  Outlook Email, Google Calendar, and Remote Desktop Commander are disconnected.
  This revises only the connector keep set and supersedes the earlier proposed
  removal of Figma and Canva. All Bundles A–D are complete with Anthony's explicit
  Outlook Email rollback-proof exception. Final private `claude-config` record
  commit `3642260` is pushed on `main`; local `HEAD` matches `origin/main`. The
  four discovery roots remain healthy, all Sol findings are closed, rollback and
  archive paths are preserved, no credential was exposed, and Section 10 has not
  begun.
- **2026-08-10 — Section 10 implementation complete; review gate open.** Section
  9 gate commit `3642260` matched private `origin/main` before work. The Codex
  lane continued on the plan's `gpt-5.6-sol` · high fallback because the active
  task could not raise itself to xhigh. No subagents were used: all 56 live
  memory files were read and classified in the main context. With Anthony's
  explicit no-rollback approval, 54 files were reduced to 47 validated pointer
  files plus seven slim indexes; obsolete credential-shaped, financial,
  authentication, meeting-access, and PHI-boundary history was not archived.
  `greathouse-phi-remediation.md` remains local-only pending Anthony's choice of
  a protected records owner, and `lv-preaching-location-data.md` remains as
  non-secret dataset provenance. Total active memory text fell from about 160 KB
  to 28 KB. Shared policy now prevents unannounced takeover of Anthony's live
  mouse, keyboard, or focus, and both generated adapters were rendered. Result:
  `/Users/anthony/.claude/docs/SECTION-10-MEMORY-AUDIT-RESULT-2026-08-10.md`.
  Sol + read-only Opus review, final audit, commit, and push remain. Section 11
  has not begun.
- **2026-08-10 — Section 10 review findings corrected.** Native Sol first found
  no regression. Read-only Opus found five accepted documentation and schema
  issues: destination-validation evidence, pointer metadata type, the stale
  no-bulk-purge decision, stale verification status, and a PHI-adjacent proper
  name in the Git-backed result. All were corrected. Focused Sol re-review then
  found two remaining record conflicts: the protected pre-existing memory
  cleanup archive was not disclosed, and the general `/Users/anthony` scope was
  still marked pending. The result now records that local Git-excluded archive
  as an unchanged pre-Section-10 exception, and decision row 3.2c records the
  retained pointer-only outcome. Validation reconciles 56 files to 47 reference
  pointers, seven indexes, and two substantive local memories; all 78 absolute
  references resolve, generated adapters match, and the credential-shaped-value
  scan is clear. Final Sol closure, audit, commit, and push remain. Section 11
  has not begun.
- **2026-08-10 — Section 10 complete.** Focused Sol closure returned `Both P2
  findings closed.` Versioned implementation commit `f5fa518` and completion
  record commit `732e420` are pushed to private `claude-config` `main`; local
  `HEAD` matches `origin/main`. The final validator reports exactly 56 memory
  files: 47 pointer references, seven indexes, and two substantive local-only
  records, with all 78 absolute references resolving. The credential-shaped-
  value scan is clear, generated Codex and Antigravity adapters match their
  sources, and the post-push audit has zero warnings. Its only two failures are
  the protected pre-existing Codex trust-list drift and Anthony's unrelated
  Projects-index edit. No transcript was changed, the earlier local recovery
  archive remains protected and Git-excluded, and Section 11 has not begun.
- **2026-08-10 — Section 11 complete.** The Section 10 gate passed before work:
  private `claude-config` commit `732e420` was pushed and local `HEAD` matched
  `origin/main`. The Codex lane used gpt-5.6-sol · high with native Sol review.
  The live roster at `/Users/anthony/Projects/docs/AUTOMATIONS.md` records 34
  LaunchAgent registration files (32 loaded plus two empty dormant Google
  Keystone stubs), nine resident apps/services, and the observed Claude, Codex,
  and Antigravity task state. Browser Shield's during-audit installation
  superseded the plan's older 33-plus-eight count. Two stale LaunchAgent files
  and the obsolete song-ingest launchd log were moved intact to the protected
  Section 11 recovery folder; the normal scheduler recreated the reset log and
  song ingest remained healthy. Watchman now rotates the heartbeat ledger above
  1 MB, carries every job's newest state forward, retains five archives outside
  Git, and distinguishes Browser Shield from Video Transcriber across their
  shared fallback ports. Church Data Backup now retries an unavailable Drive,
  fails loudly, preserves local encrypted files, pauses rotation, and catches up
  every retained `.enc` file atomically with SHA-256 verification. Final tests
  passed 42/42 for Watchman and 9/9 for Church Data Backup; the real backup dry
  run passed all seven configured sources, the real Watchman dry run had no
  service failures, and the encrypted Drive closeout matched 75/75 files in one
  attempt. Sol found five material issues across review passes; all were fixed
  with regression coverage, including relocating the first private heartbeat
  archive byte-for-byte outside every Git repository. Private commits
  `38978ea` (`watchman`), `2ebd5dc` (`church-data-backup`), `04e0818`
  (`projects-index`), and `f0b95c0` (`claude-config`) are pushed on `main`;
  local heads match their remotes. The unrelated Projects spec and Automation
  repository work reserved for Section 12 were preserved and excluded. The two
  empty Google stubs and superseded Claude `plaud-auto-pull` definition remain
  pending Anthony's optional retire-or-keep decisions. No credential or
  plaintext backup was exposed. Section 12 has not begun.
- **2026-08-10 — Section 11 optional retirements executed.** Anthony chose the
  recommended retirements after closeout. Both empty, unloaded Google Keystone
  stubs were moved from `Library/LaunchAgents`, and the superseded Claude
  `plaud-auto-pull` definition was moved from `scheduled-tasks`, into the
  recoverable Section 11 `retired/` archive. Hashes and source-absence checks
  passed; Personal Plaud's active workflow and Claude `daily-brief` were not
  changed. The live roster and Section 11 result now reflect the final state.
  Roster commit `0c1aedc` and claude-config commits `4275f55` and `b84cb3d`
  are pushed on `main`, with local heads matching their remotes. No Section 12
  action began.
- **2026-08-10 — Section 12 inventory started.** The Section 11 gate passed at
  `claude-config` `b84cb3d`, pushed and matching `origin/main`. Codex stayed in
  the approved lane and ran a read-only sweep with an `explorer`; no files were
  moved, deleted, staged, committed, or pushed. Current evidence: `docs-scout-archive`
  has 317 dirty entries (269 tracked edits and 48 untracked) on `main`;
  `browser-shield` is now clean, superseding the plan's historical 15-entry
  note; `/Users/anthony/Automation` has eight dirty entries; and the leftover
  `/Users/anthony/Projects/the-room-teamtest-FWrJoB` has no remote and one
  untracked `.DS_Store`. The four parked project branches are `preaching`
  (`codex/lv-zion-auth-doc-reconciliation`, ahead 10, dirty),
  `academy-quiz-app` (`codex/academy-quiz-next-redesign`, ahead 8),
  `wmc-academy-learning` (`codex/lawlessness-hell-powerpoint`, ahead 1), and
  `personal-flow` (`phase/4-command-mode`, ahead 12); no branch action occurred.
  Durable candidates were measured without reading contents: Hymns to Share
  2,739,798,635 bytes across 752 audio files; Google Drive Diagnostics zip
  214,487,351 bytes; EVIDENCE BOOK PDF 103,482,158 bytes; and mixed
  `/Users/anthony/Documents/Codex` session/archive data 1,368,607,526 bytes
  across 41,703 files. Drive's managed root is healthy, but `Backups`,
  `Incoming`, and `Project Outputs` have no user files or per-item mappings.
  Regenerable metadata includes the 1.2G Codex worktree tree, 313,929,728-byte
  `logs_2.sqlite`, and a 4K root `Projects/node_modules` cache; the broad
  Projects cache scan is 12.5G and includes active runtimes, so it is not a
  deletion list. Exact move/delete/branch approvals remain open with Anthony.
- **2026-08-11 — Section 12 approved Git subset complete.** Anthony approved
  committing only the reviewed Docs Scout archive refresh and the three tracked
  Automation files. The archive manifest passed all 1,287 path, byte, and
  SHA-256 checks; the credential scan found no private-key or known provider
  token patterns; both remotes were confirmed private `main` repositories with
  no workflow deploys. Private commits `0b375da` (`docs-scout-archive`) and
  `8aba76c` (`automation-scripts`) are pushed and local heads match
  `origin/main`. All untracked Automation runtime artifacts, the four parked
  branches, the-room-teamtest, caches, and Drive candidates remain untouched.
- **2026-08-11 — Section 12 Drive manifest prepared.** Anthony chose the Drive
  manifest/copy-plan pass. A proposal-only manifest at
  `/private/tmp/section12-drive-manifest-20260811.json` records source paths,
  sizes, SHA-256 values, per-file Hymns hashes, and collision-free proposed
  destinations under the managed root. It covers Hymns to Share (752 files,
  2,739,798,635 bytes) → `Media/Church & Ministry/Hymns to Share`, the 214 MB
  Google Drive Diagnostics ZIP → `Backups/Google Drive Diagnostics/`, and the
  103 MB EVIDENCE BOOK PDF → `Project Outputs/`. The mixed 1.37G
  `/Users/anthony/Documents/Codex` session/archive tree remains deferred for
  classification. No Drive folder was created, no file was copied or removed,
  and local source hashes were recorded before any future move approval.
- **2026-08-11 — Section 12 approved Drive move complete.** Anthony approved
  copy → SHA-256 verification → recovery manifest → source removal for the
  three exact Desktop candidates. The 752-file Hymns to Share directory
  (2,739,798,635 bytes; 752-entry per-file SHA-256 manifest) is now in
  `Anthony Mac Storage/Media/Church & Ministry/Hymns to Share`; the
  214,487,351-byte diagnostics ZIP (SHA-256
  `4b9e74f51da9145f52b508ebf32b4b5a26bd7f1652278bddbe45cb229242590f`) is in
  `Backups/Google Drive Diagnostics/`; and the 103,482,158-byte Desktop
  EVIDENCE BOOK PDF (SHA-256
  `92a3b542402804492dd7875909d0afd86107c9b9c32a91b9c239339a09422f57`) is in
  `Project Outputs/`. All 754 destination files matched their source hashes
  before removal and again afterward; all three exact Desktop sources are
  absent. The local and Drive recovery manifests are recorded in the Section
  12 result document. The related earlier local version
  `/Users/anthony/Documents/Personal/EVIDENCE BOOK 1.pdf` is unchanged;
  `/Users/anthony/Documents/Codex`, caches, parked branches, the-room-teamtest,
  and untracked Automation runtime artifacts remain deferred. Section 13 has
  not begun.
- **2026-08-11 — Section 12 storage closeout recorded.** Native Sol's final
  read-only review passed: the documentation-only changes, linked files,
  paths, hashes, counts, and repository references match the verified current
  state. The required read-only Opus bridge was attempted with the exact
  approved command but could not start because Claude Code is logged out;
  Opus therefore remains explicitly pending and no review result is implied.
  The local and Drive recovery manifests remain byte-identical at SHA-256
  `b99b72c36290111273294db66449438eeedc47274a752c5b760af3bf05ba60e3`.
  Authorized documentation commits `3c67543` (`claude-config`) and `73b363f`
  (`projects-index`) are pushed to their private `origin/main` branches; the
  unrelated Projects spec and daily brief remain unstaged. The Section 12
  result, storage map, policy, and review queue now point to the observed Drive
  root and recovery manifest. Section 13 has not begun.
- **2026-08-14 — Section 12 independent review closeout recorded.** The
  read-only Opus re-verification reported a pass with no corrections and
  recomputed all 754 destination hashes, classifications, source absence,
  byte-identical recovery manifests, protected-PDF hash, Drive folder ID,
  pushed Git subset, deferred `/Users/anthony/Documents/Codex` boundary, and
  Section 13 boundary. The result is versioned in `claude-config` commit
  `3ba28c1`, pushed to `origin/main`; the live `claude-config` checkout is
  clean at `019ea20`, while unrelated `projects-index` work remains untouched.
  The current Codex shell cannot independently rerun Claude because its CLI is
  logged out, so this entry relies on the attached 2026-08-14 Opus transcript
  and the committed evidence rather than claiming a second rerun here.
- **2026-08-14 — Section 13 verification checkpoint; completion gates remain open.**
  The Section 12 gate passed from live state: the August 14 Opus record is
  present, commits `3ba28c1` and `73b363f` are contained in private
  `origin/main`, both recovery manifests remain byte-identical, all 754 moved
  files freshly re-hashed with zero failures, and all three Desktop sources
  remain absent. Codex and authenticated Claude round-trips passed; generated
  adapters and all four 30-skill symlink roots match; Church Backup passed 9/9
  tests, four consecutive nightly 7/7 heartbeats, and a complete live 7/7 dry
  run. Two new orphaned memory paths were corrected and the re-scan found 81
  references with zero missing targets. The live Codex trust list had regressed
  to 30 roots; the 25 unapproved broad, sensitive, and session-specific entries
  were removed, restoring the five approved roots. Fresh read-only Terra found
  four material issues: unsafe blanket backup staging, trust-list drift,
  non-green Watchman state, and the need to preserve Section 12 deferrals.
  The first two are corrected: `backup.sh --push-only` now leaves dirty files
  unstaged, and the focused trust check passes. A real local Watchman dry run
  still reports five genuine current-state issues, and a broader read-only scan
  found 46 credential-shaped candidates across 45 protected local Claude
  history/transcript files; no values were printed or modified, but the literal
  no-plaintext-anywhere gate is not proved. Sol read-back found the generated
  AGENTS policy and Steps skill consistent. Actual setup is Codex lane,
  gpt-5.6-sol · high, with fresh read-only Terra and read-only Opus; the setup is
  appropriate. Opus, focused Terra closure, exact staging, private push, and
  remote verification remain. Section 13 is not complete and Section 14 has not
  begun. Full evidence is in
  `/Users/anthony/.claude/docs/SECTION-13-VERIFICATION-RESULT-2026-08-14.md`.
- **2026-08-14 — Section 13 read-only Opus review completed; two Anthony choices remain.**
  The broad Opus call was rejected because granting the external reviewer all of
  Projects, Codex, and Gemini would expose more local data than necessary. The
  materially safer authenticated review ran only inside the trusted
  `claude-config` repository and returned six material findings. Four were
  accepted and corrected: push-only backup now gives no false all-safe summary;
  README, User Manual, Setup Guide, and Troubleshooting document the mode; the
  committed Section 12 result carries the earlier Opus transcript-provenance
  caveat; and the Section 13 result records that transcript candidates are
  local-only and Git-excluded. Opus also proved `--push-only` cannot reach the
  staging or commit branch, confirmed generated policy/Steps consistency, and
  confirmed Section 14 untouched. Two choices cannot be assumed: moving the
  Git-ignored canonical plan into `docs/` would change its handoff path, and the
  phrase “Watchman all-green” is ambiguous between zero false positives and
  literally zero genuine issues. Section 13 remains incomplete pending those
  decisions, focused review closure, narrow commit/push, and remote verification.
- **2026-08-14 — Section 13 backup review hardening applied.** Terra's focused
  re-review found that push-only mitigated the checkpoint but left the ordinary
  blanket-stage path unsafe, so `backup.sh` no longer stages or commits any file
  in either mode. Default mode now fails closed on a dirty repository;
  `--push-only` preserves and names dirty repositories. Opus then required an
  outbound credential scan, and Terra caught the first implementation's
  final-tree-only history gap. The final scanner reads every changed blob in
  every commit in `@{upstream}..HEAD`, including a credential-shaped value that
  a later unpushed commit removes. A real default-mode test exited 1 across the
  three current dirty repositories with all three indexes clean. An isolated
  two-commit synthetic fixture reproduced add-then-remove history and the final
  scanner blocked it without printing the value. All four user-facing guides
  describe the fail-closed behavior. Final reviewer closure and the narrow
  Section 13 commit/push remain; Section 14 has not begun.
- **2026-08-14 — Section 13 final independent review closure.** Terra's final
  focused re-review passed with no remaining actionable finding after confirming
  that every changed blob in every outbound commit is scanned and that no
  staging or commit path remains in `backup.sh`. Opus's final pass repeated the
  already-fixed history-scan issue and found one additional documentation error:
  `.gitignore` called canonical plans scratch that is rebuilt automatically.
  The comment now states the truth—plans are local-only and not rebuildable—and
  directs approved plans into reviewed docs one at a time. All reviewer findings
  are resolved or explicitly recorded as Anthony decisions. Narrow staging,
  commit, push-only backup, and remote verification remain. Section 13 is still
  incomplete; Section 14 has not begun.
- **2026-08-14 — Section 13 reviewed checkpoint backed up privately.** The eight
  exact reviewed files were committed in private `claude-config` as `43917cf`
  with the required `Implemented-by: Codex/gpt-5.6-sol · Reviewed-by: Sol +
  Opus` trailer. The new `backup.sh --push-only` scanned outbound history and
  pushed the commit without staging or committing the unrelated dirty
  `claude-skills` inventory or `projects-index` README/spec/daily briefs. The
  post-push audit passes every `claude-config` assertion, including private
  visibility, clean tree, generated policies, skill links, and the exact five
  trust roots; its only two failures are those preserved unrelated dirty
  repositories. Remote containment verification remains for the tiny follow-up
  result commit. Section 13 stays incomplete only for Anthony's Watchman-bar,
  protected transcript-classification, and durable-plan-location decisions.
  Section 14 has not begun.
- **2026-08-14 — Section 13 remote checkpoint verified; stop before Section 14.**
  Follow-up result commit `ee6339a` is pushed to private `claude-config`
  `origin/main`; local `HEAD` and `origin/main` match. The safe push-only path
  reported the unrelated dirty `claude-skills` and `projects-index` work as
  Mac-only, staged and committed none of it, and the post-push audit again had
  exactly those two failures with zero warnings. Section 13 is not complete:
  Anthony must choose the Watchman acceptance meaning, authorize or defer
  classification of the 45 protected local history/transcript files, and decide
  whether this Git-ignored canonical plan moves into reviewed `docs/`. Section
  14 remains blocked and has not begun.
- **2026-08-14 — Anthony's three Section 13 closeout decisions applied; credential remediation remains.**
  Anthony selected: Watchman acceptance means zero false positives; protected
  Claude history candidates may be classified read-only; and this canonical
  plan moves into reviewed Git-backed docs. The Watchman check therefore
  passes while its five genuine findings remain routed to their owning
  projects. The plan moved byte-for-byte from its ignored source to
  `/Users/anthony/.claude/docs/PLAN-agent-lanes-overhaul.md`; three verified
  result-document references and the README quick links now use that canonical
  path. The value-free live classification expanded the current protected
  history/tool-result cohort from the checkpoint's 45 files to 47 and found 14
  distinct likely real historical values across 22 local-only, Git-excluded
  files: ten Google-shaped keys, one OpenAI-shaped key, and three Zoom values.
  Active configurations still scan clean, no values were printed or changed,
  and no provider validity check was made. Because Anthony authorized
  classification only, credential rotation/revocation and protected-history
  remediation remain outside current authority. Actual setup remains Codex
  lane, gpt-5.6-sol · high, with fresh read-only Terra and authenticated
  read-only Opus evidence. Section 13 remains incomplete on that one security
  gate; Section 14 has not begun. Focused closeout Opus then reported four
  findings: the not-yet-pushed plan, missing explanation for the 22-file union,
  the need to record live evidence for Docs Scout's degraded heartbeat, and the
  old Watchman wording in the Section 13 specification. The file-overlap and
  specification wording are corrected. A focused live check confirmed Docs
  Scout daily's latest `2026-08-14 08:24:46` heartbeat is fresh but `ok:false`;
  its LaunchAgent exited 0, and Docs Scout deliberately uses `ok:false` to
  surface a real degraded leg even when the wrapper completes. The post-push
  Build-log entry records the private backup that resolves the remaining
  durability finding.
- **2026-08-14 — Section 13 decision checkpoint backed up and remotely verified.**
  The seven-file reviewed payload—including this canonical plan, the value-free
  credential classification, the Section 13 result, README links, and the three
  corrected historical plan references—was committed as `ecd7466` with the
  required `Implemented-by: Codex/gpt-5.6-sol · Reviewed-by: Sol + Opus`
  trailer. `/Users/anthony/.claude/backup.sh --push-only` scanned outbound
  history and pushed it to private `lovelaceaml-hub/claude-config` `main`
  without staging or committing unrelated work. Local `HEAD` and `origin/main`
  both verified at `ecd74663ebd485bb2c4bd93b3d81a8c38072550b`. The post-push
  audit passes every `claude-config` assertion and reports only the preserved
  unrelated dirty `claude-skills` and `projects-index` trees. Section 13 remains
  incomplete solely because 14 likely real historical credentials still need
  separately authorized rotation/revocation and protected-history remediation.
  Section 14 has not begun.
- **2026-08-14 — Section 13 credential remediation executed; final review and backup pending.**
  Anthony selected option 1, authorizing a separate provider-rotation and exact
  protected-history remediation pass. Actual lane/model remained Codex,
  gpt-5.6-sol · high. Provider and dependency checks narrowed the 14 historical
  candidates to three live Gemini secrets, one live Zoom client secret, one
  inactive OpenAI-shaped value, and nine public/provider identifiers. Anthony
  confirmed `lovelace.aml@gmail.com` as the permanent Google owner. A new
  Generative Language-restricted key under that account now powers the
  `google-api` Keychain dependency and passes HTTP 200; all three exposed
  Gemini values return HTTP 400 and their two old-owner projects contain no
  active keys. Zoom regenerated only its client secret, preserved its two
  identifiers, passed OAuth token issuance and the read-only reporting users
  request, and rejects the old secret with HTTP 400. The inactive OpenAI-shaped
  value returned HTTP 401 and had no live dependency, so no replacement was
  created. Before rewrite, the 22 protected originals were streamed into an
  encrypted Git-excluded local recovery archive with its random passphrase only
  in Keychain. Exact replacement changed 61 occurrences; the encrypted verifier
  recovered all 14 fingerprints in memory, 21 JSONL files validate, the live
  exact mapper returns zero records, and active configurations remain clear.
  Deviations: AI Studio rejected one browser create attempt; a temporary key
  was then created under the old Google account before Anthony's ownership
  clarification, appeared in local agent tool output, and was immediately
  provider-revoked without becoming the retained dependency. APFS snapshots,
  SSD wear-leveling, and external backups cannot be proven erased; the recovery
  archive intentionally preserves encrypted originals locally. Fresh
  post-remediation Terra found one material boundary issue: the revoked
  temporary Google key remains in this active Codex task's application-managed
  transcript, outside the authorized 22-file Claude-history rewrite. Provider
  revocation removes its authority but does not satisfy the plan's literal “no
  plaintext keys anywhere” wording. Rewriting an actively open task could
  corrupt it. Anthony explicitly accepted this revoked, local-only active-task
  copy as a documented limitation and narrowed the Section 13 acceptance to
  that boundary. Opus corrected the related 22-file/21-JSONL wording and four
  other documentation inconsistencies. Sol's post-remediation read-back of the
  complete generated AGENTS policy and Steps skill passed with no role, lane,
  review, or handoff contradiction. The focused authenticated Opus recheck then
  passed all five corrections with no material findings. Narrow
  commit/push-only backup and remote verification remain. Section 14 has not
  begun.
- **2026-08-14 — Section 13 credential remediation reviewed, privately backed up, and closed.**
  Fresh post-remediation Terra passed within Anthony's explicitly accepted
  active-task boundary. Authenticated read-only Opus confirmed the security and
  recovery work, reported five documentation inconsistencies, and passed the
  focused correction recheck with no material findings. Sol's complete
  post-remediation read-back of generated AGENTS and the Steps skill passed.
  The exact five-file documentation payload was committed as `9ba21b1` with the
  required implementation/review trailer and pushed using the inspected
  `backup.sh --push-only` path. Local `HEAD` and private `origin/main` both
  verified at `9ba21b180643f6f3f6527c46b6dc161c3fbef6a8`. The post-push
  audit passes every `claude-config` assertion; its only two failures are the
  preserved unrelated dirty `claude-skills` and `projects-index` trees. The
  second push-only run also encountered an unrelated Projects-index commit,
  `8a20fc1`, created concurrently by Claude Fable at 22:47:56 for the separate
  Claude–Codex Orchestrator plan. Because `backup.sh --push-only` pushes all
  existing reviewed commits, it uploaded that commit too. Section 13 did not
  stage or commit those files, and the protected Projects README/spec/daily-
  brief working changes remain untouched, but this cross-repository push is an
  explicit deviation from the intended Section-13-only push scope. The final
  closure-record update uses a direct `claude-config` push to avoid repeating
  that expansion. The accepted revoked active-task transcript copy, encrypted
  local recovery
  boundary, APFS/SSD/external-backup erasure limitation, and future true
  lane-switch evidence remain explicit. Section 13 is complete within Anthony's
  approved acceptance boundary. Section 14 has not begun.

## Verification summary

Section 13 proves the system mechanics: cross-CLI calls live, church backups green four nights running, active configurations free of matching plaintext keys, symlinks/generated files verified, no orphaned references, independent review + Sol read-back. The separately authorized provider and 22-file Claude-history remediation leaves zero exact matches in that boundary. Anthony accepted one revoked, local-only active Codex task transcript copy as a documented limitation; final reviews and private backup pass. True workflow acceptance = the first real plan after this ships: routes to Codex, survives one deliberate lane switch, exercises both review tiers, and its design phase runs directions→prototype.

- **2026-08-28, bounded review-auth follow-up started.** Anthony reported that Codex-to-Claude reviews repeatedly claimed Claude was unauthenticated after successful sign-in. The same native Claude 2.1.251 executable reported `loggedIn: false` inside Codex's workspace sandbox and `loggedIn: true` for Anthony's Max account outside it; `claude doctor` likewise showed Keychain denial only inside the sandbox. The approved fix adds a narrow escalated launcher for tool-free isolated reviews, makes sandboxed authentication status unknown rather than logged out, and adds audit coverage. Baselines `CONFIG-CLAUDE-AUTH-20260828` and `SKILLS-CLAUDE-AUTH-20260828` preserve unrelated local work; the OptimuMedicine scheduled-task directory is fingerprinted but neither copied nor touched.
- **2026-08-28, bounded review-auth follow-up ready for review.** The launcher is executable and pins native Claude 2.1.251 with safe mode, strict empty MCP, disabled slash commands, empty tools, no session persistence, Plan mode, model allowlisting, canonical owner-only paths, manifest verification, and no symlink or Git metadata. The focused Codex audit passes with zero failures or warnings, shell syntax and generated-adapter checks pass, diffs pass whitespace checks, unsafe models fail closed, and the real escalated Sonnet smoke review returned `REVIEW_AUTH_OK`. The same launcher still reproduces `Not logged in` inside the sandbox, confirming the repair targets the exact boundary. The broad mutation suite remains blocked by a pre-existing stale Antigravity test already present at `06c74fe7d48fc1eacd24136a9d6ad6b38f94dd33`; its first search string does not exist in that baseline. Review tier for this security-sensitive follow-up is Claude Sonnet 5 through the repaired isolated launcher, with Sol controller inspection. No unrelated OptimuMedicine or shared-skill edits are in scope.
- **2026-08-28, final Sonnet review returned no verdict.** Anthony explicitly approved sending the sanitized 31 KB configuration payload to Claude. The repaired launcher authenticated and the process exited without an infrastructure error, but Claude returned no text, verdict, or findings. This is an invalid required review result, not a pass. No commit or private push has been made. Per the one-review rule, work is pending Anthony's choice to retry once, waive the missing Sonnet verdict and continue with the successful Sol and smoke-test evidence, or stop with the fix left local.
- **2026-08-28, empty-review transport defect corrected.** Anthony directed Codex to fix the review system itself and approved all Claude smoke tests, sanitized reviews, and agent calls needed to finish. The launcher had trusted Claude's exit code and plain-text stdout, allowing exit `0` with no verdict. It now requests Anthropic's JSON output, validates a successful non-error result, and rejects missing or whitespace-only review text. The real review smoke test returned `REVIEW_AUTH_OK`. A second narrowly scoped launcher now supports bounded read-only Claude agent work from Codex with `--restricted`, one canonical project root, only `Read`, `Glob`, and `Grep`, and no shell, edits, web, connectors, customizations, or persistence. It read `/Users/anthony/Projects/codex-workflow/README.md` and returned `AGENT_CALL_OK`. The focused audit passes with zero failures and warnings. A refreshed full Sonnet review remains required before commit and private backup.
- **2026-08-28, long-running stdout loss corrected.** A refreshed full review crossed Codex's 30-second yield and its final stdout was not returned to the controller even though the structured launcher succeeded. Review and agent launchers now require a new `/private/tmp` result path, atomically preserve validated non-empty text there with owner-only mode `600`, and still print it for short calls. Codex instructions require reading the durable file whenever command stdout is empty. The real review and bounded agent tests produced `REVIEW_AUTH_OK` and `AGENT_CALL_OK` in their durable files with the correct owner and mode. The focused audit remains clean. The final review payload must be regenerated once more because the launchers and instructions changed after the prior package.
- **2026-08-28, persistent session and verdict contract corrected.** The previous full call was terminated when a disposable outer wait crossed Codex's normal yield boundary. Launching with a short yield and polling the returned terminal session kept the authenticated Claude process alive through completion. That call then exposed a second fail-open case: Claude emitted a proposed shell command instead of a verdict, and the non-empty text check accepted it. The launcher now supplies a fixed tool-free system prompt and JSON schema, requires exactly one allowed verdict plus non-empty review text, and rejects tool-request prose. A live escalated schema smoke returned `NO_MATERIAL_FINDINGS` and `REVIEW_SCHEMA_OK`. Durable policy now requires the same persistent-session pattern for reviews and bounded agent calls.
- **2026-08-28, first schema-constrained full review required one change.** Sonnet returned `CHANGES_REQUIRED` because the bounded agent launcher rejected a symlinked project root but did not inspect symlinks inside the project. An internal link could therefore point outside the approved root while `Read`, `Glob`, and `Grep` remained enabled. The launcher now resolves every project symlink before Claude starts, permits only targets inside the canonical project root, rejects dangling or escaping targets, and gives the agent a fixed system prompt that treats repository content as evidence rather than instructions. Anthony's standing direction to finish this repair already authorizes the single corrected review pass.
- **2026-08-28, corrected review exposed three final hardening items.** The review bridge completed normally and returned findings rather than an auth error or blank output. Both launchers now print a bounded diagnostic excerpt before deleting temporary stderr on a nonzero Claude exit. The review launcher also compares the manifest paths against every regular payload file and rejects missing, duplicate, or unlisted entries before hashing. The creation guide now uses the same absolute launcher path as policy, setup, and Steps. These changes address every reported material, low-severity, and documentation finding before the final proof run.
- **2026-08-28, durability coverage completed.** The next review found no launcher defect and confirmed criteria 1 through 9, but identified that the audit did not yet pin two implementation-lane sentences or the two setup-guide launcher paths. The focused audit and mutation suite now cover the adapter prohibition on hidden Claude implementation, the parallel Steps rule, and both absolute setup-guide paths. The launchers also document that their absolute `jq` and `realpath` paths are deliberate PATH-substitution protection and validate those executables before use.
- **2026-08-28, host utility trust made explicit.** Host inspection confirmed `/usr/bin/jq`, `/bin/realpath`, and every other launcher utility are root-owned executables under `/usr/bin` or `/bin` on this Mac. Both launchers now replace the inherited PATH with `/usr/bin:/bin:/usr/sbin:/sbin` before any validation, pin the required parsing helpers to the observed paths, and explain that Claude remains path-pinned but version-flexible so reviewed native upgrades keep working. Both launchers also recheck that the caller's result path is still new immediately before the atomic rename.
- **2026-08-28, final authenticated review passed.** The final sanitized Sonnet review ran outside the Codex Keychain sandbox through a retained terminal session and returned `NO_MATERIAL_FINDINGS`. It confirmed the review launcher, bounded agent launcher, durable instructions, generated policy, focused audit, mutation coverage, real transport smokes, symlink escape rejection, manifest completeness rejection, trusted PATH, and durable result handling satisfy the ten acceptance criteria. Sol then re-ran syntax, generated-adapter, whitespace, focused audit, and repository-scope checks before commit. The pre-existing broad mutation-suite blocker remains unrelated and unchanged.
