# Gemini helpers for Codex and Claude

Both leads can invoke the installed Antigravity CLI directly. Anthony does not need to switch apps or run a terminal command. This uses Antigravity's existing signed-in model access, not a new Gemini API key.

## Choosing the model

Verified with `agy models` on November 16, 2026:

- Routine work: `gemini-3.8-flash-low` or `gemini-3.8-flash-medium`.
- Harder analysis or independent review: `gemini-4-argon-medium` or `gemini-4-argon-high`.
- Also available in the Antigravity model list: Gemini 4 Hydrogen, with `gemini-4-hydrogen-low`, `gemini-4-hydrogen-medium`, `gemini-4-hydrogen-high` and `gemini-4-hydrogen-xhigh`. Its availability does not change the current Flash/Argon routing defaults.
- Pin the model explicitly. Never use Sonnet, Terra, or another provider model through this route. Do not silently replace a requested model.

## Launching a bounded helper

Run from the exact authorized checkout. For edits, use an isolated branch or worktree. The lead supplies a complete task brief, shared short helper rules, allowed files, current commit, completion checks and full-suite restrictions. Keep the lead's current session responsible for inspecting results and delivering.

```sh
nice -n 19 /Users/anthony/.local/bin/agy \
  --model gemini-3.8-flash-low --mode plan \
  --print-timeout 60s \
  --output-format json \
  --print 'Read-only bounded task and complete helper brief here.'
```

For explicitly authorized edits, choose `--mode accept-edits` in the isolated checkout. Do not globally bypass permissions. Use an appropriate finite timeout, inspect the returned status and denied actions, and report failure instead of treating empty output as completion. Do not retry a consequential action without inspecting its state.

## Cloud and local boundaries

The installed CLI advertises `--remote-agent`, but the verified runtime rejects its combination with `--print`: `--remote-agent does not support --print yet`. Do not claim unattended remote Antigravity delegation works through that combination. Prefer a supported provider cloud task for heavy or long work. Use `agy --print` for small foreground tasks that need the Mac checkout; keep it throttled and within the seven-local-agent cap. Model inference goes to the provider, while the helper and file tools run on the Mac.

## Automatic routing

Both leads assess Gemini during planning and automatically delegate suitable bounded research, independent analysis, routine implementation or focused review when it adds capacity or an independent opinion. Anthony does not need to request Gemini each time. Trivial questions stay with the lead, and completed work is not duplicated. The per-prompt routing hook surfaces Gemini capacity separately from Claude and Codex, including stale or expired readings. For low-allowance overflow, preserve the order Copilot, Antigravity, then authorized API overflow. Before substantial work, inspect fresh supported usage. The collector's November 16 Antigravity windows were marked expired, so their displayed zero did not prove spare capacity. A successful small check establishes current access, not a remaining quota.

Copilot's automatic code-review hook still uses Luna by default. This setup adds Gemini as a callable helper and overflow destination; it does not replace that review default. If Gemini is unavailable, the lead follows the next authorized route and reports the concrete limit without asking Anthony to run the terminal.

## Verification

A bounded November 16, 2026 call using `gemini-3.8-flash-low` returned status `SUCCESS` and the exact response `AGY_GEMINI_READY`. No task tools were requested. This verifies the existing sign-in and model access. Argon was present in the live model list, but no Argon inference check was needed.

The CLI warns that plan mode has no effect when slash command expansion is disabled. The recipe above therefore keeps plan mode without combining it with `--disable-slash-commands`. Plan mode is guidance, not a substitute for a bounded brief and checking denied actions and results.

Automatic delegation was made mandatory on November 16, 2026. It remains lead-directed task selection, not an independent background dispatcher. Both coding runtimes use the existing trusted routing hook; no new hook definition or account permission is needed.

## Separate Gemini CLI: current access limitation

The separate `gemini` command is installed, version 0.53.1. Its configured authentication is `oauth-personal`, but a live November 16 model-selection attempt failed with error #3501, no valid product license. No model was verified usable through that sign-in. This supersedes the earlier configuration-only check.

Google's May 19 announcement states that personal, AI Pro and AI Ultra Gemini CLI access ended June 18, 2026. Gemini CLI remains supported for qualifying Gemini Code Assist Standard/Enterprise licenses and paid API access. Installed model names or old model-selection documentation are not evidence of this account's entitlement.

Codex and Claude automatically use the verified Antigravity `agy` route for suitable Gemini tasks and overflow. Do not alias over or replace the vendor `gemini` executable. Do not repeatedly retry the blocked CLI, change account settings, obtain a new license or switch to an inherited API key silently. The independent CLI may be added later if a supported entitlement and successful model check establish access. Existing plan-covered routes remain first.

Official source: https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/
