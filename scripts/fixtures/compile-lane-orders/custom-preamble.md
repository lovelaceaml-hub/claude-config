# Custom test preamble

This fixture file exists only to prove compile-lane-orders.mjs's --preamble
option substitutes its own text for WORK_ORDER_PREAMBLE, dropping this
title and this paragraph in the process.

You run as the lane's declared writer. MARKER-CUSTOM-PREAMBLE-RULE this
sentence and everything below it, and only this and below, should appear
in a compiled order that points --preamble at this file.

## Hard rules

1. MARKER-CUSTOM-PREAMBLE-RULE-ONE.
2. MARKER-CUSTOM-PREAMBLE-RULE-TWO.

## Required completion output

MARKER-CUSTOM-PREAMBLE-COMPLETION.
