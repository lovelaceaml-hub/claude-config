# AI System — Merged Decision Sheet

**Prepared:** August 10, 2026 · Merges the [Claude cleanup report](https://claude.ai/code/artifact/a0735714-7c5a-4087-a149-4f719d01bb2d) and Codex's independent review (`/Users/anthony/.claude/docs/AI-SYSTEM-STREAMLINING-REVIEW.md`). Where both reviewers looked at the same thing, this sheet keeps one row and notes when they agreed.

**How to answer:** most rows carry a single **Recommended** action both reviewers support — you can approve them all with one sentence ("do everything recommended"). The rows under **Only you can decide** have no default and need a real choice. Nothing below gets done until you say so.

---

## Already done — no decision needed (August 10 cleanup, verified + Codex-reviewed)

Policy de-duplicated and re-rendered · stale `~/AGENTS.md` neutralized · LV Zion memory rewritten to the live truth · GroupMe token + study-room PIN scrubbed from active memory · Antigravity's 41 skill symlinks repaired · 8 duplicate memories deleted, 3 giants slimmed, ~10 stale facts fixed, index rebuilt · audit script blind spots closed, fixture tests green, full audit passing · projects-map and skills README corrected · all three repos backed up.

---

## 1. Urgent (recommended: do this week)

| # | Item | Recommended action | Decision |
|---|---|---|---|
| 1.1 | **Live admin passcode in an old memory** — `…-preaching/memory/lv-preaching-app.md` records the current legacy Prime Time admin passcode (verbal form) and the old leaked one. Local-only file, app is shut fail-closed, but still a stored credential. *(Codex found; Claude verified)* | Claude scrubs both values from the file; **you rotate the passcode** in Vercel + `.env.local` (~3 min, or tell Claude to walk it) | ☐ |
| 1.2 | **GroupMe bot token** — removed from active memory, but old commits of the private `claude-config` repo still hold a fragment. *(Both reviewers)* | You regenerate it at [dev.groupme.com](https://dev.groupme.com) (~2 min); no git-history rewrite (private repo, not worth the disruption) | ☐ |
| 1.3 | **PIN-bearing files in the old `New/` memory scopes** — `feedback-admin-pin-0000.md` (a rule telling future apps to default PIN 0000!), `project-mpg-prayer-app.md`, `project-new-song-app.md`. *(Codex found)* | Claude deletes the PIN-rule file and scrubs values from the other two, keeping the non-secret facts | ☐ |

## 2. Skills (recommended)

| # | Item | Recommended action | Decision |
|---|---|---|---|
| 2.1 | **15 Stitch/design skills are byte-identical copies of the installed Stitch plugin** (verified) — Codex sees every one twice; the copies also add ~7,900 lines to the skills repo. | Delete the 15 copied folders from `~/.claude/skills`; the plugin stays the single source (works in Claude; Codex/Antigravity exposure re-verified after). Recoverable from the claude-skills repo history | ☐ |
| 2.2 | **`taste-design`, `design-md`, `enhance-prompt` compete with `build-polished-apps`**, your policy-mandated design authority. (Covered by 2.1 — all three are plugin copies.) | Resolved automatically if 2.1 is approved | ☐ |
| 2.3 | **`find-skills`** duplicates built-in skill discovery. (Also a plugin copy — covered by 2.1.) | Resolved by 2.1 | ☐ |
| 2.4 | **Two unmanaged real folders** at `~/Projects/.agents/skills/supabase*` — unbacked, drift silently; the audit now warns on every run. *(Both reviewers)* | Delete them — the Supabase plugin already supplies these skills (verify callability first) | ☐ |
| 2.5 | **Orphan `.git`** inside `~/.agents/skills` (a repo of nothing but symlinks). *(Claude found)* | Delete the `.git` folder; `claude-skills` is the canonical repo | ☐ |
| 2.6 | **`building-apps-for-anthony` / `project-lifecycle` / `finish-and-verify` overlap** — well-factored, but one docs/backup checklist appears in all three plus the policy. *(Both reviewers, low priority)* | Collapse the checklist to one home with pointers, next time any of the three is edited; no merge of the skills themselves | ☐ |

## 3. Memory (recommended)

| # | Item | Recommended action | Decision |
|---|---|---|---|
| 3.1 | **Memory philosophy going forward** — Codex wants nearly all project memories moved into project docs and deleted ("memory = small cache"); Claude kept slimmed quick-recall memories. | Adopt Codex's direction **gradually**: whenever a project is next touched, move its memory's facts into the project's own docs and shrink the memory to a pointer. No bulk move (bulk = silent fact-loss risk, proven today) | ☐ |
| 3.2 | **7 abandoned memory folders** (`New`, `New/worship-duty-app`, `OM`, `optimumedicine`, `new-song-app`, `Family budget`, `untitled-folder`, `-Users-anthony`) — retired projects, superseded conventions, duplicate subjects; per-file detail is in Codex's sheet §4. | Salvage the few unique facts (your user profile → main memory; church name-title-order rule → the WATV-voice context; clasp deploy procedure → `anthony-mac-environment`), then delete the folders. Note: memory has NO git backup (deliberate) — deletion is permanent, which is why salvage comes first | ☐ |
| 3.3 | **The `preaching` memory folder** — still actively written, holds the correct post-go-live auth story; it earned its keep in today's LV Zion rewrite. | Keep (after the 1.1 passcode scrub) | ☐ |
| 3.4 | **11 completed workflow-run records** under `~/.claude` (deep-research 105 agents, study-room audit 45, etc.). *(Codex found)* | Archive out of active paths; delete later only if transcripts suffice | ☐ |

## 4. Automations (recommended)

| # | Item | Recommended action | Decision |
|---|---|---|---|
| 4.1 | **2 paused Codex automations** (`follow-up-monitor`, `weekly-review`) — last ran July 29; dated models, broken/unintended connectors. *(Codex found)* | Delete `follow-up-monitor`; keep `weekly-review` paused only if you still want the concept — say which | ☐ |
| 4.2 | **`plaud-auto-pull` scheduled task** — may compete with Personal Plaud for the same audio inbox. *(Codex found)* | Claude checks which system owns the inbox today and reports back before anything is disabled | ☐ |
| 4.3 | **Hidden `.runtime/preaching-companion-pilot`** instruction files. *(Codex found)* | Claude verifies whether the pilot runtime is still used (it's your private Mac/iPhone pilot), then archives the folder if dead | ☐ |
| 4.4 | **`daily-brief`** task — definition present, briefs are being written (latest Aug 9). | Keep; Claude verifies scheduler registration in passing | ☐ |

## 5. Only you can decide (no default)

| # | Item | The choice |
|---|---|---|
| 5.1 | **Greathouse PHI remediation memory** — sensitive status, pending your trash-emptying + login rotation for 2 weeks. Codex says pick a protected home; Claude says it stays until the pending items are done. | Keep as-is until you empty the trashes, or name a protected place for it now? (And: ready to do the 2 pending items?) |
| 5.2 | **Old product-preference memories** (`swipe-tab-navigation`, `tap-header-goes-home` from the retired song app) | Universal preferences worth keeping, or one-app history to delete? |
| 5.3 | **`weekly-review` Codex automation** (from 4.1) | Redesign it fresh someday, or delete? |
| 5.4 | **Anti-Gravity MCP config variants** (IDE/CLI/backup copies) | Leave alone (Codex and Claude both lean this way) unless you want a connector consolidation pass |

## 6. Deferred to a later phase (both reviewers agree — don't do now)

Project-document reconciliation (LV Zion docs vs the new simple-auth truth), the plugin/MCP/connector usage audit, and any git-history rewriting. Full detail in Codex's sheet, Appendices A–B.

---

**To proceed, reply with any of:** "do everything recommended" · a list of row numbers to approve/skip · answers to §5. Claude applies only approved rows, one writer, verified, and reports back.
