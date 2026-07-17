# User Manual — Claude Config backup

This explains how to use the backup. It assumes you know nothing about git, and
you don't need to.

## The one thing to remember

Open Terminal and paste this, then press Return:

    ~/.claude/backup.sh

You'll see something like:

    Backing up your Claude rules...

      Skills : nothing new to save
      Skills : uploaded to GitHub ✓
      Rules  : saved your latest changes
      Rules  : uploaded to GitHub ✓

    Done. Everything is safely on GitHub.

That's it. **"Done. Everything is safely on GitHub."** is the line you're looking
for. Anything else, read on.

You can also just say to Claude: *"back up my rules"* — it'll run the same thing.

## When to run it

Run it whenever Claude changes how it works for you:

- It writes a new skill, or updates one.
- You give it a new standing instruction (a change to `CLAUDE.md`).
- It says it saved something to memory.
- Any time you feel like it. Running it too often costs nothing.

Claude should do this for you automatically at the end of a session. This script
is your safety net for when it forgets.

## What the messages mean

| What you see | What it means |
|---|---|
| `nothing new to save` | Nothing changed since last time. Normal and fine. |
| `saved your latest changes` | It found new work and recorded it. |
| `uploaded to GitHub ✓` | It's safely off this Mac. **This is the one that matters.** |
| `could not reach GitHub` | Your work is saved on this Mac but **not** on GitHub yet. See below. |

## If it says "could not reach GitHub"

This almost always means your GitHub login expired. Your work isn't lost — it's
saved on this Mac, just not uploaded yet.

Paste this into Terminal:

    ~/.local/bin/gh auth login

Follow the prompts (choose **GitHub.com**, then **HTTPS**, then log in through the
browser). Then run `~/.claude/backup.sh` again. It'll catch up on everything it
missed.

If that doesn't work, just tell Claude what the screen said and it'll sort it out.

## Where your rules actually live

Three private repositories on GitHub, all under your `lovelaceaml-hub` account:

- **[claude-config](https://github.com/lovelaceaml-hub/claude-config)** — your standing
  instructions (`CLAUDE.md`), settings, and Claude's memory notes.
- **[claude-skills](https://github.com/lovelaceaml-hub/claude-skills)** — your 13 skills.
- **[projects-index](https://github.com/lovelaceaml-hub/projects-index)** — the master
  `~/Projects/README.md` listing every project and its link.

They're separate for historical reasons, and you don't have to care —
`backup.sh` handles all three. All are **private**. Nobody can see them but you.

## What is *not* backed up, on purpose

Your conversation transcripts, login tokens, and caches are all deliberately
excluded — they're private, huge, and useless on a new Mac. Also excluded:
`settings.local.json`, because it holds a live Zoom password in plain text.

The full reasoning is in the [Creation Guide](CREATION-GUIDE.md).

## If this Mac dies

See the [Setup Guide](SETUP-GUIDE.md) — that's the one that gets everything back.
