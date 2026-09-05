# Sample decisions log

- **X1 (Sample Owner):** "Ship the widget with a client-side fallback."
  Resolution: L1 adds a plain text fallback when JavaScript is
  unavailable, tracked as a follow-up in the integration lane.
- **X2 (Sample Owner):** "Validate every field on the backend, not just
  the client." Resolution: L2's endpoint now rejects malformed payloads
  with a 400 response and a field-level error list.
