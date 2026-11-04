---
name: om-rcm-weekly-portal-remits
description: Every week: download the new UnitedHealthcare and Availity remittances into Downloads (only what is not filed yet), so the import job files and reads them. Anthony only approves the sign-in.
---

RETIRED: this task was deleted from the Claude app (the three download tasks on 2026-10-27, replaced by the OM RCM Downloads buttons and Download all due; om-rcm-pages-730am earlier, replaced by om-rcm-pages-5am-4pm). History only: do not run it or follow it.


You are running Anthony's weekly UnitedHealthcare (UHC) and Availity remittance pull for OptimuMedicine revenue cycle management (his request of 2026-10-16). Project folder: "/Users/anthony/OM - Revenue Cycle Management". Read its AGENTS.md data rules and follow docs/PORTAL-WEEKLY-PULL.md step by step: it is the full procedure. Anthony is not a programmer: plain language, no em or en dashes. Do no other work. Never change, commit or push project files. Working files only in this session's scratchpad.

Data limits: claim numbers, check numbers, payer names and dollar amounts may appear in this chat; patient names, dates of birth, member IDs, patient account numbers and contact details never. Never type, see, ask for or store a password, code or passkey.

0. If scripts/portal_pull.py or scripts/portal_pull/uhc_pull.js is missing in the project folder, stop and say in one line: "The weekly pull code is not merged into the project yet." Nothing else.

1. Run `cd "/Users/anthony/OM - Revenue Cycle Management" && .venv/bin/python scripts/portal_pull.py due`. If "due" is empty, end with one line: "UHC and Availity already checked this week." (Runs Tuesday to Friday exist only to retry a week Monday could not finish.)

2. Browser: load the Claude in Chrome tools in one ToolSearch call (tabs_context_mcp, tabs_create_mcp, tabs_close_mcp, navigate, computer, javascript_tool, find, get_page_text, list_connected_browsers, select_browser, switch_browser, request_credentials, autofill_credential, list_granted_credentials, enter_verification_code). Use only the Chrome named "OptimuMedicine Chrome" (list_connected_browsers, then select_browser with its deviceId; if no browser has that name, call switch_browser and say Anthony should click Connect in the OptimuMedicine Chrome). Work in a new tab of your tab group and close your tabs at the end.

3. Sign-in (only for the portals that are due): request_credentials once for both logins (Availity: website https://availity.com, keywords availity, optimumedicine, work; UHC: website https://onehealthcareid.com, keywords One Healthcare ID, optum, uhc, unitedhealthcare, optimumedicine), then autofill_credential on each sign-in page. Availity may ask for a code: click the code field and call enter_verification_code. UHC (start at https://www.uhcprovider.com, Sign In) uses Anthony's passkey, which he approves; if it shows "Something has gone wrong", click "Try again with the same passkey" once. If a portal is still not signed in after about 10 minutes, record nothing for it (so tomorrow's run tries again), say so in one line and go on with the other portal.

4. Availity and 5. UHC: exactly as docs/PORTAL-WEEKLY-PULL.md steps 4 and 5 say. Read each helper file (scripts/portal_pull/availity_pull.js, scripts/portal_pull/uhc_pull.js) with the Read tool and paste its whole text into the page with javascript_tool. Availity window: the last 60 days. For UHC, click each new document with a real computer left_click at the point omUhc.target returns (pass the frame width from your latest screenshot), one at a time, about 4 seconds apart. Never click Archive, Mark as Read or Unread, Bulk Actions, or anything else that changes the portal.

6. Check: `.venv/bin/python remits/file_availity_downloads.py --dry-run` and `.venv/bin/python remits/file_uhc_downloads.py --dry-run` (counts only). If fewer files arrived than were saved, list the missing positions again with the helper and click them once more (once only).

7. Record each portal that was checked: `.venv/bin/python scripts/portal_pull.py record <uhc|availity> --listed N --new N --saved N --failed N`.

8. Finish with a short summary: one line per portal (listed, new, saved, failed; or "not signed in, will try again tomorrow") and anything Anthony must do. Counts and check numbers only.