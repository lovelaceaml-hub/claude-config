# Creation Guide — how this backup was built and why

Written July 16, 2026. This explains the decisions, not just the mechanics, so
the reasoning survives even if the details change.

## The problem

`~/.claude` is the folder Claude Code keeps its configuration in. On this Mac it
had grown into something important: the standing instructions (`CLAUDE.md`), 13
hand-built skills, and Claude's memory notes about 25 projects.

Every project was backed up to GitHub. The *rules that built them* were not.
If this Mac had died, the apps would have survived and the way of working would
have died with it.

One correction to the original assumption: the **skills were already backed up**
(`~/.claude/skills` had quietly been its own git repo, pushed to `claude-skills`,
since July 12). The genuinely unprotected files were `CLAUDE.md`, `settings.json`,
the Plaud task, and the memory notes.

## The hard part: this folder is full of private things

You can't just back up `~/.claude`. It's 323 MB, and most of it must never reach
GitHub:

- `projects/` — **310 MB of conversation transcripts**. Every discussion, including
  the household finances work.
- `history.jsonl`, `sessions/`, `shell-snapshots/` — records of what was typed.
- `settings.local.json` — **contains a live Zoom client secret in plain text**
  (found during this work, inside a permission rule on line 25).

So the whole job was really about *exclusion*, not inclusion.

## Decision 1: an allow-list, not a block-list

`.gitignore` normally lists what to *skip*. This one ignores **everything** on the
first line, then invites back specific files:

    /*
    !/CLAUDE.md
    !/settings.json
    ...

Why: a block-list has to be right forever. Claude Code updates and invents new
files; the day someone forgot to block a new token file, it would land on GitHub
permanently. With an allow-list, a new file has to be *deliberately invited*.
The failure mode flips from "private data leaks" to "something useful isn't
backed up yet" — which is recoverable and obvious.

The memory notes needed a stair-step, because git can't re-include a file whose
parent folder is excluded. Hence descending one level at a time:

    !/projects/
    /projects/*
    !/projects/*/
    /projects/*/*
    !/projects/*/memory/

That reaches the small `memory/` folders while leaving the transcripts beside
them excluded.

**A bug worth remembering:** the first version used end-of-line comments —
`!/CLAUDE.md   # the standing instructions`. Git doesn't support those. It read
the whole thing as a filename containing `#`, matched nothing, and silently
produced a backup **with no `CLAUDE.md` in it** — the one file this project
exists for. Caught by a dry run before any commit. Comments in `.gitignore` must
sit on their own line.

## Decision 2: verify before committing, not after

Nothing was committed until a dry run listed every file that would be included
(57: four config files and 53 memory notes) and a scan checked their contents for
password-shaped text. Once something is in git history, removing it is genuinely
hard — the check has to come first.

That scan turned up a Firebase key (`AIza...`) in the prayer-app memory note. It
was left in: Firebase *web* API keys are public by design and this one already
ships inside the app at `lv-wm-prayer.web.app`. Not every key is a secret.

## Decision 3: leave `settings.local.json` out entirely

It could have been redacted and included. It wasn't, because a redacted secrets
file invites someone to "restore" the real one later. It's also machine-specific
and rebuilds itself. The cost of losing it is a few extra permission prompts.

The Zoom secret itself is a separate matter — it's still sitting in that file on
this Mac and should be rotated and moved to the Keychain.

## Decision 4: the same gap existed one folder over

Pushing the first version of these docs failed with "not a git repository" —
from `~/Projects`. That folder was never a repo. All 25 projects inside it back
themselves up individually, which made the container look covered, but
`~/Projects/README.md` — the master index of every project, the front door
CLAUDE.md section 4 exists to protect — had no copy anywhere.

It's now the `projects-index` repo, using the same allow-list shape: ignore
everything (including all 25 project folders, which must stay out — a repo
nested in a repo records a broken pointer), invite back only `README.md`.

Worth noticing *why* both gaps survived so long: the backup rule is written
per-project, and neither of these folders looks like a project. Anything that
isn't a project doesn't get asked the backup question.

## Decision 5: three repos, one command

The skills folder already had its own repo and its own history, worth keeping.
A git repo inside another git repo doesn't back up properly — the inner one is
recorded as a broken pointer. Options were a submodule (fragile and confusing),
merging the histories (destroys the skills repo), or two repos.

Three repos won, and `backup.sh` hides the seam: it commits and pushes all of
them, so the split never has to be thought about.

The script pushes even when there's nothing new to commit, because the two are
different failures — an earlier run might have saved locally but failed to reach
GitHub (wifi off, login expired). "Nothing to commit" must never be mistaken for
"safely on GitHub."

## The layout

    ~/.claude/
      CLAUDE.md               <- the standing instructions. The point of all this.
      .gitignore              <- the allow-list. The safety mechanism.
      backup.sh               <- saves all three repos
      settings.json           <- preferences (verified clean)
      settings.local.json     <- NOT backed up (Zoom secret)
      README.md, docs/        <- this documentation
      scheduled-tasks/        <- the Plaud auto-pull definition
      projects/*/memory/      <- Claude's memory notes (backed up)
      projects/*/*.jsonl      <- transcripts (NOT backed up, 310 MB)
      skills/                 <- separate repo: claude-skills

## If you change this

- **Adding a file to the backup?** Add a `!` line to `.gitignore`, on its own line,
  then run `git add -A --dry-run` in `~/.claude` and read the list before
  committing.
- **Never invite `settings.local.json` in** while it holds the Zoom secret.
- **Never invite `projects/*/*.jsonl` in.** That's the transcripts.
