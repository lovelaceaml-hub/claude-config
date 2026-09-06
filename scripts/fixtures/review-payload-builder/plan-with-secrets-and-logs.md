# Fixture Plan

Intro prose that mentions "## Build log" mid-sentence as a trap for a
substring-based section finder; only a heading-aware parser correctly
ignores this.

## Decisions locked

1. MARKER-DECISION-ONE.
2. MARKER-DECISION-TWO.

## Settled interfaces

Top-level settled text.

### Sub A

MARKER-SETTLED-SUB-A.

## Build log

MARKER-BUILD-LOG-SHOULD-NEVER-APPEAR.

## Decisions log

MARKER-DECISIONS-LOG-SHOULD-NEVER-APPEAR.

## Lanes

### Lane 1: Something

Irrelevant lane body, not read by review-payload-builder.mjs at all.
