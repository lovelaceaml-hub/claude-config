# Claude Config — the rules that govern every project

## Quick links

- **Website:** none — this is a backup that runs from Terminal on this Mac
- **Status:** Live
- **Backs up to:** [claude-config](https://github.com/lovelaceaml-hub/claude-config) (this folder), [claude-skills](https://github.com/lovelaceaml-hub/claude-skills) (the skills folder), and [projects-index](https://github.com/lovelaceaml-hub/projects-index) (the master project list)
- **Docs:**
  - [User Manual](docs/USER-MANUAL.md) — how to use it
  - [Setup Guide](docs/SETUP-GUIDE.md) — how to get your rules back on a new Mac
  - [Creation Guide](docs/CREATION-GUIDE.md) — how it was built
  - [All documents →](docs/)

---

## What this is

This folder is Claude's brain. It holds the standing rules that every Claude
session on this Mac follows before it writes a single line of code for any of
your 25 projects:

- **`CLAUDE.md`** — your standing instructions. That you're not a programmer, that
  Claude handles all the git and GitHub work, that every project gets backed up
  and documented. This one file shapes every session.
- **`skills/`** — 13 skills: deep knowledge about your church apps, your Mac's
  quirks, how to write education recaps, how to talk in your church's voice.
- **`projects/*/memory/`** — Claude's memory notes about each project.
- **`settings.json`** — your Claude Code preferences.

Until now, none of `CLAUDE.md` had a copy anywhere. If this Mac had died, the
apps would have survived on GitHub — but the rules that make Claude work *your
way* would have been gone, and you'd have had to teach it all over again.

## Backing up

Everything above is saved to two private GitHub repos. To save your latest
changes, open Terminal and paste this:

    ~/.claude/backup.sh

That's the whole thing. It's safe to run as often as you like — if nothing has
changed, it says so and does nothing. Or just ask Claude to back up your rules
and it will run it for you.

## One thing deliberately left out

`settings.local.json` is **not** backed up. It contains a live Zoom password in
plain text, and anything put into GitHub is very hard to remove afterward. See
the [Creation Guide](docs/CREATION-GUIDE.md) for the full list of what's
excluded and why.
