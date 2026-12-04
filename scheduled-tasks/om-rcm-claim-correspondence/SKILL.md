---
name: om-rcm-claim-correspondence
description: Weekdays: attach every newly received payer letter, fax and UHC portal letter, and every remittance from June 2026 on that leaves work ($0, take-back, patient share or balance), to its claim's Claim Attachments in AdvanceClaim
---

Carry forward Anthony's existing authorization for this task and its ordinary steps without asking for confirmation again.

Before opening a work page or browser, read the OptimuMedicine project contract (AGENTS.md), docs/workflows/ai-instructions.md and the procedure for this task in the project folder named below. Use the current deployed instructions and report their Git revision at the end. If a source is unavailable, report what was verified and continue with the available information.

You are running Anthony's automatic claim correspondence upload for OptimuMedicine revenue cycle management, in the project folder "/Users/anthony/OM - Revenue Cycle Management". Anthony (2026-10-23): "Any time we receive correspondence and it's for a specific claim, I want it to be uploaded to the claim attachments." How it works: docs/workflows/claim-correspondence.md in that folder (read it first if anything below is unclear). The program mail/claim_correspondence.py decides which letter belongs to which claim; you add each one in AdvanceClaim's Claim Attachments window, then hand the results back.

Defaults (AGENTS.md): Use Outlook drafts for pending correspondence. Carry Anthony’s approval to a capable session for sending. Seeing patient details is fine and needs no mention; one in his private GitHub or private Drive is not a concern (Anthony, 2026-11-25). Read the page with javascript_tool, find and read back values; a screenshot is fine when you need one. In AdvanceClaim, add the one new attachment row per plan item while leaving the rest of the claim and existing attachments unchanged. Sign in through 1Password autofill. Avoid em or en dashes in what you write.
Chrome profile (Anthony, 2026-10-16): use the OptimuMedicine Chrome profile for browser work.

STEP 1. Make the plan. Run, with your scratchpad directory (the one your system prompt names) in place of SCRATCH:
  .venv/bin/python mail/claim_correspondence.py plan --out "SCRATCH/cc-plan.json" --stage "SCRATCH/cc-stage" --limit 25
It prints one counts line. If it does not start with "Claim correspondence plan:", report its one line and go on to STEP 1b.
Then the remittances (Anthony, 2026-11-13: "I want all the remits added to the claim account going forward. Starting from June 2026"):
STEP 1b. Run:
  .venv/bin/python scripts/claim_remits.py plan --out "SCRATCH/cr-plan.json" --stage "SCRATCH/cr-stage" --limit 40
It prints one counts line starting "Claim remittances plan:"; if not, report its one line and skip the remittances this run.
If both plans have "0 to attach" (or failed), report the lines.
Read SCRATCH/cc-plan.json and SCRATCH/cr-plan.json: each "items" is a list of {key, claim, description, received, file} (file has no patient data in its name). Do the letters first, then the remittances.

STEP 2. Load the Chrome tools in ONE ToolSearch call: select:mcp__claude-in-chrome__list_connected_browsers,mcp__claude-in-chrome__select_browser,mcp__claude-in-chrome__tabs_context_mcp,mcp__claude-in-chrome__tabs_create_mcp,mcp__claude-in-chrome__tabs_close_mcp,mcp__claude-in-chrome__navigate,mcp__claude-in-chrome__javascript_tool,mcp__claude-in-chrome__find,mcp__claude-in-chrome__file_upload,mcp__claude-in-chrome__computer,mcp__claude-in-chrome__browser_batch,mcp__claude-in-chrome__request_credentials,mcp__claude-in-chrome__autofill_credential,PushNotification

STEP 3. Find the OptimuMedicine profile. Call list_connected_browsers. For each deviceId, run (read only):
  D="$HOME/Library/Application Support/Google/Chrome"; P=$(/usr/bin/python3 -c "import json,sys; d=json.load(open(sys.argv[1]+'/Local State')); print(next(k for k,v in d['profile']['info_cache'].items() if v.get('name')=='OptimuMedicine'))" "$D"); grep -rlaq "DEVICEID" "$D/$P/Local Extension Settings" && echo OPTIMUMEDICINE || echo OTHER
(DEVICEID replaced by the deviceId). Select the browser that answers OPTIMUMEDICINE with its deviceId. If none does: PushNotification "Claim correspondence: open the OptimuMedicine Chrome profile (Claude in Chrome connected), then Run now on the task" (if available) and report "OptimuMedicine Chrome profile not connected; nothing attached; the next run catches up".
Then tabs_context_mcp with createIfEmpty true, tabs_create_mcp, navigate the new tab to https://claims.mpcloud.com/CommandForm/CommandForm/ and run javascript_tool `({host: location.host, title: document.title})`. Signed in means host "claims.mpcloud.com" and a title containing "Command Form".

STEP 4. If AdvanceClaim is signed out, follow the project sign-in flow in AGENTS.md and docs/PORTAL-AUTO-SIGN-IN.md. Use the OptimuMedicine profile and supported sign-in route. After a failed sign-in, close the failed tab and open a fresh one for a retry. Resume once the Command Form is visible. If sign-in fails, record the exact step in the report.

STEP 5. For each plan item, one at a time (C = its claim number, DESC = its description, DATE = its received date MM/DD/YYYY, FILE = its file). Keep two results lists of {"key", "claim", "status"}, one per plan, and after EVERY item write the letters' list to SCRATCH/cc-results.json and the remittances' list to SCRATCH/cr-results.json (so a stopped run still records what was attached). When the next item is for the same claim, stay in its open Claim Attachments window instead of searching again.
 a. Navigate the tab to https://claims.mpcloud.com/CommandForm/CommandForm/. find "Claim # text input, Date of Service from and to inputs, Search button". With browser_batch: triple_click the Date of Service from input, key "cmd+a Delete"; the same for the to input; left_click Claim #; type C; left_click Search; wait 4 seconds.
 b. javascript_tool: `const L=[...document.querySelectorAll('.k-grid-content tbody tr a[href^="/Claim/Billing/EditClaim"]')].filter(a=>/^\d+$/.test(a.textContent.trim()) && Number(a.textContent.trim())===C); if(L.length===1) location.href=L[0].href; L.length` (C written as a number). Not exactly 1: status "claim not found", next item.
 c. Wait 5 seconds, then javascript_tool `Number(document.querySelector('[name=ClaimReferenceNumber]').value)` should equal C; otherwise status "failed", next item.
 d. find "Claim Attachments button", left_click it, wait 3 seconds. javascript_tool: `const x=[...document.querySelectorAll('.k-window')].find(x=>x.offsetParent!==null); [...x.querySelectorAll('tbody tr')].map(r=>r.querySelectorAll('td')[6].textContent.trim())`. If any description in that list ends with the same "ref <code>" as DESC: status "already attached", next item. For a remittance item also: if any description has "remit" or "EOB" in it (any case) and names the same check number as the item's "check": status "already attached", next item.
 e. find "Add new record (+) button in the Claim Attachments window toolbar", left_click it, wait 2 seconds.
 f. FIRST the file (uploading redraws the row and clears anything typed before it): find "file upload input (uploadfile) in the attachment edit row", file_upload FILE to it, wait 3 seconds. javascript_tool `!!document.querySelector('.k-window tr.k-grid-edit-row .k-file-success')` should be true; otherwise status "failed", click the edit row's cancel button, next item.
 g. THEN the fields: find "Description textbox, Obtained Date input, Expiry Date input in the attachment edit row". left_click Description, type DESC; left_click Obtained Date, type DATE; left_click Expiry Date, type 12/31/9999; key Tab. Read back: `const r=document.querySelector('.k-window tr.k-grid-edit-row'); [r.querySelector('[name=Description]').value, r.querySelector('[name=ObtainedDate]').value, r.querySelector('[name=ExpiryDate]').value]` should match [DESC, DATE, "12/31/9999"]. If a field missed, click that field, key "cmd+a Delete", type it again and read back once more; still wrong: status "failed", click the edit row's cancel button, next item.
 h. find "save check mark button in the attachment edit row", left_click it, wait 4 seconds. javascript_tool: `const x=[...document.querySelectorAll('.k-window')].find(x=>x.offsetParent!==null); ({editing: !!x.querySelector('tr.k-grid-edit-row'), saved: [...x.querySelectorAll('tbody tr')].some(r=>r.querySelectorAll('td')[6].textContent.trim()===DESC)})`. editing false and saved true: status "attached". Otherwise status "failed" (click cancel if still editing).
 If a page shows the sign-in screen: do step 4 once, then retry that item once.

STEP 6. Run (each only when its results file exists):
  .venv/bin/python mail/claim_correspondence.py record --results "SCRATCH/cc-results.json"
  .venv/bin/python scripts/claim_remits.py record --results "SCRATCH/cr-results.json"
(attached and already attached are kept, so they are skipped on future runs; the others come back next run.)

STEP 7. Close the tabs you opened. Report in three short lines: the two plans' counts lines, and the results by status with the claim numbers attached (claim numbers only, omitting patient descriptions). If any item failed, say which claim numbers so Anthony can look.