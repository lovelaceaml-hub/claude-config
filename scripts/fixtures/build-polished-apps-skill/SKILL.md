---
name: build-polished-apps
description: Fixture copy of the build-polished-apps skill used only by the read-only audit test.
---

# Build Polished Apps (fixture)

This is a minimal stand-in for the real skill, kept only large enough to satisfy
the audit's substring checks:

- Loads the external asset system: see external-asset-system.md for the source catalog.
- Loads the hosting decision contract: see HOSTING-DECISION.md before choosing where an app lives.
- Loads the production performance gate: run performance:verify before calling any build complete.
- Requires organized reference choices: present at least five direct item links for Anthony to pick from.
