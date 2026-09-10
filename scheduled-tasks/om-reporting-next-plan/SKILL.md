---
name: om-reporting-next-plan
description: Sunday 11am: Anthony picks which of the three adjudicated plans for OM Reporting Base gets built first.
---

Anthony asked on Friday 2026-08-28 to be reminded now to choose what gets built next on OM Reporting Base. Your job this run is to put the choice in front of him, not to build anything.

PROJECT
/Users/anthony/Projects/NEW OPTIMUMEDICINE/NEW NEW NEW REPORTS
This is Anthony's day job: he is the incoming Revenue Cycle Manager over the billing department of an air and ground ambulance company doing roughly $1.2M a month. The folder is PHI-bearing. Read the governing skill `optimumedicine-billing` first, then these three files:
  /Users/anthony/Projects/NEW OPTIMUMEDICINE/NEW NEW NEW REPORTS/docs/REVIEW-2026-08-29-adjudication.md
  /Users/anthony/Projects/NEW OPTIMUMEDICINE/NEW NEW NEW REPORTS/docs/HANDOFF-OM-REPORTING-BASE.md
  /Users/anthony/Projects/NEW OPTIMUMEDICINE/NEW NEW NEW REPORTS/docs/PLAN-DASHBOARD-V2.md

WHERE THINGS STAND
The v2 plan is complete and shipped. On 2026-08-28 seven independent adversarial reviewers attacked the system across Codex, Antigravity and Claude, and Claude Fable adjudicated their findings. That adjudication is the first file above and it is the authority: it already refuted or downgraded the findings that did not survive a reading of the real code. Do not re-derive it, and do not re-open findings it accepted or refuted.

Its verdict in one line: every number in the workbook is arithmetically right, but four figures are mislabelled, two PHI guard holes could put patient data on GitHub, and about $2.9M of the $7.84M open AR is cash already received and not yet posted.

It proposes three plans, already ordered:
  1. PLAN-TRUE-LABELS. Renames resolved dollars, removes or relabels the misleading Trends change columns, adds a FILING-UNVERIFIED flag, says "since date of service" on the over-90 tile. No new data needed. About 20 minutes of Anthony's time.
  2. PLAN-GUARDS-FAIL-CLOSED. Fixes the two PHI guards, adds balance drift to the V9 gate, a vanished-claims threshold, a shared build lock, a disk preflight, a staleness signal that survives a paused OneDrive, log hygiene, checker and test hardening, and one coherent weekly routine in the pull guide. No new data needed. About 30 minutes of Anthony's time.
  3. PLAN-CASH-AND-PAYER-YIELD. The biggest prize: a cash application sheet, a payer scorecard on one basis, and a denial queue, built on the Payments and ClaimFinancials reports already on disk. Surfaces the $2,887,586.73 of unposted payments and the 1,036 unworked payments. The weekly pull grows from one export to three. About one hour of Anthony's decisions.

WHAT TO DO THIS RUN
Give Anthony a short reply in the ADHD style his shared policy requires: the choice on the first line, then the three plans at one line each with the number that makes each one matter, then the recommendation in one sentence. The adjudication recommends plan 1 first because it is cheap and removes a live misreading risk, then 2, then 3; say so, and say plainly if reading the current state changes that.

Also remind him of two things that are his alone and still open:
  - Gate G2: four blank vendor menu paths in docs/PULL-GUIDE.md, at lines 79, 110, 132 and 157.
  - The standing caution in the handoff: until the PHI guards are fixed, commit only with a clean working tree.

Do not write the plan and do not start building. If he picks one, THEN draft it into the project's docs folder, get it attacked by a read-only reviewer, and finish with the mandatory Steps versus Full project question from the `steps` skill.

Three decisions are already settled and must not be reopened: claim 06181's date of service is a keying error making it collectible rather than a write-off, the whole 2020 line of enquiry is closed, and Gate G1 on the payer map was approved on 2026-08-28.