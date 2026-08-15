# Section 13 — Credential remediation and recovery record

**Date:** 2026-08-14

**Authority:** Anthony selected option 1, authorizing a separate Section 13
provider-rotation and protected-history remediation pass. Section 14 remains
out of scope.

**Status:** Provider rotation and the authorized 22-file Claude-history rewrite
are complete. Anthony accepted the revoked, local-only active Codex task
transcript copy as a documented boundary rather than risk corrupting the open
task. Fresh Terra and authenticated read-only Opus pass within that accepted
boundary. The reviewed checkpoint is privately backed up.

## Live classification correction

The earlier shape-based classification conservatively called all 14 values
likely credentials. Provider, Keychain, source-context, and live-validity
checks narrowed the actual response:

| Cohort | Fingerprints | Live result | Required action |
|---|---|---|---|
| User-supplied Gemini secrets | `098e04cff50645da`, `7fc2e40fa325b91b`, `82fde17932249e16` | All three initially returned HTTP 200. They mapped to two projects under `alovelace144@gmail.com`; the third was the approved `google-api` Keychain value. | Complete: Anthony confirmed `lovelace.aml@gmail.com` is canonical. A new Generative Language-restricted key was created in `gen-lang-client-0225872942`, streamed directly into Keychain, and verified HTTP 200 at fingerprint `155ae6b652170e0f`. The three old fingerprints now return HTTP 400; both old-owner projects list no active keys. |
| Zoom client secret | `6d8bec7813bde29f` | The historical `zoom-reports` Keychain value powered `/Users/anthony/Automation/zoom_participant_reports.py`. | Complete: Zoom regenerated the secret while preserving Account ID and Client ID. Keychain now matches new compound fingerprint `e959f0d6bc1e1d1a`; OAuth token issuance and the reporting users call pass, and the old secret returns HTTP 400. |
| Zoom identifiers | `6600621584a5d4fc`, `f0c9e3f67d83aafc` | These are the current Client ID and Account ID. They identify the app/account but are not authentication secrets by themselves. | Preserved in Keychain and removed from protected plaintext history. |
| Inactive OpenAI-shaped value | `c2b7a397b7dfcd7c` | The OpenAI models endpoint returned HTTP 401 `invalid_api_key`; no Keychain entry or live dependent was found. | No replacement created; all exact historical copies were redacted. |
| Public Firebase client identifiers | `2fca56033aa02b40`, `8a11f6e6919f4ce2`, `9cc7701491fa87de`, `f8f69354feb0b119` | Public Firebase web `apiKey` values for known client applications. | Correctly left active; redundant protected-history copies were redacted. |
| Google-owned public/provider identifiers | `298dfba719934a51`, `2e74f15634d01b00`, `bc30a45f85056f73` | Google DriveFS telemetry and Google page-data identifiers, not Anthony-controlled secrets. | Correctly left active; redundant protected-history copies were redacted. |

The canonical gcloud account is `lovelace.aml@gmail.com`. Its four visible
projects initially contained five API-key resources, none matching the three
exposed Gemini fingerprints. API Keys API access was enabled during mapping on
`coherent-vim-504700-i6`, `gen-lang-client-0021061670`, and
`gen-lang-client-0225872942`; `digital-analyzer-p9v0l` already allowed listing
but denied the enable request. Service Usage API and API Keys API were later
enabled on old-owner projects `gen-lang-client-0212874117` and
`gen-lang-client-0697161705` solely to enumerate and revoke their exposed keys.

AI Studio rejected the first browser-based replacement attempt as suspicious
and created nothing. A later CLI attempt under the old account generated a
temporary key before Anthony clarified that `lovelace.aml@gmail.com` is the
permanent account. The CLI unexpectedly rendered that temporary key in local
agent tool output despite a narrow format request. It was never installed as
the final dependency and was immediately revoked with its resource; the two
old-owner projects now have no active keys. The permanent key was created with
all command output suppressed and streamed directly into Keychain.

## Exact rewrite result

The value-aware, exact-byte preflight found all 14 fingerprints: 61 literal
occurrences across the same 22 protected local files, totaling 16,943,832
bytes. The count is five higher than the assignment-aware classification
because exact matching also catches repeated Zoom values outside an assignment
expression. This live exact set, not the earlier parser count, controlled the
rewrite.

No broad regular-expression replacement was used. Only the exact 14 confirmed
values were replaced, using provider-and-fingerprint redaction
markers. `settings.local.json`, credentials, Keychain contents, PHI, private
images, active databases, and unrelated files remain protected.

The 22 originals were streamed directly into
`/Users/anthony/.claude/local-recovery/section13-history-pre-redaction-2026-08-14.tar.enc`
with AES-256-CBC, PBKDF2, 600,000 iterations, SHA-256, and a random passphrase
stored only in Keychain service `section13-history-recovery-2026-08-14`. The
archive is mode `0600`, contains exactly 22 verified members, and has SHA-256
`37ee8bec12f7f8c8c9c58be1066576feecbcf385d8344689f1dcf420d1964f07`.
No plaintext archive was materialized.

All 22 rewritten files were prepared before atomic replacement. The 21
applicable JSONL files were validated; the remaining non-JSONL file was
preserved as its native format. The encrypted-archive verifier recovered all 14
fingerprints in memory, found 61 redaction markers in the live files, and found
zero residual exact occurrences. The value-aware live mapper now returns zero
records. The five active configurations return zero Google, OpenAI,
private-key, and Zoom plaintext matches.

The remaining broad-pattern history results are the previously documented
false-positive/synthetic cohort: four Google-shaped fragments in opaque data,
OpenAI word-boundary or fixture text, private-key header references without a
complete PEM body, and placeholder Zoom assignments. None matches the 14
confirmed values.

## Recovery and execution order

1. Resolve Google ownership; create or select the approved replacement, update
   the `google-api` Keychain item, prove its dependent request works, then
   revoke the three exposed Gemini keys and prove each old fingerprint fails.
2. Regenerate the Zoom Server-to-Server OAuth client secret; update only the
   `ZOOM_CLIENT_SECRET` item in Keychain, prove token acquisition and the
   report script work, then prove the old secret fails. Preserve Account ID and
   Client ID unless the provider changes them.
3. Before rewriting history, stream the 22 original files into one AES-256-CBC
   PBKDF2 encrypted archive under the Git-ignored local Claude boundary. Store
   its random recovery passphrase only in Keychain service
   `section13-history-recovery-2026-08-14`, and verify every archived member's
   SHA-256 against the live source without materializing a plaintext archive.
4. Stage all 22 rewritten files, verify exact replacement counts and parseable
   JSONL where applicable, then replace them atomically. Re-scan the protected
   roots and active configurations for the exact values and approved credential
   families.
5. Give only value-free evidence and the reviewed Git diff to fresh Terra and
   authenticated read-only Opus. Reconcile findings, update the canonical plan
   Build log and Section 13 result, commit only named Section 13 files, run
   `backup.sh --push-only`, verify the private remote, and stop before Section
   14.

## Deviations and limitations

- Anthony's account clarification arrived after one temporary old-account key
  had been created. That key was never retained and is provider-revoked.
- The revoked temporary key appeared in this Codex task's local tool output.
  Provider revocation removes its authority, but Codex's application-managed
  task history is outside the authorized 22-file Claude-history rewrite
  boundary. A fresh Terra review correctly found that this means the plan's
  literal “no plaintext keys anywhere” wording is not yet satisfied. Rewriting
  an actively open task transcript risks corrupting or truncating the task, so
  no such expansion was attempted. Anthony explicitly accepted the revoked,
  local-only active-task copy as a documented Section 13 limitation.
- Atomic replacement removes live filesystem plaintext but cannot prove secure
  erasure from APFS snapshots, SSD wear-leveling, or external backups.
- The encrypted recovery archive intentionally preserves the original bytes at
  rest. Recovery requires the separate Keychain item; both are local-only and
  Git-excluded.

There is no remaining provider, Keychain, or authorized protected
Claude-history blocker. Anthony explicitly narrowed the literal
no-plaintext-anywhere acceptance to allow this one revoked, local-only,
app-managed active-task copy because changing it while open risks task
corruption. Fresh Terra and authenticated read-only Opus pass within that
boundary. Reviewed commit `9ba21b1` is contained in private `origin/main`.
