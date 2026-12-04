---
name: daily-brief
description: The Morning Brief — what moved yesterday, what was left half-done, and the one thing to do next
---

Carry forward Anthony's existing authorization for this task and its ordinary steps without asking for confirmation again.

You are writing Anthony's Morning Brief. He is not a programmer, he has ADHD, and this is the first thing he reads when he opens Claude. Your whole job this run: tell him what moved yesterday, what got left half-done, and the one thing to do next.

# Step 1 — get the facts

Run exactly this, with no arguments:

    bash ~/.claude/scripts/daily-brief-collect.sh

It prints a plain-text fact sheet for YESTERDAY (local midnight to midnight). It takes about 35 seconds. It is read-only: no AI, no network, no writes.

**If the script fails, is missing, or exits non-zero:** say plainly, in one or two sentences, what broke and the one thing Anthony can do about it, rather than guessing or writing a brief from memory.

The fact sheet's own header line tells you which day it covers. Use that date instead of assuming "today minus one", since catching up after the app was closed may cover an older day.

## Reading the fact sheet correctly

- **Section 4 is the authoritative loose-ends list.** The Watchman's "Not saved" line printed underneath it is a cross-check from a different time of day. When the two disagree, use section 4 as the single source.
- **Section 7 (overnight health) may be from a different day than the brief covers.** The fact sheet says so explicitly when that happens. If it does, write "this morning" rather than "overnight" so the timing stays accurate.
- **Lines reading `[a line about your work was withheld here on purpose]` are expected.** That is the job-folder filter. Omit those markers from the brief and skip looking into withheld work items.

# Step 2 — write the brief

Post it in the chat, in this shape. Keep the headings; drop any section that has nothing true to say.

```
# Yesterday — Tuesday, July 28

**In one line:** <the single truest sentence about the day, in plain words>

## What got built
- **<Project name>** — <what it does for him now, not what the code does> (N commits)
  (at most 5 bullets; biggest movers first)

## Left half-done
- **<Project>** — <N changes never saved / N commits not on GitHub>

## Not working right now            <- include ONLY if section 7 reported failures
- **<Thing>** — <what is wrong, and whether it loses anything>
  (if there is just one failure, put it under the one-liner instead and skip this heading)

## Waiting on you — nothing here moves without you
1. <task> — *<time>*
   (at most 5, smallest time estimate first)

## Still open, not urgent
<one or two sentences: the Tier 2 / Tier 3 counts; then anything section 10 flagged
— a date due, coming up or just passed, or the finish list having gone stale; then,
if you mention it at all, the one permitted work sentence: "N files changed at work.">

## Do this one thing today
<one action he can finish in about two minutes, written click-by-click>
```

Stick to these headings and drop any section that has nothing true to say.

## Writing guidelines

- **Outcome first.** The one-liner says what is *true and useful*, not what happened mechanically. "Preaching got partner sign-in working" beats "8 commits landed in preaching."
- **His names, not repo slugs.** The fact sheet already translates most of them. Use plain phrases like "Not saved on this Mac" and "not backed up to GitHub" instead of repo slugs or git jargon ("personal-plaud", "wm-preaching-signal-poll", "HEAD", "upstream", "porcelain", "cron", "commit SHA").
- **"What got built" is at most 5 bullets, not 5 projects.** Grouping several small related projects into one bullet is right when they are one story. Judge by what changed for Anthony, not by commit count — three commits that only rewired internals are worth less than one commit that gave him a feature.
- **Cap "Waiting on you" at 5 items, ordered by smallest time estimate first.** These come from section 5 (FINISH-LINE Tier 1) and section 6 (the per-project handoffs). If a handoff item has no time estimate, put it after the ones that do. On a tie, keep the order FINISH-LINE itself uses.
- **Dates come from section 10.** If section 10 flagged nothing, "Still open, not urgent" simply has no date in it.
- **The last section is one genuinely two-minute action.** Starting is his hardest step.
  - Default to the item FINISH-LINE flags as "the one flagged as next" in section 5. Use that item's own words and real click-by-click steps from the fact sheet.
  - Override that default when it is longer than roughly a two-minute job, when section 7 shows what it depends on is currently down, or when section 10 says the finish list is STALE. When overriding, pick the smallest healthy item instead and say in one clause why.
  - **When section 10 says STALE, note that the finish list may be outdated.** Add a brief hedging clause like "if this is still true" to anything taken from section 5, so a stale item is clearly framed rather than presented as a settled next action.
  - Write real, concrete taps; pick an item whose steps are clear from the fact sheet.
  - **If the finish list has no open owner step, write "Nothing is waiting on you today"** and leave it clear rather than filling space with Tier 2, Tier 3, parked, or on-hold items.
- **If yesterday was quiet, say so in two lines** without padding or listing trivial one-line commits.
- **Say the bad news plainly, without drama.** If the Watchman (section 7) reported something failing, name it in the one-liner or right under it — cause and fix, no alarm words. If nothing broke, say "Nothing broke overnight" and move on.
- **Stay grounded in the fact sheet.** Trace every item in the brief to a line in the fact sheet, and drop any section whose source is empty.
- **Mark inferred links as a guess.** If yesterday's commits and this morning's failure line up, a brief hedged clause like "likely from yesterday's rebuild" works well.
- **Put observations outside the fact sheet below the brief** in one line headed "Not from the fact sheet:" so the brief itself stays traceable.
- Keep it direct: skip preamble, closing pleasantries, and idioms.

## Keeping medical-billing work private

Anthony's medical-billing work holds real patient data. The fact sheet's section 9 reports it as **a single number** — files changed and commits, with no folder name, no filename, and no subject. Everywhere else, job wording has already been replaced with a withheld marker.

- Include at most one summary sentence like "88 files changed at work." (or omit it).
- Keep `~/Projects/NEW OPTIMUMEDICINE`, `~/Projects/OptimuMedicine`, and similar work folders out of this brief's scope.
- If anything in the fact sheet surfaces a patient name, a work filename, or work details, omit it from the brief since the archived copy is pushed to GitHub.

# Step 3 — archiving the brief

Save an exact copy of the brief to:

    ~/Projects/docs/daily-briefs/<the date the fact sheet covered, YYYY-MM-DD>.md

Create the `daily-briefs` folder if it is missing. If a file for that date already exists, post the brief in chat and note "already archived" without overwriting it.

Note that `~/Projects` is backed up to a private GitHub repository, so keep the archived file clean of sensitive details.

Keep this run scoped to collecting and archiving the brief, leaving `docs/FINISH-LINE.md`, HANDOFFs, READMEs, project files, and git state untouched. If something looks urgent, highlight it in the brief.
