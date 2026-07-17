# Setup Guide — getting your rules back on a new Mac

This is the document that makes the backup worth having. Follow it if this Mac
dies, is replaced, or is wiped.

## The short version

**Install Claude Code, then ask it:** *"Restore my Claude rules from my
claude-config and claude-skills repos on GitHub."*

Claude can read this guide and do the rest itself. Everything below is for the
case where you'd rather do it by hand, or Claude needs the exact steps.

---

## Step 1 — Install Claude Code

Install Claude Code on the new Mac and sign in with your Anthropic account
(`alovelace144@gmail.com`). Open it once and close it. This creates the empty
`~/.claude` folder that your rules are about to fill.

## Step 2 — Install the GitHub tool and log in

Open **Terminal** (press `Cmd+Space`, type `Terminal`, press Return). Paste:

    brew install gh

Then log in:

    gh auth login

Choose **GitHub.com** → **HTTPS** → **Login with a web browser**. Copy the code it
shows you, press Return, and paste the code into the browser page that opens.
Sign in as **`lovelaceaml-hub`** (the email is `lovelace.aml@gmail.com`).

## Step 3 — Bring back your rules

Paste this whole block into Terminal at once, then press Return:

    cd ~/.claude
    git init
    git remote add origin https://github.com/lovelaceaml-hub/claude-config.git
    git fetch origin
    git checkout -f main

This puts back `CLAUDE.md`, your settings, Claude's memory notes, and this
documentation.

## Step 4 — Bring back your skills

Paste this:

    git clone https://github.com/lovelaceaml-hub/claude-skills.git ~/.claude/skills

That's your 13 skills — the church apps, the Mac quirks, the education recaps,
your church's writing voice.

## Step 5 — Check it worked

Paste:

    ls ~/.claude/CLAUDE.md && ls ~/.claude/skills/ && ~/.claude/backup.sh

You should see `CLAUDE.md`, a list of skill folders, and the backup script
reporting **"Done. Everything is safely on GitHub."**

Now start Claude Code and ask it something about one of your projects. If it
already knows you're not a programmer and that it handles the git work, your
rules are back.

---

## What does *not* come back, and why that's fine

**Your permission allowlist (`settings.local.json`).** Deliberately not backed up
— it contains a live Zoom password in plain text. The only cost is that Claude
will ask permission for a few things it used to do silently. It rebuilds itself
as you approve things.

**Your plugins.** They reinstall themselves automatically from `settings.json`.

**Your old conversations.** Gone, on purpose. They were private and enormous.
Claude's *memory notes* — the durable conclusions from those conversations — do
come back, and they're the part that mattered.

**Your projects themselves.** They're not in here. Each of your 25 projects is
its own private repo. First get the master list back:

    cd ~
    mkdir -p Projects && cd Projects
    git init
    git remote add origin https://github.com/lovelaceaml-hub/projects-index.git
    git fetch origin
    git checkout -f main

That restores `~/Projects/README.md`, which lists every project and its link.
Then clone whichever you need:

    gh repo clone lovelaceaml-hub/<project-name>

Or just ask Claude to clone them all.

## Things that will need redoing by hand

These live on your Mac outside `~/.claude`, so a new Mac won't have them:

- **Keychain secrets** — the `zoom-reports` and `google-api` entries.
- **The background jobs** — the Plaud transcription watcher and the AI usage
  collector. Their setup steps are documented in their own project folders.
- **Chrome extensions** — Video Transcriber and Website to Word must be loaded
  into Chrome again.

Ask Claude to walk you through these; the instructions are in the relevant
projects' docs.
