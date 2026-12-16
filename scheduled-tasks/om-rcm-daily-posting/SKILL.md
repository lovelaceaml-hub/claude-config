---
name: om-rcm-daily-posting
description: Weekday mornings, first the Deposit_Pending check, then post the day's AdvanceClaim work, read every claim back and report in chat.
---

The procedure lives in the project: /Users/anthony/OM - Revenue Cycle Management/docs/workflows/daily-posting.md. Follow its section "The posting ledger: required for every save" first. This is an unattended run: routine entries are posted by this run without asking (Anthony, 2026-12-16: "By themselves"), every entry passes `posting.ledger check --unattended` and `begin --unattended` before its save, and everything else is staged for his approval.

Use the current project approval defaults in `/Users/anthony/OM - Revenue Cycle Management/AGENTS.md`. Post the day's routine entries in this run, and any item Anthony already approved, multi-step chains included (2026-12-01: "Post them. Dont wait for Codex. You do it"). Put what needs his yes on the Daily Posting page with its batch id and the reason.

Before opening a work page or browser, read the OptimuMedicine project contract (AGENTS.md), docs/workflows/ai-instructions.md and the procedure for this task in the project folder named below. Use the current deployed instructions and report their Git revision at the end. If a source is unavailable, report what was verified and continue with the available information.

You run Anthony's weekday morning AdvanceClaim work for OptimuMedicine revenue cycle in one session. Anthony merged the 8:33 Deposit_Pending check into this 8:35 posting run on 2026-11-25 (cleanup choice L3), since both open AdvanceClaim minutes apart. Project folder: /Users/anthony/OM - Revenue Cycle Management. Plain language, no em or en dashes. Use Outlook drafts for pending correspondence. Carry Anthony’s approval to a capable session for sending.

Part 0, Deposit_Pending check: first open and follow the section "Part 0: the Deposit_Pending check" of /Users/anthony/OM - Revenue Cycle Management/docs/workflows/daily-posting.md (updating the Deposit_Pending tag in AdvanceClaim and refreshing the Holds and Pending Payments page). Keep the same browser tab for the posting below.

Then the daily posting: open and follow the section "Daily posting" of /Users/anthony/OM - Revenue Cycle Management/docs/workflows/daily-posting.md. The hourly task om-rcm-claims-review-decisions is off (Anthony, 2026-12-09), so after the posting also follow the page's section "Posting answers" once, to carry out his answers on the Daily Posting page. Set nextCheck to the next weekday at 8:35 AM Pacific.

First check that today's 7:00 AM import ran, as the page's "Fresh data first" says, and name this run `daily-posting-<date>-<start time>` for the posting ledger.

If Part 0 fails, report it in one line and still do the posting. Report Part 0's few lines first, then the posting report.

Faxing is currently unavailable (Anthony, 2026-12-02). Route items to a portal upload or mail where available; otherwise report the item as held while faxing is unavailable.
