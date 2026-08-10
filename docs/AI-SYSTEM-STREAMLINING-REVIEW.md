# AI System Streamlining Review

**Prepared:** August 10, 2026

**Status:** Manual review required; this task has applied no cleanup

**Systems:** Claude Code, Codex, and Anti-Gravity

## Start here

The foundation is healthy. Anthony already has one shared policy, three thin
runtime adapters, generated Codex/Anti-Gravity views, and a read-only audit that
checks drift. The system should be pruned around that foundation rather than
rebuilt.

The largest source of stale guidance is Claude auto-memory. At the Step 1
baseline it contained 76 Markdown files across ten working-directory scopes,
totaling 2,229 lines. During the independent review, filesystem changes in an
observed 9:35–9:46 AM window removed eight files and rewrote at least 18 other
files, including the `/Users/anthony/Projects` memory index. The index initially
had eight broken links and was later rewritten during that window to remove
them. At 9:46 AM PDT the live count was 68 files and 1,786
lines. This task did not make those changes and will not restore or revise the
live memory set
without Anthony's direction. Codex has only two
short automation memories, and no separate persistent Anti-Gravity memory store
was found. The plan estimated 40 shared skills; the live inventory contains 41
active shared skill entries: 40 stored under the canonical skills root plus the
externally owned `build-polished-apps` skill linked into the same discovery
locations. Fifteen are byte-for-byte copies of skills supplied by the installed
Stitch plugin; those are true duplicate
exposures in Codex, although the local copies still provide Claude and
Anti-Gravity portability.

This document is a recommendation sheet, not authorization. Anthony should mark
the **Decision** column before any later cleanup. Nothing labeled **Anthony
decides** has a default action.

### Recommendation meanings

| Recommendation | Meaning |
|---|---|
| **Keep** | Correct, current, and already in the right authoritative place. |
| **Move** | Preserve the knowledge in a better authoritative location, verify it there, then remove this copy. |
| **Merge** | Combine useful unique content with an existing authoritative item, then remove the duplicate. |
| **Archive** | Remove it from active instruction or memory paths but retain a reviewed historical copy. |
| **Delete** | Remove after Anthony approves; no useful unique content should remain. |
| **Anthony decides** | A preference, history, or capability choice that cannot be safely inferred. |

## How instructions reach an agent

```text
Anthony's current request
        ↓
shared policy (rules that apply everywhere)
        ↓
runtime adapter (Claude, Codex, or Anti-Gravity only)
        ↓
native settings and permissions
        ↓
project instructions (facts and safeguards for one project)
        ↓
triggered skill (a repeatable procedure loaded only when relevant)
        ↓
optional memory (helpful recall only; never authoritative)
```

If two layers conflict, Anthony's current request and the more specific safe
project rule win. Memory never overrides policy, project documentation, current
files, or current configuration.

## Executive recommendations

1. Keep the shared-policy/kernel architecture and generated adapters.
2. Treat auto-memory as a small cache, not a project-status database. Move
   durable facts into project READMEs, handoffs, creation guides, or skills.
3. Remove duplicated mandatory rules from memory after confirming their
   authoritative policy or skill remains.
4. Remove credential-like values from memory rather than archiving them. If any
   exposed value is still active, rotate it in its provider-managed secret
   store.
5. Keep completed workflow records out of active instruction reviews. Archive
   them only if their provenance is genuinely useful.
6. Keep paused Codex automations paused. They use dated model assignments and
   unavailable or unintended connectors, so they should not be reactivated
   without a fresh design.
7. Resolve the 15 Stitch skill duplicates per runtime: retain portability for
   Claude/Anti-Gravity while ensuring Codex exposes only one copy of each skill.

---

## 1. Active instruction surfaces

### Shared and runtime-specific instructions

| Item | Role | Recommendation | Reason / authoritative home | Expected effect | Decision |
|---|---|---|---|---|---|
| `/Users/anthony/.claude/policy/SHARED-INSTRUCTIONS.md` | Universal behavior | **Keep** | Canonical cross-runtime policy; currently 80 lines | Preserves one consistent kernel | ☐ |
| `/Users/anthony/.claude/policy/CLAUDE-ADAPTER.md` | Claude-only behavior | **Keep**, then review dated chip wording separately | Correct native layer | Preserves Claude-specific controls without global duplication | ☐ |
| `/Users/anthony/.claude/policy/CODEX-ADAPTER.md` | Codex-only behavior | **Keep** | Correct native layer; currently 10 lines | Preserves Codex desktop and review conventions | ☐ |
| `/Users/anthony/.claude/policy/AGY-ADAPTER.md` | Anti-Gravity-only behavior | **Keep**, but move volatile model catalog to a dated reference | Product model names and command details change quickly | Reduces future adapter staleness | ☐ |
| `/Users/anthony/.claude/policy/CODEX-AGENTS.generated.md` | Rendered Codex view | **Keep** | Generated from shared policy + Codex adapter | Codex continues loading the common rules | ☐ |
| `/Users/anthony/.claude/policy/AGY-AGENTS.generated.md` | Rendered Anti-Gravity view | **Keep** | Generated from shared policy + Anti-Gravity adapter | Anti-Gravity continues loading the common rules | ☐ |
| `/Users/anthony/.claude/CLAUDE.md` | Claude loader | **Keep** | Two imports only; intentionally thin | No duplicate Claude policy | ☐ |
| `/Users/anthony/.codex/AGENTS.md` | Codex loader symlink | **Keep** | Points to the generated Codex view | One source of truth | ☐ |
| `/Users/anthony/.gemini/GEMINI.md` | Anti-Gravity loader symlink | **Keep** | Points to the generated Anti-Gravity view | One source of truth | ☐ |
| `/Users/anthony/Projects/.agents/AGENTS.md` | Workspace-wide Codex loader symlink | **Keep** | Same generated Codex target | Consistent behavior throughout Projects | ☐ |

### Native settings

| Item | Role | Recommendation | Reason / authoritative home | Expected effect | Decision |
|---|---|---|---|---|---|
| `/Users/anthony/.claude/settings.json` | Claude permissions, plugins, notifications | **Keep** | Native configuration is intentionally separate | Avoids mixing Claude syntax into shared policy | ☐ |
| `/Users/anthony/.claude/settings.local.json` | Machine-local Claude allowances | **Keep local and untracked** | May contain sensitive command details | Prevents private data entering Git | ☐ |
| `/Users/anthony/.codex/config.toml` | Codex model, sandbox, plugins, MCP, trust | **Keep now; usage-review appendix** | Large but functional native configuration | No accidental connector loss during instruction cleanup | ☐ |
| `/Users/anthony/.gemini/settings.json` | Anti-Gravity permissions and trusted workspaces | **Keep** | Minimal native configuration | Preserves Anti-Gravity access boundaries | ☐ |
| `/Users/anthony/.gemini/config/mcp_config.json` and IDE/backup variants | Anti-Gravity connectors | **Anthony decides** after connector comparison | Multiple native variants may be intentional backups | Prevents deleting a profile still used by an Anti-Gravity surface | ☐ |

### Project instruction surfaces discovered under `/Users/anthony/Projects`

These are excluded from the first cleanup. They are inventoried so they cannot
be mistaken for global duplicates.

| Item | Recommendation | Reason / authoritative home | Expected effect | Decision |
|---|---|---|---|---|
| `/Users/anthony/Projects/preaching/AGENTS.md` | **Keep; project-doc follow-up** | Active live-app safeguards; correctly points to current handoff and plan | Protects the production LV Zion app | ☐ |
| `/Users/anthony/Projects/preaching/CLAUDE.md` | **Keep** | Thin `@AGENTS.md` compatibility import | Claude and Codex share project rules | ☐ |
| `/Users/anthony/Projects/lv-mission-app/AGENTS.md` | **Keep pending project audit** | Project-specific guidance | Avoids globalizing one app's rules | ☐ |
| `/Users/anthony/Projects/lv-mission-app/CLAUDE.md` | **Keep pending project audit** | Claude compatibility import | Preserves project behavior | ☐ |
| `/Users/anthony/Projects/codex-workflow/AGENTS.md` | **Keep pending project audit** | Project-specific model-routing project | Avoids mixing experimental rules into the global adapter | ☐ |
| `/Users/anthony/Projects/plaud-workflow/.agents/AGENTS.md` | **Keep pending project audit** | Plaud workflow boundary | Protects local/private audio workflow | ☐ |
| `/Users/anthony/Projects/Operations Meeting/AGENTS.md` | **Keep pending project audit** | Meeting-workflow-specific guidance | Keeps business workflow scoped | ☐ |
| `/Users/anthony/Projects/.runtime/preaching-companion-pilot/AGENTS.md` | **Archive or delete after runtime check** | Hidden runtime copy may be obsolete | Removes a shadow project instruction surface | ☐ |
| `/Users/anthony/Projects/.runtime/preaching-companion-pilot/CLAUDE.md` | **Archive or delete with its paired runtime folder** | Compatibility file for the same hidden runtime | Removes a shadow Claude surface | ☐ |

---

## 2. Shared custom skills — all 41 active entries

The canonical local skills live under `/Users/anthony/.claude/skills`. Symlinks
expose them to Codex workspaces and Anti-Gravity; those symlinks are pointers,
not duplicate file contents.

| Skill | Recommendation | Reason / authoritative home | Expected effect | Decision |
|---|---|---|---|---|
| `anthony-mac-environment` | **Keep** | Small, Mac-specific safeguards | Prevents recurring environment failures | ☐ |
| `anthony-projects-map` | **Keep** | Current project discovery and gotchas | Agents locate authoritative project sources | ☐ |
| `build-polished-apps` | **Keep** | High-level UI completion contract | Preserves Anthony's approved quality bar | ☐ |
| `building-apps-for-anthony` | **Merge review** with `project-lifecycle` and `build-polished-apps` | Three app-building skills overlap in routing and lifecycle language | Fewer overlapping triggers while retaining design and lifecycle depth | ☐ |
| `codex-handoff` | **Anthony decides** | May overlap the runtime-neutral `steps` handoff system | Removing it reduces handoff ambiguity if Steps fully replaces it | ☐ |
| `deep-agentic-research` | **Keep** | Distinct evidence and cross-review procedure | Preserves rigorous research when explicitly needed | ☐ |
| `design-md` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to installed Stitch plugin skill | Codex sees one command instead of two | ☐ |
| `docx-reports` | **Keep** | Anthony-specific report workflow | Preserves document output conventions | ☐ |
| `education-recap` | **Keep** | Specialized church-recording procedure | No unrelated context unless triggered | ☐ |
| `enhance-prompt` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `find-skills` | **Keep** | Skill discovery is distinct from installation | Helps avoid reinventing procedures | ☐ |
| `finish-and-verify` | **Keep** | Canonical completion procedure | Preserves evidence, review, docs, and backup gates | ☐ |
| `instruction-maintenance` | **Keep** | Canonical instruction-routing and pruning procedure | Prevents new duplication | ☐ |
| `interview` | **Keep** | Anthony-facing requirements interview | Preserves short, decision-focused discovery | ☐ |
| `lv-zion-firebase-apps` | **Move/refresh review** | Contains portfolio facts that may belong in project docs/map | Reduces stale cross-project app facts | ☐ |
| `make-images` | **Keep** | Anthony-specific image workflow | Preserves media-generation conventions | ☐ |
| `optimumedicine-billing` | **Keep** | Important confidential-work boundary and workflow | Protects PHI and billing scope | ☐ |
| `plaud-browse` | **Keep** | Distinct Plaud navigation task | Retains narrow progressive disclosure | ☐ |
| `plaud-digest` | **Keep** | Distinct Plaud summarization task | Retains narrow progressive disclosure | ☐ |
| `plaud-export` | **Keep** | Distinct Plaud export task | Retains narrow progressive disclosure | ☐ |
| `plaud-find` | **Keep** | Distinct Plaud search task | Retains narrow progressive disclosure | ☐ |
| `plaud-followup` | **Keep** | Distinct Plaud action-extraction task | Retains narrow progressive disclosure | ☐ |
| `plaud-read` | **Keep** | Distinct Plaud reading task | Retains narrow progressive disclosure | ☐ |
| `plaud-shared` | **Keep** | Shared safety and connector rules for Plaud skills | Avoids duplicating those rules six times | ☐ |
| `project-lifecycle` | **Keep** | Canonical owned-project workflow | Preserves safe project updates and backup | ☐ |
| `react-vite-dashboard` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `remotion` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `shadcn-ui` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `steps` | **Keep, then simplify dated model catalogs** | Canonical multi-runtime staged handoff | Preserves one handoff process while reducing volatile detail | ☐ |
| `stitch-code-to-design` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-extract-design-md` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-extract-static-html` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-generate-design` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-loop` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-manage-design-system` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-react-components` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-react-native` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `stitch-upload-to-stitch` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `taste-design` | **Keep for Claude/Anti-Gravity; deduplicate Codex exposure** | Byte-identical to Stitch plugin skill | Removes one Codex duplicate | ☐ |
| `the-room` | **Keep** | Specialized local coordination workflow and safety boundary | Prevents unsafe self-editing and misuse | ☐ |
| `wm-social-automations` | **Keep** | Specialized live ministry-automation safeguards | Protects shared Signal and deployment architecture | ☐ |

**Recommended technical shape for the 15 exact Stitch duplicates:** keep the
canonical local directories for Claude and Anti-Gravity portability, but stop
exposing those same local directories to Codex when the installed Stitch plugin
already supplies them. Prove each skill remains callable in a fresh Codex task
before removing any Codex-facing symlink.

---

## 3. Scheduled tasks, automations, and workflow records

### Claude scheduled tasks

| Item | Observed state | Recommendation | Reason / authoritative home | Expected effect | Decision |
|---|---|---|---|---|---|
| `daily-brief` | Definition present; writes dated briefs | **Keep**, verify actual scheduler registration | Useful bounded task with strong privacy rules | Retains morning brief while distinguishing definition from live schedule | ☐ |
| `plaud-auto-pull` | Definition present; registration not found in inspected config | **Anthony decides** after checking Personal Plaud ownership | Project map says the old Plaud transcription workflow is superseded in practice | Avoids two systems competing for the same audio inbox | ☐ |

### Codex automations

| Item | Observed state | Recommendation | Reason / authoritative home | Expected effect | Decision |
|---|---|---|---|---|---|
| `follow-up-monitor` | **Paused**; last ran July 29 | **Archive then delete** after approval | Connected mailbox was empty/unintended and calendar connector unavailable | Removes a non-working paused automation and stale memory | ☐ |
| `weekly-review` | **Paused**; last ran July 29 | **Anthony decides** | The concept may still be useful, but its model and source assumptions are dated | Either removes clutter or enables a deliberate redesign | ☐ |

### Claude completed workflow-run records — all 11

These are completed execution history, not standing instructions. The default
recommendation is **Archive** outside active project workflow directories, then
delete only after confirming the corresponding chat/transcript or final artifact
is sufficient history.

| Workflow | Agents recorded | Recommendation | Reason | Expected effect | Decision |
|---|---:|---|---|---|---|
| `deck-design-research` | 5 | **Archive** | Completed design research provenance | Less active-project metadata | ☐ |
| `deep-research` | 105 | **Archive** | Large completed research harness record | Largest likely workflow-history reduction | ☐ |
| `gospel-review-coverage-audit` | 8 | **Archive** | Completed document audit | Keeps provenance without active clutter | ☐ |
| `gospel-review-final-verify` | 9 | **Archive** | Completed verification record | Keeps provenance without active clutter | ☐ |
| `gospel-review-rebuild` | 54 | **Archive** | Completed rebuild record | Keeps provenance without active clutter | ☐ |
| `honest-error-states` | 14 | **Archive** | Completed implementation workflow | Keeps provenance without active clutter | ☐ |
| `honest-error-states-reverify` | 8 | **Archive** | Completed re-verification | Keeps provenance without active clutter | ☐ |
| `monetization-research` | 12 | **Archive** | Completed research workflow | Keeps provenance without active clutter | ☐ |
| `phase0a-audit` | 8 | **Archive** | Completed project audit | Keeps provenance without active clutter | ☐ |
| `steps-multi-runtime` | 8 | **Archive** | Historical source for the current Steps skill | Skill and Git history become authoritative | ☐ |
| `study-room-review-audit` | 45 | **Archive** | Completed large review | Keeps provenance without active clutter | ☐ |

No separate persistent Anti-Gravity automation or memory definitions were found
in the inspected configuration. Anti-Gravity history repositories and Git sample
hooks are tool-generated history, not active workflows, and are excluded from
cleanup unless a later storage audit is requested.

---

## 4. Claude memory — all 76 baseline files

Eight rows below are marked **Removed externally during review**. They were
present when Step 1 began and absent when the independent reviewer checked the
packet. They remain listed so Anthony can review the full baseline and decide
whether their disappearance was intended.

These files were also rewritten during the observed 9:35–9:46 AM window:
`MEMORY.md`, `academy-quiz-app.md`, `ai-usage-dashboard.md`,
`church-announcements-organizer.md`, `church-data-backup.md`,
`claude-config-backup.md`, `docs-scout.md`, `dont-drive-anthonys-input.md`,
`family-budget-app.md`, `lv-zion-worship-launch.md`,
`optimumedicine-billing.md`, `personal-plaud.md`, `skills-created.md`,
`speakers-forge.md`, `study-room-scheduler.md`, `the-room.md`,
`what-to-build-next-brief.md`, and `wm-social-automation.md`. This is filesystem
timestamp evidence, not an attribution to a particular app or person.

### Scope: `/Users/anthony`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Rebuild** | Keep only links to approved remaining memories | Removes dead index entries | ☐ |
| `user-non-technical-github-setup.md` | **Merge then delete** | Non-technical preference is already in shared policy; current tooling belongs in native config/docs | Removes duplicated universal behavior and stale setup state | ☐ |

### Scope: `/Users/anthony/New`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Delete** after child decisions | Obsolete working-directory index | Removes an abandoned memory scope | ☐ |
| `feedback-admin-pin-0000.md` | **Delete; credential remediation** | Unsafe universal credential rule; secrets belong in provider stores | Prevents insecure credentials being suggested to future apps | ☐ |
| `feedback-always-two-doc-files.md` | **Delete** | Duplicates project-lifecycle documentation rules | Removes a conflicting older two-document minimum | ☐ |
| `feedback-app-docs-required.md` | **Delete** | Duplicate of the prior memory and current lifecycle skill | Removes repeated mandatory guidance | ☐ |
| `project-lv-zion-duty-app.md` | **Move then delete** | Current state belongs in that project's README/HANDOFF | Prevents old deployment status from overriding project files | ☐ |
| `project-mpg-prayer-app.md` | **Move then delete; redact credentials** | Project facts belong in Morning Prayer docs | Removes stale pending items and credential-like values | ☐ |
| `project-new-song-app.md` | **Move then delete; redact credentials** | Standalone app is retired; current state belongs in project docs/map | Prevents work on a retired app | ☐ |
| `reference-church-name-title-order.md` | **Move** | Put reusable church naming rules in the relevant ministry skill or project data guide | Preserves the convention without abandoned-scope memory | ☐ |

### Scope: `/Users/anthony/New/worship-duty-app`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Delete** after child decisions | Obsolete location/index | Removes abandoned scope | ☐ |
| `always-write-two-docs.md` | **Delete** | Superseded by project-lifecycle's current documentation set | Removes duplicate rules | ☐ |
| `delegate-to-opus-sonnet.md` | **Delete** | Old Claude model and delegation preference conflicts with current runtime-neutral routing | Prevents obsolete model instructions | ☐ |
| `google-sheet-source.md` | **Move then delete** | Data source belongs in Worship Duty setup/creation docs | Keeps operational source close to the app | ☐ |

### Scope: `/Users/anthony/OM`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Delete** after child decisions | Old alternate OptimuMedicine scope | Removes duplicated business memory | ☐ |
| `optimum-medical-rcm-playbook.md` | **Move/merge then delete** | Preserve approved non-PHI facts in OptimuMedicine project docs/skill | One protected authoritative business source | ☐ |
| `user-delegation-preference.md` | **Delete** | Old Fable/Opus/Sonnet delegation instruction is runtime-specific and dated | Prevents obsolete agent routing | ☐ |

### Scope: `/Users/anthony/Projects`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Rebuild substantially** | Index only a small approved recall set | Stops loading a 40-project status dashboard as memory | ☐ |
| `academy-quiz-app.md` | **Move then delete** | Project README/HANDOFF should own current state | Prevents branch/status drift | ☐ |
| `adhd-output-mode.md` | **Removed externally during review; do not restore automatically** | It duplicated the shared policy | Anthony confirms whether the external removal was intended | ☐ |
| `ai-usage-dashboard.md` | **Move then delete; credential review** | Long session history belongs in project HANDOFF/PROGRESS and Git | Removes one of the largest volatile memories | ☐ |
| `always-give-app-link-after-update.md` | **Removed externally during review; do not restore automatically** | It duplicated the shared policy | Anthony confirms whether the external removal was intended | ☐ |
| `bible-study-contact-tracker.md` | **Move then delete** | Project README/HANDOFF should own state | Prevents stale setup instructions | ☐ |
| `church-announcements-organizer.md` | **Move then delete** | Project/tool docs and WM automation skill should own facts | Keeps Signal architecture authoritative | ☐ |
| `church-data-backup.md` | **Move then delete; credential review** | Backup project docs should own restore/status facts | Prevents stale backup claims | ☐ |
| `claude-config-backup.md` | **Merge then delete** | Backup behavior already lives in config README, creation guide, and scripts | Removes self-referential memory | ☐ |
| `codex-as-second-agent.md` | **Delete or merge into review skill** | Uses older command/model assumptions | Prevents stale Codex invocation guidance | ☐ |
| `copy-paste-prompts-need-full-paths.md` | **Removed externally during review; do not restore automatically** | It duplicated the shared policy | Anthony confirms whether the external removal was intended | ☐ |
| `docs-scout.md` | **Move then delete** | Current plan/progress belongs in Docs Scout | Prevents section-status drift | ☐ |
| `docx-report-subagent-delegation.md` | **Removed externally during review; do not restore automatically** | It held obsolete model routing | Anthony confirms whether the external removal was intended | ☐ |
| `dont-drive-anthonys-input.md` | **Move/merge** | If still universal, add one concise shared-policy rule; otherwise keep in computer-use skill | Preserves preference in one enforceable place | ☐ |
| `education-recaps-project.md` | **Move then delete** | Project docs and education-recap skill own it | Removes duplicate project history | ☐ |
| `family-budget-app.md` | **Move then delete** | Family Budget docs own architecture/status | Prevents stale operational notes | ☐ |
| `finances-analysis.md` | **Move then delete** | Confidential project docs own state and boundaries | Reduces sensitive global memory | ☐ |
| `greathouse-phi-remediation.md` | **Anthony decides; keep in place until a protected destination is named** | Sensitive remediation status should not be general memory, but this review cannot safely infer its records owner | Avoids both PHI-adjacent recall exposure and accidental loss | ☐ |
| `heads-up.md` | **Move then delete** | Project README/creation guide own behavior | Prevents tool-version drift | ☐ |
| `lv-zion-worship-launch.md` | **Move then delete; credential/auth review** | Current LV Zion HANDOFF and plan outrank this stale launch history | Prevents old demo/auth instructions | ☐ |
| `mac-dev-environment-quirks.md` | **Removed externally during review; check whether unique facts were merged** | Current quirks should live in `anthony-mac-environment` | Prevents silent loss of any unique environment workaround | ☐ |
| `mac-organization-overhaul.md` | **Archive after review** | Historical reorganization/recovery context may still matter; target `/Users/anthony/.claude/backups/reviewed-memory-history/mac-organization-overhaul.md` (local and Git-excluded) | Removes it from active recall while preserving provenance | ☐ |
| `monetization-plan.md` | **Move then delete** | Completed research project docs own conclusions | Removes completed-project status | ☐ |
| `optimumedicine-billing.md` | **Merge then delete** | Non-PHI safety facts belong in `optimumedicine-billing`; detailed state belongs locally in project docs | Reduces sensitive duplication | ☐ |
| `passover-exhibition-survey.md` | **Archive or delete** | Completed one-off deliverable; project artifacts are authoritative | Removes completed-task recall | ☐ |
| `personal-flow.md` | **Move then delete** | Project PLAN/HANDOFF owns phases and status | Prevents fresh-chat/status drift | ☐ |
| `personal-plaud.md` | **Move then delete; credential review** | Large volatile build log belongs in project HANDOFF/plan | Major reduction in memory bloat | ☐ |
| `plaud-workflow.md` | **Removed externally during review; check whether unique facts were merged** | Current ownership should live in Plaud docs and shared Plaud skill | Prevents silent loss of scheduler ownership facts | ☐ |
| `readme-quick-links-convention.md` | **Delete** | Already mandatory in project-lifecycle/shared policy | Removes duplicate documentation rule | ☐ |
| `skills-created.md` | **Delete** | Skill directory itself is authoritative | Removes obsolete skill-count summary | ☐ |
| `song-app-merged-into-duty-app.md` | **Removed externally during review; verify retirement fact remains authoritative** | Retirement should remain in project map and project READMEs | Prevents accidental standalone development | ☐ |
| `speakers-forge.md` | **Move then delete** | Project docs own content and open review item | Prevents completed-project drift | ☐ |
| `study-room-scheduler.md` | **Move then delete; credential review** | Current scheduler docs and LV Zion handoff own dual-live state | Removes stale PIN/deploy/status recall | ☐ |
| `the-room-v2-plan.md` | **Removed externally during review; do not restore automatically** | Project plan and Git history should own completed phases | Anthony confirms whether the external removal was intended | ☐ |
| `the-room.md` | **Merge then delete; credential review** | Safety boundary belongs in `the-room` skill; operational facts in project docs | One authoritative safety source | ☐ |
| `video-transcriber.md` | **Move then delete; credential review** | Project docs own sites and install state | Prevents stale capabilities | ☐ |
| `waple-to-apple-music.md` | **Move then delete** | Project creation guide owns operational gotchas | Reduces global project catalog | ☐ |
| `website-to-word.md` | **Move then delete** | Project docs own extension state | Prevents setup-state drift | ☐ |
| `what-to-build-next-brief.md` | **Delete** | Live to-do source is `Projects/docs/FINISH-LINE.md` | Prevents two competing next-action lists | ☐ |
| `wm-social-automation.md` | **Merge then delete** | `wm-social-automations` skill and project docs own the architecture | One authoritative automation source | ☐ |

### Scope: `/Users/anthony/Projects/Family budget`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Delete** after child decision | Project docs replace the index | Removes isolated project memory | ☐ |
| `family-budget-app.md` | **Move then delete; credential review** | Project HANDOFF/creation guide should own architecture and safeguards | Keeps financial facts in the protected project | ☐ |

### Scope: `/Users/anthony/Projects/new-song-app`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Delete** after child decisions | Retired project index | Removes obsolete scope | ☐ |
| `deploy-apps-scripts-with-clasp.md` | **Move/merge then delete** | Reusable Apps Script procedure belongs in a dedicated skill | Preserves procedure without retired-project scope | ☐ |
| `docs-live-in-project.md` | **Delete** | Already mandatory in shared policy/project-lifecycle | Removes duplicate universal rule | ☐ |
| `swipe-tab-navigation.md` | **Anthony decides** | Product preference may not suit every app | Avoids silently forcing one navigation pattern everywhere | ☐ |
| `tap-header-goes-home.md` | **Anthony decides** | Product preference may not suit every app | Avoids silently forcing one navigation pattern everywhere | ☐ |

### Scope: `/Users/anthony/Projects/optimumedicine`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Rebuild or delete** after child decisions | Protected project docs/skill should replace it | Reduces sensitive memory exposure | ☐ |
| `project-rcm-toolkit.md` | **Move then delete** | Local project docs own technical architecture | Keeps confidential work scoped locally | ☐ |
| `user-profile.md` | **Merge then delete** | Minimum non-PHI role facts can live in OptimuMedicine skill; operational details stay local | Removes duplicated personal/work profile | ☐ |

### Scope: `/Users/anthony/Projects/preaching`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Rebuild minimally** | Link only any approved recall not already in current project docs | Removes stale project-history loading | ☐ |
| `anthony-simple-auth-preference.md` | **Move/merge then delete** | LV Zion decision belongs in current project instructions; a universal preference needs Anthony's explicit approval before shared-policy placement | Preserves the decision without project-memory authority | ☐ |
| `anthony-working-style.md` | **Delete; personal-data review** | Useful behavior already exists in shared policy; email and old examples are unnecessary | Removes duplicated profile data | ☐ |
| `lv-preaching-app.md` | **Move then delete; urgent credential remediation** | Contains superseded architecture/auth plus credential-like values; current HANDOFF/plan must replace it | Prevents old app and secret guidance from resurfacing | ☐ |
| `lv-preaching-location-data.md` | **Move then delete** | Dataset provenance belongs in the project creation/data guide | Preserves useful source history close to the data | ☐ |

### Scope: `/Users/anthony/Projects/untitled-folder`

| Memory file | Recommendation | Reason / replacement | Expected effect | Decision |
|---|---|---|---|---|
| `MEMORY.md` | **Delete** after child decisions | Ambiguous abandoned scope | Removes shadow project memory | ☐ |
| `feedback-doc-file-conventions.md` | **Merge then delete** | Current project-lifecycle/shared policy own documentation placement | Removes duplicated conventions | ☐ |
| `project-lv-zion-apps.md` | **Move then delete** | Portfolio status belongs in project map and app docs | Prevents 2026-07-06 state from resurfacing | ☐ |
| `user-anthony-profile.md` | **Delete or minimally merge** | Shared policy already carries the needed non-technical preference | Removes duplicated personal profile | ☐ |

---

## 5. Credential and private-data remediation

The following list intentionally does **not** reproduce any value. It is a
target list for manual inspection. “Credential review” means determine whether
the file contains an actual value, an unsafe default, only a variable name, or
only a description of credential storage.

### High-confidence removals

| File | Concern | Recommendation | Decision |
|---|---|---|---|
| `.../-Users-anthony-New/memory/feedback-admin-pin-0000.md` | Universal fixed-PIN instruction | Delete; rotate any still-active use | ☐ |
| `.../-Users-anthony-New/memory/project-mpg-prayer-app.md` | PIN and deployment-state material | Move only non-secret facts; remove values | ☐ |
| `.../-Users-anthony-New/memory/project-new-song-app.md` | Retired app credential material | Remove values; retain retirement fact in project docs | ☐ |
| `.../-Users-anthony-Projects-preaching/memory/lv-preaching-app.md` | Plaintext historical credential-like values | Remove without archival copy; rotate if active | ☐ |
| `.../-Users-anthony-Projects/memory/study-room-scheduler.md` | Fixed admin credential guidance | Remove values; rotate if active | ☐ |

### Manual credential/private-data review

| File | Why it was flagged | Recommendation | Decision |
|---|---|---|---|
| `.../-Users-anthony-Projects/memory/ai-usage-dashboard.md` | Credential-storage and Keychain discussion | Keep only non-secret operational lesson in project docs | ☐ |
| `.../-Users-anthony-Projects/memory/church-data-backup.md` | Secret/backup terminology | Confirm no actual secret; move status to backup docs | ☐ |
| `.../-Users-anthony-Projects/memory/claude-config-backup.md` | Mentions sensitive local settings | Merge safe boundary into config docs, then delete memory | ☐ |
| `.../-Users-anthony-Projects/memory/lv-zion-worship-launch.md` | Retired authentication and recovery history | Remove obsolete auth details after project-doc validation | ☐ |
| `.../-Users-anthony-Projects/memory/mac-dev-environment-quirks.md` | Token/credential-related environment wording | Move only current safe quirks to Mac skill | ☐ |
| `.../-Users-anthony-Projects/memory/personal-plaud.md` | Provider/model/auth operational details | Keep safe current facts in protected project docs | ☐ |
| `.../-Users-anthony-Projects/memory/the-room.md` | Secret-channel architecture | Keep “read at runtime” rule, never the value | ☐ |
| `.../-Users-anthony-Projects/memory/video-transcriber.md` | Login-site operational details | Confirm no session or credential values | ☐ |
| `.../-Users-anthony-Projects/memory/wm-social-automation.md` | Contains meeting access details in general memory | Move access details to approved runtime/project configuration; retain only non-sensitive workflow facts | ☐ |
| `.../-Users-anthony-Projects-Family-budget/memory/family-budget-app.md` | Financial app credentials/PIN language | Keep values out of docs and memory | ☐ |
| `.../-Users-anthony-Projects-preaching/memory/anthony-simple-auth-preference.md` | Auth-method discussion, probably not a secret | Preserve only the approved product decision | ☐ |
| `.../-Users-anthony-Projects/memory/MEMORY.md` and `.../-Users-anthony-New/memory/MEMORY.md` | Index text repeats credential-related summaries | Rebuild after child-file decisions | ☐ |

No credential-like memory file is currently tracked by the `claude-config` Git
repository. That is good, but local auto-memory can still influence future
sessions, so local removal remains worthwhile.

---

## Appendix A — project-document repairs for a later phase

Do not perform these during the AI-system-first cleanup.

1. **LV Zion:** reconcile README, user manual, setup guide, creation guide,
   troubleshooting, hosting/design reports, and older plans with the current
   simple-sign-in truth and current 14-step plan. Keep historical documents
   clearly labeled rather than allowing them to read as current instructions.
2. **Project map:** its generated inventory is current, but the hand-written
   Preaching entry still describes the retired Prime Time surface and should be
   regenerated or manually corrected in the proper non-generated section.
3. **Retired/merged church apps:** ensure New Song and old Firebase surfaces
   point to their current owner and do not carry reusable fixed-PIN guidance.
4. **Personal Plaud/Plaud Workflow:** document which scheduler owns downloads,
   transcription, and inbox cleanup so only one system handles each stage.
5. **Hidden runtime folders:** verify whether `.runtime/preaching-companion-pilot`
   is still used before archiving its instructions.

## Appendix B — plugin, MCP, and connector usage review for a later phase

Do not uninstall or disable anything during instruction cleanup.

1. Build a last-used/callability table for enabled Claude plugins and Codex
   plugins.
2. Separate user-facing connectors from developer/data MCP servers.
3. Review Codex's many GCP data MCP servers, old trusted task directories, and
   duplicated plugin skill exposure.
4. Compare the current Anti-Gravity MCP configuration with its IDE, CLI, and
   backup variants before choosing one canonical profile.
5. Disable one item at a time, launch a fresh runtime, and prove required skills
   and connectors still appear before removing configuration.

## Appendix C — Step 1 verification checklist

- [x] All 41 active shared skill entries appear once in this packet (40 under
      the canonical root plus externally owned `build-polished-apps`).
- [x] All 76 baseline Claude memory files appear once in this packet; the eight
      externally removed files are clearly marked, and the current live count
      of 68 is recorded.
- [x] Both Claude scheduled-task definitions are covered.
- [x] Both paused Codex automations and both automation memories are covered.
- [x] All 11 completed Claude workflow records are covered.
- [x] Credential-like values are not reproduced.
- [x] Existing uncommitted work outside `claude-config` remains untouched by
      this task; separately observed concurrent memory changes are documented.
- [x] An independent reviewer checked completeness, credential safety, and
      authoritative replacement locations.

## Anthony's decision record

No cleanup may begin until Anthony reviews the checkboxes or supplies a written
list of approved rows. Later implementation must apply only those approved
decisions and must preserve all unrelated work.
