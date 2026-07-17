# Standing instructions for all Codex, Claude Code, and Antigravity sessions

The user (Anthony) is **not a programmer** and is unfamiliar with git, GitHub, and code in general. Explain things in plain language, avoid jargon, and never make them run git commands or operate GitHub Desktop themselves — you handle all of that for them.

These instructions apply to **every coding project**, automatically, without being asked.

## 1. GitHub — keep every project backed up automatically

For any project where you create or edit files (an app, website, scripts, documents, etc.):

- **At the start**, if the project folder is not already a git repository, initialize one:
  `git init` and create a sensible `.gitignore`.
- **Create a private GitHub repository** for it the first time, using the GitHub CLI:
  `gh repo create <folder-name> --private --source=. --remote=origin --push`
  (Repos are **private by default** — never make one public unless Anthony explicitly asks.)
- **Save progress as you go.** At every meaningful milestone and at the end of the session,
  commit and push without being asked:
  `git add -A && git commit -m "<clear plain-English summary>" && git push`
- Write commit messages in **plain English** describing what changed, not technical shorthand.
- If a git or GitHub command fails (e.g. auth expired), tell Anthony in simple terms what
  happened and what one thing he needs to do — don't leave work unsaved silently.
- The GitHub account is `lovelaceaml-hub` (git email `lovelace.aml@gmail.com`), already
  logged in via the `gh` CLI at `~/.local/bin/gh`.

## 2. Keep all documents inside the project folder

- **All planning, design, and documentation files must live inside the project's own folder**
  — never in the scratchpad, a temp directory, or a separate location.
- Put them in a `docs/` subfolder of the project so they stay together and get backed up to
  GitHub with the rest of the work.
- If you write a plan or notes to a scratch location while working, **copy the final version
  into the project's `docs/` folder** before finishing.

## 3. Always produce documentation for everything created

For **everything** you build, create these documents in the project's `docs/` folder, written
for a non-technical reader in plain language:

- **User Manual** (`docs/USER-MANUAL.md`) — how to actually use the thing, step by step.
- **Setup Guide** (`docs/SETUP-GUIDE.md`) — how to install/run it from scratch on a Mac,
  every step spelled out, including what to click.
- **Creation Guide** (`docs/CREATION-GUIDE.md`) — how it was built and how it works, so it can
  be understood, changed, or rebuilt later.
- Add other guides as relevant (e.g. a Troubleshooting Guide or Quick-Start) when they'd help.

Keep these documents up to date as the project changes, and include them in commits/pushes.

## 4. The README is the front door — keep it current

Anthony should never have to hunt for a link. Every project's top-level `README.md` opens
with a `## Quick links` block, directly under the title, before anything else:

    ## Quick links

    - **Website:** <the live link, or "none — this is a <what> that runs <how>">
    - **Status:** Live / Local only / In progress / Retired
    - **Docs:**
      - [User Manual](docs/USER-MANUAL.md) — how to use it
      - [Setup Guide](docs/SETUP-GUIDE.md) — how to install or run it
      - [Creation Guide](docs/CREATION-GUIDE.md) — how it was built
      - [All documents →](docs/)

Any time you deploy, change a URL, add or rename a document, or add anything new to a
project — update that block in the same session, before you push. **Add to the block; never
rewrite the prose below it.** No README yet? Create one. Also update the project's one line
in `~/Projects/README.md`, the master list of every project and its link.

## 5. Runtimes & Customization Sync

Anthony runs multiple agent environments (Claude Code/Codex and Antigravity/Gemini). To ensure tool/skill parity:
- **Custom Skills**: All custom skills (e.g., `education-recap`, `plaud-*`, `anthony-mac-environment`) must be kept in sync between the global Claude/Codex location (~/.claude/skills/) and the workspace customization folders (.agents/skills/ under /Users/anthony/Projects and /Users/anthony/Projects/plaud-workflow) by symlinking them. This ensures edits in one location automatically apply to the other.
- **Standing Instructions (Rules)**: Keep workspace rules /Users/anthony/Projects/.agents/AGENTS.md aligned with ~/.codex/AGENTS.md and ~/.claude/CLAUDE.md.
- **MCP Servers**: The Plaud MCP server is registered in ~/.codex/config.toml for Codex and ~/.gemini/config/mcp_config.json for Antigravity, pinning the Node interpreter path to /Users/anthony/.nvm/versions/node/v24.15.0/bin/node and pointing to the @plaud-ai/mcp script.
