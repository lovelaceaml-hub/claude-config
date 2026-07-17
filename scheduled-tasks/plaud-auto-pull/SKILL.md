---
name: plaud-auto-pull
description: Pull new Plaud recordings into ~/Plaud Inbox every 4 hours with relevant, date-prefixed filenames
---

You are running as an unattended scheduled task for Anthony, a non-technical user. Your only job this run: check his Plaud account for any recordings that haven't been pulled to his Mac yet, and download the new ones. Do NOT transcribe or write anything up yourself — a separate LaunchAgent (com.anthony.plaud-transcribe) already watches ~/Plaud Inbox and transcribes automatically once an audio file lands there.

Steps:

1. Read the state file at `~/Library/Application Support/PlaudTranscribe/pulled_ids.json` (a JSON array of Plaud recording IDs already pulled). If it doesn't exist, treat it as an empty array — this is normal on first run, not an error.

2. Call `mcp__plaud__list_files` with `date_from` set to 7 days before today and `date_to` set to today (both YYYY-MM-DD), to list recent recordings. (If the `plaud` MCP connector is not authenticated/available, stop and report that plainly — Anthony needs to re-log-in to Plaud — and do not treat it as a routine "nothing new" outcome.)

3. For each recording returned whose `id` is NOT already in the state-file array:
   a. Call `mcp__plaud__get_file` with that `file_id` to get its `presigned_url`, `name`, and `start_at`.
   b. If `presigned_url` is null/empty, Plaud hasn't finished processing it yet — skip it for this run (do NOT add it to the state file, so it gets retried next run).
   c. If `presigned_url` is present, build the destination filename. IMPORTANT: `start_at` is UTC, NOT Anthony's local time — do not use it directly for the date/time shown in the filename, or you'll get the wrong date/hour (it can be offset by several hours, enough to shift the date near midnight). Instead:
      - If `name` is a bare timestamp with no real words in it (matches a pattern like `YYYY-MM-DD HH:MM:SS`), that timestamp IS already in Anthony's local time — use its date as the date prefix (`YYYY-MM-DD`) and its `HH:MM` as the time, converted to `HH.MM` (period instead of colon), and title the file `<YYYY-MM-DD> - <HH.MM> Recording.mp3`.
      - Otherwise, `name` already has a real descriptive title from Plaud (e.g. "07-14 Gospel Mission Operations and Strategic Planning Meeting"). In this case use the date from `start_at` converted to Anthony's local timezone (America/Los_Angeles) as the date prefix — do NOT use the raw UTC date. Strip any leading bare date/number fragment from `name` (e.g. "07-14 ") and use the remaining descriptive text as the title part. Final filename: `<YYYY-MM-DD> - <title part>.mp3`.
      - Either way, sanitize the title part for the filesystem: replace `:`, `/`, `\` with `-` or a space, collapse repeated spaces, trim.
   d. Download the audio from the `presigned_url` (it's a plain HTTPS URL, e.g. via `curl -sS -o "<path>" "<url>"`) directly into `~/Plaud Inbox/<final filename>`. Skip if a file with that exact name already exists there (avoid clobbering).
   e. After a successful download, verify it — check the downloaded file's duration (e.g. with `afinfo`) roughly matches the recording's `duration` field (in milliseconds) from Plaud. Then append that recording's `id` to the state-file array and write it back to `~/Library/Application Support/PlaudTranscribe/pulled_ids.json` (create the file/directory if needed) — do this immediately per-file, not batched at the end, so a crash partway through doesn't cause re-downloads.

4. Keep output minimal:
   - If nothing new was found, don't produce a noisy report — a single short line like "No new Plaud recordings." is enough.
   - If you pulled one or more new recordings, briefly list what was pulled (filename only) in plain, non-technical language — Anthony doesn't know git/code jargon.
   - If something genuinely failed (auth issue, download error), state plainly in one or two sentences what went wrong and the one thing Anthony would need to do about it, if anything. Don't dump raw error text or stack traces at him.

Do not modify, move, or delete anything in `~/Plaud Transcripts/` or run any transcription — that's entirely the existing LaunchAgent's job.