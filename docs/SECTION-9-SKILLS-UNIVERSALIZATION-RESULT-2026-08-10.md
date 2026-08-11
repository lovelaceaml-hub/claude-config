# Section 9 — Skills refinement and universalization

**Status:** Complete with Anthony's explicit Outlook Email rollback-proof exception and revised connector keep set; Section 10 has not begun
**Plan:** [Agent Lanes + Complete System Overhaul](/Users/anthony/.claude/plans/i-m-having-codex-take-memoized-ritchie.md)
**Approved scope:** Bundles A–D from [Section 8 verdicts](/Users/anthony/.claude/docs/SECTION-8-SKILLS-PLUGINS-CONNECTORS-VERDICTS-2026-08-10.md)
**Lane:** Codex, gpt-5.6-sol · high; bounded production edits by tuned `executor_luna`; read-only mapping by `explorer`; first independent Sol review completed with five accepted findings

## Gate

Before edits, `/Users/anthony/.claude` was clean on `main`; local `HEAD` and `origin/main` both equaled Section 8 approval commit `df205e756103d02d42938d0119fe36fb293c4a19`. Anthony's `1` approval of Bundles A–D is recorded in the plan Build log and Section 8 verdict document.

## A — Shared skills

- Active shared skills: **30**, down from 41.
- Versioned reviewed archive: **11** complete skill directories at `/Users/anthony/.claude/skills/.archive/`, exposed through the stable `/Users/anthony/.claude/skills-archive` symlink.
- Merged authorities: `building-apps-for-anthony` into `project-lifecycle` plus `build-polished-apps`; `codex-handoff` into `steps`.
- Archived helpers: `design-md`, `enhance-prompt`, `taste-design`, `stitch-loop`, `react-vite-dashboard`, `remotion`, `shadcn-ui`, `stitch-react-components`, and `stitch-react-native`.
- Kept Stitch references now point only to the six portable local core skills. The broken `../extract-design-md/SKILL.md` reference was corrected to the kept `stitch-extract-design-md` path.
- The missing `stitch-manage-design-system/examples/metadata.json` was restored byte-for-byte from both preserved Stitch Design 1.0.0 caches, and its uploader documentation now links the real sibling portable skill and script.
- `lv-zion-firebase-apps` now keeps cross-repository safety invariants while current ports, sheet IDs, URLs, and deploy commands live in project documentation.
- `steps` keeps exact setup-card mappings but no longer carries dated picker/catalog claims. Its runtime-neutral takeover contract makes the active plan, Build log, `AGENTS.md`, and `docs/HANDOFF.md` canonical.
- Live inbound references in Personal Flow, Plaud Workflow, Docs Scout, historical Preaching, and memory now point to current authorities or the reviewed archive.
- The stale Docs Scout `DEGRADED` memory claim was corrected to the green state verified in the August 10 system audit.

### Restore one archived skill

Follow `/Users/anthony/.claude/skills-archive/README.md`: move only the selected directory back to the active skill root, recreate its four symlinks, run the audit, then commit and push. Never copy a skill into a discovery root.

## B — Plugins

### Claude

Removed with `--keep-data` and without dependency pruning. Each item was then reinstalled alone, verified by exact ID/scope/version, and returned to the approved removed state before the next test:

- `andrej-karpathy-skills@karpathy-skills` 1.0.0
- `claude-md-management@claude-plugins-official` 1.0.0
- `code-review@claude-plugins-official` `8019900a29fd`
- `frontend-design@claude-plugins-official` `8019900a29fd`
- `dak@data-agent-kit-starter-pack-marketplace` 0.7.2
- `data-agent-kit-starter-pack@claude-plugins-official` 0.8.0

Retained: `claude-security`, `skill-creator`, and `supabase`.

The official Claude marketplace selected its current `df205e756103` revision when reinstalling `code-review` and `frontend-design`; the recorded pre-removal `8019900a29fd` cache remains preserved. All other reinstall versions matched the recorded pre-removal versions.

Anthony explicitly approved removing the three shared project registrations. Claude's uninstall command could not address its own project-scope registry, so only the three exact `enabledPlugins` keys and their three isolated `installed_plugins.json` records were removed. `claude plugin list --json` now reports no Stitch bundles. The versioned `stitch-build`, `stitch-design`, and `stitch-utilities` 1.0.0 cache directories remain intact for rollback.

### Codex

Removed from live configuration while preserving their local marketplace/cache sources: `andrej-karpathy-skills`, Sites, all three Stitch bundles, and `supabase@plugins-cli`. Each was re-enabled alone, verified at its recorded version, returned to the approved removed configuration, and checked for its exact preserved cache before the next test. The nine retained configured plugins are Documents, PDF, Spreadsheets, Presentations, Template Creator, Browser, Chrome, Computer Use, and Visualize.

Figma was temporarily reinstalled through the official plugin surface at the exact recorded version, 2.0.17. Its cache was copied to `/Users/anthony/.codex/backups/plugins/section9-2026-08-10/figma/2.0.17`, verified identical with `diff -qr`, and officially uninstalled. Codex pruned the inactive live-cache copy on a later startup, so the stable backup path—not the volatile plugin cache—is the authoritative rollback source. The final configured plugin list confirms Figma is not installed.

Anthony explicitly chose to skip the equivalent Outlook Email reinstall on August 10, 2026. Outlook Email remains uninstalled, but no exact 0.1.6 rollback cache was recovered. This is the only approved rollback-proof exception and does not leave an active plugin.

## C — Connectors and MCP profiles

Completed local profiles:

- Claude Code global: `plaud`, `stitch` only.
- Claude Code `/Users/anthony` local override: empty.
- Claude Desktop: `plaud`, `stitch` unchanged.
- Codex: `node_repl`, `plaud`, `stitch`, plus retained Computer Use.
- Antigravity CLI: `context`, `plaud`, `stitch` only.
- Antigravity IDE: `plaud`, `supabase` unchanged.

Anthony revised the approved connector target during closeout and confirmed the final live state. Figma and Canva remain connected and are now explicit keep targets. Outlook Email, Google Calendar, and Remote Desktop Commander are disconnected. Browser/Chrome, Supabase, Plaud, Google Drive, Gmail, Vercel, Computer Use, and Sessions remain in the keep set.

## D — Duplicate tree and temp clones

Before removal, all 26 real directories under the legacy `/Users/anthony/.gemini/skills` tree matched the retained `/Users/anthony/.gemini/config/skills` directories byte-for-byte, and both `steps` links resolved to the same canonical skill. The permanent-delete attempt was rejected by the safety layer, so the exact approved targets were moved to the recoverable folder `/Users/anthony/.Trash/Section9-Skills-Cleanup-2026-08-10/`:

- `gemini-legacy-skills`
- `temp_git_1786087422157_0385w4`
- `temp_git_1786101855400_xazugp`

The active Antigravity tree remains `/Users/anthony/.gemini/config/skills`. Anthony may empty Trash later; Section 9 does not require an irreversible purge.

A fresh Antigravity verification launch recreated `/Users/anthony/.gemini/skills` and re-added three retired CLI MCP entries. The regenerated 26 directories were again verified byte-identical to the corresponding active vendor directories, then moved recoverably to `/Users/anthony/.Trash/Section9-Skills-Cleanup-2026-08-10/gemini-legacy-skills-runtime-recreated`. The CLI MCP profile was restored to exactly `context`, `plaud`, and `stitch`. Antigravity was not relaunched after these final generated-state corrections.

## Verification and review

Evidence already passed:

- all four discovery roots expose the same 30 canonical symlinks with zero broken links; the Antigravity root also retains its 26 reviewed vendor directories;
- changed skill frontmatter plus JSON/TOML configuration parsing;
- retained plugin and MCP rosters by name only;
- fresh Codex and Antigravity discovery checks for retained versus archived skills, plus Claude's local plugin-registry and four-root checks; a final Claude model-session repeat was unavailable because Claude Code is signed out;
- `app-design-system` system suites and 20/20 desktop/mobile UI checks;
- the AI-system audit's Section 9 skill-link and generated-policy checks.

The post-push audit reports two protected pre-existing failures and zero warnings: Codex's trust list contains roots beyond the five previously approved entries, and Anthony's unrelated Projects-index edit remains uncommitted. Every Section 9 skill-link, generated-policy, clean-tree, and private-repository check passes. The first independent Sol review found five material issues: unique safeguards not fully migrated, broken retained Stitch cross-links, incomplete per-item rollback proof, provisional handoff documentation, and an accidental verification plan. The reusable safeguards now live in `project-lifecycle`; retained Stitch links use the active portable names and resolving paths; all locally reinstallable Claude/Codex removals passed one-item proof; this document and the Build log record the completed state and approved Outlook exception; and the accidental plan was moved into the recoverable Section 9 Trash folder. A focused Sol pass identified one remaining missing metadata example; after its byte-identical restoration and uploader-path repair, the narrow Sol validation reported `P2 closed.` A final Sol state review then caught Antigravity's runtime-regenerated legacy tree and MCP entries plus stale Figma live-cache wording; those generated-state regressions and documentation were corrected, and Sol's re-review closed all three findings.

## Private backup commits

- `claude-skills` `main`: `4de9799`
- `app-design-system` `main`: `ab3841b`
- `personal-flow` `phase/4-command-mode`: `f9c152e`
- `plaud-workflow` `main`: `ed26f1b`
- `docs-scout` `main`: `04bd9b8`
- `preaching` isolated non-deploy branch `codex/section9-skill-reference`: `0528ddd`; Anthony's unrelated live-app worktree and six unpushed commits were not touched or pushed

Every listed repository is private, and each listed local commit matches its remote branch head.

The private `claude-config` implementation commit is `001e346` on `main`; its local and remote heads matched after push. The connector decision and final Section 9 completion status are recorded by this document's containing follow-up commit.

No credentials or connector data were read into this document. Section 10 has not begun.
