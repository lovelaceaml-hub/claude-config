# Section 8 — Skills, Plugins, and Connectors Verdicts

**Prepared:** August 10, 2026
**Status:** Approved by Anthony on August 10, 2026; no archive, uninstall, connector removal, deletion, or Section 9 work has occurred
**Plan:** [Agent Lanes + Complete System Overhaul](/Users/anthony/.claude/plans/i-m-having-codex-take-memoized-ritchie.md)

**Approval record:** Anthony replied `1`, approving Bundles A–D exactly as
recommended. That authorization is the gate for a fresh Section 9 task; it did
not start Section 9 or execute any verdict in the approval task.

## The recommended decision

Keep Anthony's personal workflows and the six portable Stitch design skills that
support the approved directions-to-prototype loop. Merge two overlapping
lifecycle/handoff skills, refine two current authorities, and archive nine
unused design/build helpers. Remove duplicate or unused plugin bundles and trim
connectors to the services with demonstrated use.

Every proposed removal is gated. Custom skills would be moved to the versioned
`/Users/anthony/.claude/skills-archive/` location, never deleted. Section 9 may
act only on the bundles Anthony approves below.

## Live inventory and evidence

The plan's earlier `13 Claude / 16 Codex` snapshot is stale by one on each side.
The live source of truth on August 10 is:

| Surface | Live state | Evidence |
|---|---:|---|
| Canonical custom skills | 41 | 40 real directories plus the canonical `build-polished-apps` symlink |
| Claude plugins | 12 installed; 10 enabled | The two installed Data Agent Kit bundles are disabled in `settings.json` |
| Codex configured plugin bundles | 15 enabled | `/Users/anthony/.codex/config.toml` |
| Codex remote plugin/app bundles | 10 installed | Plaud, Figma, GitHub, Gmail, Google Drive, OpenAI Developers, OpenAI Templates, Outlook Email, Supabase, Vercel |
| Gemini active shared-skill links | 41 | All point to the canonical Claude skill root |
| Gemini duplicate legacy tree | 26 real Data Cloud skills plus one `steps` link | Each real directory matches the corresponding directory under `/Users/anthony/.gemini/config/skills` |
| Stale plugin temp clones | 2 | `temp_git_1786087422157_0385w4` and `temp_git_1786101855400_xazugp`, both last modified August 7 |

All 41 canonical skills resolve correctly in the four audited discovery roots:

- `/Users/anthony/Projects/.agents/skills`
- `/Users/anthony/.agents/skills`
- `/Users/anthony/Projects/plaud-workflow/.agents/skills`
- `/Users/anthony/.gemini/config/skills`

The read-only explorer found no broken canonical links. Fifteen local
Stitch/design skills are byte-identical to installed plugin copies. The six
core skills below remain local so Claude, Codex, and Antigravity share one
portable implementation; the duplicate Stitch plugin bundles can therefore be
removed after fresh-runtime callability checks.

### Observed historical use

| Capability | Recorded calls | Verdict signal |
|---|---:|---|
| Browser / Chrome | 3,426 | Keep |
| Supabase | 410 | Keep one canonical connector/plugin exposure |
| Sessions | 173 | Keep |
| Plaud | 117 | Keep the connector and all seven progressive-disclosure skills |
| Computer Use | 45 | Keep |
| Google Drive | 36 | Keep |
| Vercel | 35 | Keep |
| Gmail | 25 | Keep |
| Desktop Commander variants | 13 | Remove the remote duplicate; native Computer Use is canonical |
| Stitch | 10 | Keep the lean six-skill design core and local MCP |
| Google Calendar | 2 | Remove; it is outside Anthony's locked connector set |
| Figma / Canva / Outlook Email | 0 | Remove |

Skill telemetry remains: `steps` 66, `anthony-mac-environment` 25,
`interview` 13, and project skills roughly 5–10. Recorded invocation is zero
for the nine archive candidates below, but cross-references—not zero use
alone—determined the verdict.

## A — Custom skills verdicts

### Keep or refine

| Skill | Verdict | Reason / Section 9 action |
|---|---|---|
| `anthony-mac-environment` | Keep | Frequently used Mac-specific safeguards |
| `anthony-projects-map` | Keep | Canonical project discovery map |
| `build-polished-apps` | Keep | Approved design authority; external canonical symlink stays intact |
| `deep-agentic-research` | Keep | Distinct evidence-backed research procedure |
| `docx-reports` | Keep | Anthony-specific compiled report workflow despite zero direct telemetry |
| `education-recap` | Keep | Required by Operations Meeting, Education Recaps, and Plaud project docs |
| `find-skills` | Keep | Distinct local discovery procedure; not one of the 15 plugin duplicates |
| `finish-and-verify` | Keep | Canonical completion and evidence gate |
| `instruction-maintenance` | Keep | Canonical instruction-routing maintenance |
| `interview` | Keep | Anthony-facing product discovery |
| `lv-zion-firebase-apps` | Refine | Keep safeguards; move volatile portfolio facts to project docs/map |
| `make-images` | Keep | Anthony-specific image workflow despite zero direct telemetry |
| `optimumedicine-billing` | Keep | Confidential-work and PHI boundary |
| `plaud-browse` | Keep | Narrow Plaud browsing procedure |
| `plaud-digest` | Keep | Narrow Plaud digest procedure |
| `plaud-export` | Keep | Narrow Plaud export procedure |
| `plaud-find` | Keep | Narrow Plaud search procedure |
| `plaud-followup` | Keep | Narrow Plaud follow-up procedure |
| `plaud-read` | Keep | Narrow Plaud reading procedure |
| `plaud-shared` | Keep | Shared auth/safety rules used by all six task skills |
| `project-lifecycle` | Keep | Canonical owned-project workflow |
| `steps` | Refine | Keep lane/envelope authority; reduce volatile catalog detail without weakening setup cards |
| `stitch-code-to-design` | Keep | Portable core: code/reference import into Stitch |
| `stitch-extract-design-md` | Keep | Portable core: runtime-neutral design-system extraction |
| `stitch-extract-static-html` | Keep | Portable core: project-owned HTML handoff |
| `stitch-generate-design` | Keep | Portable core: direction generation/editing |
| `stitch-manage-design-system` | Keep | Portable core: design-system management |
| `stitch-upload-to-stitch` | Keep | Portable core: privacy-safe reference upload |
| `the-room` | Keep | Specialized local multi-agent safety boundary |
| `wm-social-automations` | Keep | Specialized live ministry-automation safeguards |

### Merge, then archive the superseded source

| Skill | Verdict | Required preservation before archive |
|---|---|---|
| `building-apps-for-anthony` | Merge | Move unique lifecycle rules to `project-lifecycle` and unique design rules to `build-polished-apps`; update every inbound reference |
| `codex-handoff` | Merge | Move its unique cross-runtime handoff rules into `steps`; update the skills roster and the one historical handoff path that names the live skill |

### Archive candidates

| Skill | Verdict | Why it can leave active discovery |
|---|---|---|
| `design-md` | Archive | Duplicate Stitch utility; the approved prototype/design contract is authoritative |
| `enhance-prompt` | Archive | Duplicate Stitch utility; `build-polished-apps` already defines direction quality |
| `taste-design` | Archive | Competes with the approved product-specific design authority |
| `stitch-loop` | Archive | Unused autonomous baton loop; the Steps lane owns orchestration |
| `react-vite-dashboard` | Archive | Unused specialized build helper; project recipe and framework-native guidance remain |
| `remotion` | Archive | Unused video helper; reinstall on demand if a video project actually needs it |
| `shadcn-ui` | Archive | Unused duplicate build helper; app recipe already defines shadcn's role |
| `stitch-react-components` | Archive | Unused code-generation helper; executors build from frozen artifacts |
| `stitch-react-native` | Archive | Unused React Native helper; no active project depends on it |

**Bundle A approval authorizes:** Section 9 may perform the two merges, two
refinements, and nine reversible skill archives above, with inbound-reference,
fresh-runtime, symlink, and audit checks. It does not authorize deleting skill
history.

## B — Plugin verdicts

### Claude: 12 installed plugins (10 enabled)

| Plugin | Verdict | Reason |
|---|---|---|
| `claude-security` | Keep | Security review remains a high-value distinct capability |
| `skill-creator` | Keep | Needed to maintain portable custom skills |
| `supabase` | Keep | Demonstrated database use; one Claude-side exposure |
| `andrej-karpathy-skills` | Uninstall | No direct use; Anthony's policy and review gates supersede general coding reminders |
| `claude-md-management` | Uninstall | Duplicates `instruction-maintenance` and the canonical policy workflow |
| `code-review` | Uninstall | Sol/native review plus `finish-and-verify` are authoritative |
| `frontend-design` | Uninstall | Duplicates `build-polished-apps` |
| `dak` | Uninstall | Duplicate Data Agent Kit bundle; no current GCP data workflow |
| `data-agent-kit-starter-pack` | Uninstall | Same unused data suite through a second marketplace |
| `stitch-build` | Uninstall | Its five unused helpers are leaving active discovery |
| `stitch-design` | Uninstall | The six byte-identical portable local skills remain canonical |
| `stitch-utilities` | Uninstall | Its four unused/competing utilities are leaving active discovery |

### Codex: 15 configured plugin bundles

| Plugin | Verdict | Reason |
|---|---|---|
| `visualize` | Keep | Distinct visual-analysis output |
| `documents`, `pdf`, `spreadsheets`, `presentations`, `template-creator` | Keep | Current artifact-authoring stack |
| `browser`, `chrome`, `computer-use` | Keep | Heavy demonstrated use |
| `andrej-karpathy-skills` | Uninstall | No direct use; duplicates Anthony's stronger operating rules |
| `sites` | Uninstall | No demonstrated use; Vercel/Firebase are the established hosting paths |
| `stitch-design`, `stitch-build`, `stitch-utilities` | Uninstall | Duplicate the portable local core or unused helpers |
| `supabase@plugins-cli` | Uninstall | Duplicate of the retained Supabase remote app/plugin |

### Codex: 10 remote plugin/app bundles

| Plugin/app | Verdict | Reason |
|---|---|---|
| Plaud, GitHub, Gmail, Google Drive, OpenAI Developers, OpenAI Templates, Supabase, Vercel | Keep | Used or distinct established capability |
| Figma | Uninstall | Zero use; Anthony selected lean Stitch |
| Outlook Email | Uninstall | Zero use; Gmail is the canonical mailbox |

**Bundle B approval authorizes:** uninstall the named Claude and Codex plugins
only after recording the exact fully qualified ID, version/commit, scope, and
pre-change configuration. Claude uninstalls must use `--keep-data` and must not
use dependency pruning. Codex cache folders and the Git-restorable configuration
must remain intact. Section 9 must prove one-item-at-a-time reinstall rollback
and the retained replacement in fresh Claude, Codex, and Antigravity sessions
where applicable before proceeding to the next item.

## C — Connectors and MCP verdicts

### Claude.ai connectors

Keep exactly: Browser/Chrome, Supabase, Plaud, Google Drive, Gmail, Vercel,
Computer Use, and Sessions.

Remove after approval: Figma, Canva, Outlook Email, Google Calendar, and the
remote `claude_ai_Remote_Desktop_Commander` duplicate. Historical local
`Desktop_Commander` is not in the current local MCP configs; native Computer
Use is the canonical replacement.

Anthony's click destination is [Claude Settings → Connectors](https://claude.ai/settings/connectors).
Section 9 must give him a one-screen checklist and wait while he disconnects
only the approved names; the agent must not infer that sign-in or disconnection
authority from this verdict document.

### Local runtime MCP profiles

| Runtime/profile | Keep | Remove or refine after approval |
|---|---|---|
| Claude Code global | `plaud`, `stitch` | Remove unused `google-developer-knowledge` and `zoom` registrations |
| Claude Code `/Users/anthony` project override | Nothing | Remove `google-dev-knowledge` and `xcode`; do not add replacements |
| Claude Desktop | `plaud`, `stitch` | No removal |
| Codex | `node_repl`, `plaud`, `stitch`, plus Computer Use from its plugin | No removal; current direct set already matches prior cleanup |
| Antigravity CLI config | `context`, `plaud`, `stitch` | Remove `data-agent-kit`, `notebooks`, and `visualization`; do not add `supabase` or any other server |
| Antigravity IDE config | `plaud`, `supabase` | No additions or removals; verify both remain callable |

**Bundle C approval authorizes:** the named connector/MCP removals and profile
normalization. It does not authorize disconnecting any retained account,
removing credentials, or changing connector data.

## D — Duplicate-tree and cache verdicts

1. Remove `/Users/anthony/.gemini/skills` only after a fresh manifest proves its
   26 real directories still match `/Users/anthony/.gemini/config/skills` and
   the canonical `steps` link resolves from the retained tree.
2. Keep `/Users/anthony/.gemini/config/skills` as Antigravity's active home:
   41 canonical symlinks plus the retained Google/Data Cloud plugin directories.
3. Remove only the two stale Claude plugin temp clones named in the inventory.
4. Preserve all marketplaces, active plugin caches, credentials, and unrelated
   cache content.

**Bundle D approval authorizes:** those three narrow cleanup targets. The Gemini
legacy tree is the explicit plan exception to the general skill archive rule;
the retained byte-identical tree is the recovery source.

## Credential-safe evidence appendix

**Captured:** August 10, 2026, 6:45–7:05 PM PDT. Only names, counts,
timestamps, versions, scopes, and commit identifiers were retained. No config
values, connector results, message contents, credentials, or personal data are
included.

### Telemetry method and window

Claude counts were recomputed from all locally available JSONL task history
under `/Users/anthony/.claude/projects` through the capture time. Connector
counts use only `tool_use.name`; skill counts use only the `Skill` tool's
`input.skill` field. UUID-backed tools were mapped by their method families
(SQL = Supabase, deployments = Vercel, files = Drive, threads/messages = Gmail,
events = Calendar). The plan's earlier sweep supplied the Codex/Antigravity
usage conclusions; current name-only configs and plugin manifests were then
cross-checked live. These are historical-use signals, not proof that a
capability is safe to remove.

### Merge/archive candidates: references and modification evidence

| Candidate | `SKILL.md` modified | Credential-safe cross-reference evidence / required preservation |
|---|---|---|
| `building-apps-for-anthony` | 2026-08-10 11:15:50 | Live inbound references: `anthony-projects-map/SKILL.md`, `project-lifecycle/SKILL.md`, skills `README.md`, Personal Flow plan, two Plaud Antigravity docs, Docs Scout handoff. Rewrite all live references before archive. |
| `codex-handoff` | 2026-07-29 16:36:40 | Literal inbound references: skills `README.md` and the historical Preaching Codex handoff. Preserve unique protocol in `steps`; update the roster and make the historical link point to the archive or its replacement. |
| `design-md` | 2026-08-05 22:39:14 | The kept `stitch-manage-design-system` skill names it five times, and the kept code/extract pipeline distinguishes it from `stitch-extract-design-md`. Internalize the required structure or retarget those references before archive. |
| `enhance-prompt` | 2026-08-05 22:39:14 | References are inside the same vendored design bundle/support docs; no project contract requires the skill. Preserve the reviewed archive. |
| `taste-design` | 2026-08-05 22:39:15 | References are inside the same vendored design bundle; `build-polished-apps` is the approved product-design authority. |
| `stitch-loop` | 2026-08-05 22:39:14 | References are inside the same vendored bundle; `steps` is the approved orchestration authority. |
| `react-vite-dashboard` | 2026-08-05 22:39:14 | No active project contract requires this skill; generic React/Vite mentions are technology references, not skill dependencies. |
| `remotion` | 2026-08-05 22:39:14 | No active project contract requires this skill; its own README/resources travel with the archive. |
| `shadcn-ui` | 2026-08-05 22:39:14 | No active project contract requires this skill; `build-polished-apps` retains the React/Next/shadcn recipe. |
| `stitch-react-components` | 2026-08-05 22:39:14 | No external Markdown reference found outside its vendored bundle. |
| `stitch-react-native` | 2026-08-05 22:39:14 | No external Markdown reference found outside its vendored bundle. |

### Exact Claude plugin roster

| Fully qualified ID | Version | Scope | Enabled | Commit | Verdict |
|---|---|---|---|---|---|
| `andrej-karpathy-skills@karpathy-skills` | 1.0.0 | user | Yes | `2c606141936f1eeef17fa3043a72095b4765b9c2` | Uninstall |
| `claude-md-management@claude-plugins-official` | 1.0.0 | user | Yes | `79537bdddcb3f80edd6ebd16e0c105893e6cc561` | Uninstall |
| `claude-security@claude-plugins-official` | 0.10.0 | user | Yes | `79537bdddcb3f80edd6ebd16e0c105893e6cc561` | Keep |
| `code-review@claude-plugins-official` | 8019900a29fd | user | Yes | `8019900a29fd0516ae5f2bf3c568131f37219646` | Uninstall |
| `frontend-design@claude-plugins-official` | 8019900a29fd | user | Yes | `8019900a29fd0516ae5f2bf3c568131f37219646` | Uninstall |
| `skill-creator@claude-plugins-official` | 8019900a29fd | user | Yes | `8019900a29fd0516ae5f2bf3c568131f37219646` | Keep |
| `supabase@supabase-community-supabase-plugin` | 0.1.13 | user | Yes | `36c3b08575f34ca7360806c6274661231aa70fd4` | Keep |
| `stitch-build@google-labs-code-stitch-skills` | 1.0.0 | project | Yes | `535b0889a46868c9b08f8a7f7084db3c1958a2b6` | Uninstall |
| `stitch-design@google-labs-code-stitch-skills` | 1.0.0 | project | Yes | `535b0889a46868c9b08f8a7f7084db3c1958a2b6` | Uninstall |
| `stitch-utilities@google-labs-code-stitch-skills` | 1.0.0 | project | Yes | `535b0889a46868c9b08f8a7f7084db3c1958a2b6` | Uninstall |
| `dak@data-agent-kit-starter-pack-marketplace` | 0.7.2 | user | No | `aa5404e80ec7e22dfb278e9ab0131d35d938f9af` | Uninstall |
| `data-agent-kit-starter-pack@claude-plugins-official` | 0.8.0 | user | No | `aa5404e80ec7e22dfb278e9ab0131d35d938f9af` | Uninstall |

### Exact Codex plugin rosters

Configured enabled IDs:

`visualize@openai-bundled`, `documents@openai-primary-runtime`,
`pdf@openai-primary-runtime`, `spreadsheets@openai-primary-runtime`,
`presentations@openai-primary-runtime`, `template-creator@openai-primary-runtime`,
`andrej-karpathy-skills@karpathy-skills`, `chrome@openai-bundled`,
`computer-use@openai-bundled`, `sites@openai-bundled`,
`browser@openai-bundled`, `stitch-design@stitch-skills`,
`stitch-build@stitch-skills`, `stitch-utilities@stitch-skills`, and
`supabase@plugins-cli`.

Remote installed versions:

| Bundle | Version | Verdict |
|---|---:|---|
| Plaud (`app-69f3c30d68288191bbd428a394a78407`) | 1.0.0 | Keep |
| Figma | 2.0.17 | Uninstall |
| GitHub | 0.1.8-2841cf9749ae | Keep |
| Gmail | 0.1.7 | Keep |
| Google Drive | 0.1.11 | Keep |
| OpenAI Developers | 1.2.3 | Keep |
| OpenAI Templates | 0.1.1 | Keep |
| Outlook Email | 0.1.6 | Uninstall |
| Supabase | 1.0.0 | Keep |
| Vercel | 0.21.4 | Keep |

### Exact name-only MCP profiles

| Profile | Current roster | Approved final roster for Section 9 |
|---|---|---|
| Claude Code global | `google-developer-knowledge`, `plaud`, `stitch`, `zoom` | `plaud`, `stitch` |
| Claude Code `/Users/anthony` project override | `google-dev-knowledge`, `xcode` | Empty; remove both registrations and add nothing |
| Claude Desktop | `plaud`, `stitch` | `plaud`, `stitch` |
| Codex | `node_repl`, `plaud`, `stitch`; `computer-use@openai-bundled` supplies Computer Use | Same |
| Antigravity CLI | `context`, `data-agent-kit`, `notebooks`, `plaud`, `stitch`, `visualization` | `context`, `plaud`, `stitch` |
| Antigravity IDE | `plaud`, `supabase` | `plaud`, `supabase` |

## Approval decision

**Approved:** Bundles A–D as recommended, by Anthony on August 10, 2026.

The approved work may begin only in the fresh Section 9 task. No listed
archive, uninstall, disconnect, profile edit, tree removal, or temp-clone
cleanup occurred while recording this approval.
