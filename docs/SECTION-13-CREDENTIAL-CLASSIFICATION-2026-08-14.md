# Section 13 — Protected Claude history credential classification

**Date:** 2026-08-14

**Original scope:** Read-only classification of credential-shaped candidates
in local Claude history, transcript, and tool-result storage. At this
classification checkpoint, no provider login, validity test, Keychain read,
rotation, deletion, move, or transcript rewrite was performed.

## Original read-only checkpoint result

The earlier discovery recorded 46 file-category alerts across 45 protected
files. The live rerun found 48 file-category alerts across 47 files because the
current history/tool-result set is broader than that checkpoint. Live state
governs this result.

| Candidate family | Live file alerts | Classification |
|---|---:|---|
| Google-shaped | 25 | Ten distinct candidate values occur 47 times across 21 files. Four other occurrences are token fragments inside opaque signature or data fields and are false positives. The later provider-aware follow-up below separates three live secrets from seven public/provider identifiers. |
| OpenAI-shaped | 18 | One distinct likely real value occurs three times in one file. One synthetic value occurs ten times across five files. The remaining broad-pattern hits are word-boundary false positives. |
| Private-key marker | 4 | Nine header references occur across four files; none has a matching complete PEM body. These are references, not exposed private keys. |
| Zoom assignment | 1 | Three distinct non-placeholder literal values occur twice each in one file. They are classified as likely real historical credentials. |

The likely real set is 14 distinct values across 22 protected local files: ten
Google-shaped keys, one OpenAI-shaped key, and three Zoom values. The per-family
file counts total 23 because one protected file contains two candidate
families. Values,
transcript text, and surrounding private context were never printed, copied,
or placed in this report. Classification used parsed JSON fields, token
boundaries, placeholder/synthetic markers, opaque-field detection, assignment
structure, and complete-PEM structure checks.

## Boundary and consequence

- The 22 files are local Claude state and Git-excluded. They were not staged,
  committed, pushed, or made reachable by `/Users/anthony/.claude/backup.sh`.
- The five active configuration files still contain zero credential-shaped
  plaintext for the approved patterns.
- At this checkpoint, historical local plaintext remained on this Mac and the
  Section 13 literal “no plaintext keys anywhere” gate therefore failed.
- Provider validity was intentionally not tested during classification. The
  later authorized remediation pass performed the provider checks and actions.

Remediation needs separate explicit authority because it would rotate or revoke
credentials and rewrite or remove protected local history. This classification
does not authorize either action.

## Authorized remediation follow-up

Anthony later selected option 1, separately authorizing provider remediation
and an exact protected-history rewrite. Provider and live-dependency evidence
narrowed the 14-value candidate set to three live Gemini secrets, one live Zoom
client secret, one inactive OpenAI-shaped value, two Zoom identifiers, four
public Firebase client identifiers, and three Google-owned public/provider
identifiers.

The three Gemini keys and Zoom client secret were replaced or revoked; the new
Google dependency is owned by Anthony's canonical `lovelace.aml@gmail.com`
account. Sixty-one exact occurrences of the 14 confirmed values were replaced
across the 22 protected files after the originals were streamed into an
encrypted, Git-excluded local recovery archive whose random passphrase exists
only in Keychain. The live value-aware mapper now returns zero records, and the
five active configurations still return zero approved credential-family
matches.

No secret value appears in this report. Full value-free execution and recovery
evidence is in [the remediation record](SECTION-13-CREDENTIAL-REMEDIATION-2026-08-14.md).
