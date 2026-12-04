---
name: om-rcm-pages-5am-4pm
description: Refresh Anthony's four private OptimuMedicine RCM pages (Posting and Deposits, Report Download Tracker, Claims Worked, Trip Billing Findings); Daily Worklist, Claims to Work and RCM Scorecard retired and Payer Invoices folded into Holds on 2026-11-25
---

Carry forward Anthony's existing authorization for this task and its ordinary steps without asking for confirmation again.

You are refreshing Anthony's private OptimuMedicine RCM pages. Plain language, no em or en dashes. Use Outlook drafts for pending correspondence. Carry Anthony’s approval to a capable session for sending.

Open and follow every instruction in /Users/anthony/.claude/scheduled-tasks/_merged-parts/om-rcm-pages-before-2026-11-25.md (the text below its front matter is this task's full prompt as it was until 2026-11-25), with these changes from Anthony's cleanup choices O4 and O5 of 2026-11-25 (one home for the claim worklist: the Claims Review page and Claims Worklist.xlsx; one scorecard: the RCM Report and the SharePoint Scorecard page):

- Before step 1 (the heavy page builds), read `sysctl -n vm.loadavg`. If the 1-minute load is above 50, report the load and the top 3 non-AI processes in one line and defer building to the next run. Run every build with `nice -n 19`.
- Skip step 0b and step 3 entirely: the Daily Worklist page is no longer built or published. Leave https://claude.ai/artifact/EndFNjysjBHoCZgdzq14Am as last published.
- Skip step 2b entirely: the RCM Scorecard page (https://claude.ai/artifact/6Yr3NEgXAaZq8vhbti89oH) is no longer refreshed. Skip scripts/scorecard_dashboard.py and that artifact's store.
- In step 2, skip publishing the work page (Claims to Work, https://claude.ai/artifact/EvzerKBfmudxQXDLgufLC8), even though step 1 still writes work.html. Publish posting, tracker, worked and trips.
- In step 1, skip the Payer Invoices build, and in step 2 skip publishing invoices: Anthony folded that page into Holds and Pending Payments on 2026-11-25 (Pages Review card A6), its link https://claude.ai/artifact/MXfEtkgzaRNRAjDp2EgFG5 is deleted, and the Holds refresh (task om-rcm-daily-posting, Part 0) builds and publishes it as the Payer invoices tab.
- In step 2, Claims Worked is published with its figures beside it (since 2026-11-25, Pages Review cards A1 and A2): the build writes worked.html and worked-data.js, and the publish to https://claude.ai/artifact/GFFW3oRqtWEkETi75PtYC1 passes file_path ".../om-rcm-pages/worked.html" with files {"worked-data.js": "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages/worked-data.js"}. Include worked-data.js alongside worked.html. If the build line has no "(page ..., data ...)" part (older code that wrote the whole page without worked-data.js), publish the page alone as before, without files.
- Step 0 (the pages gate check) and step 3b (pages gate mark) stay.
- Last, the home page OM RCM Pages (https://claude.ai/artifact/5A34hpsaxHbb127AGZSqeY): run `git -C "/Users/anthony/OM - Revenue Cycle Management" fetch -q origin main && git -C "/Users/anthony/OM - Revenue Cycle Management" show origin/main:scripts/page_links.py | nice -n 19 python3 - home "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages"` (it uses the page list as merged on main, even when the project folder holds unsaved work), which writes home.html in that folder. If home.html differs from home.last.html there (or home.last.html does not exist yet), publish it in place: Artifact action "read" with that url first, then publish with that url and file_path "/Users/anthony/Library/Application Support/Anthony/om-rcm-pages/home.html", then copy home.html to home.last.html in the same folder. If it is identical, publish nothing and say "home page: unchanged". Update the existing artifact in place.

Finish with one short line per page published or skipped.