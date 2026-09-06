#!/usr/bin/env node
// pool-preflight.mjs - reads the live usage status file and applies the
// routing table's continuous rule (see
// /Users/anthony/.claude/skills/steps/references/routing.md, "The
// continuous rule") to one or more model ids, printing one line per model
// with the routing decision and the reset time for the gating window.
//
// Usage:
//   node pool-preflight.mjs --lane <model-id> [--lane <model-id> ...] [--status <path>]
//   node pool-preflight.mjs --check
//
// Only prints a decision; it never launches, blocks, or edits anything
// (decision 7 of the Lane Planner Wave 2 plan: "pool-preflight only prints
// a routing decision"). lane-launch.mjs spawns this script to get that line
// for its own launch log; it never re-implements the routing math.
//
// Coordinator ruling (Lane 4 addendum 1, 2026-09-06, plan critique
// objection): window-state resolution and the pool percent are never
// reimplemented here. `poolStateFor` and `findModel` are imported by
// absolute path from the Lane Planner's own settled interface --
// /Users/anthony/Projects/ai-usage-dashboard/dashboard/lane-planner/rules.js
// and catalog.js (Lane 1/3's pure, dependency-free modules; "no server, no
// DOM, no network... must run under plain node"). Model ids this script
// accepts are exactly the Lane Planner catalog's ids (sonnet-5, opus-5,
// haiku-4-5, gpt-5.6-luna, gpt-5.6-sol, gpt-5.6-terra, gpt-5.3-codex-spark,
// gemini-3.8-flash, gemini-3.1-pro, fable-5-1), never an effort-suffixed
// variant -- effort is a separate concern (lane-launch.mjs's own
// --effort), not part of the model id.
//
// The routing rule (routing.md, "The continuous rule", items 2-4), applied
// to the percent poolStateFor returns:
//   - below 80%: the row's primary -> "primary"
//   - 80-94%: the named alternate -> "use alternate"
//   - 95-99%: finish the current unit, then switch -> "finish then switch"
//   - 100%: the fixed spill chain (Lane 4 addendum 1, per routing.md rule
//     4 and the codex-dispatch spill rule) -> "spill: <next rung>", naming
//     the next rung after the requested model's own provider: a Claude
//     model spills to Gemini 3.8 Flash (via agy) first; a Gemini model
//     spills to a Sonnet 5 helper; a Codex model spills to Gemini 3.8
//     Flash (via agy). This script only names the next rung; it is
//     pool-preflight's job to print a decision, never to launch anything,
//     so whether that rung itself has headroom, and the blocked-with-
//     reset-time fallback if it also refuses, is the caller's job (in this
//     plan, lane-launch.mjs and the coordinator).
//   - missing, expired, stale, suspect, or otherwise unreadable: "unknown:
//     not headroom, ask" -- unknown is never treated as headroom.
//
// Exit code: 0 when every requested lane resolved to a known decision, 2
// when any requested lane came back unknown (including an unrecognized
// model id, or a status file that could not be read at all), 1 on a usage
// error (no --lane given, bad argv).
//
// Node 24, ES module, no dependencies beyond the Lane Planner's own pure
// rules/catalog modules (also zero-dependency). This file's own source
// never contains a literal em dash or en dash character.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { poolStateFor } from '/Users/anthony/Projects/ai-usage-dashboard/dashboard/lane-planner/rules.js';
import { findModel } from '/Users/anthony/Projects/ai-usage-dashboard/dashboard/lane-planner/catalog.js';

const REAL_STATUS_PATH = '/Users/anthony/Projects/ai-usage-dashboard/data/status.json';

// ---------------------------------------------------------------------
// The fixed spill chain (Lane 4 addendum 1). Keyed by the requested
// model's catalog `provider`, never by its runtime label, since two
// runtimes (agy, codex-dispatch) can share intent but "provider" is what
// status.json actually genuinely gates.
// ---------------------------------------------------------------------

const SPILL_TARGET_BY_PROVIDER = {
  claude: 'Gemini 3.8 Flash (via agy)',
  codex: 'Gemini 3.8 Flash (via agy)',
  antigravity: 'Sonnet 5 helper',
};

function spillTargetFor(provider) {
  return SPILL_TARGET_BY_PROVIDER[provider] || 'Sonnet 5 helper';
}

function bandFor(percent) {
  if (percent >= 100) return 'spill';
  if (percent >= 95) return 'finish then switch';
  if (percent >= 80) return 'use alternate';
  return 'primary';
}

// ---------------------------------------------------------------------
// Pure decision logic
// ---------------------------------------------------------------------

// Returns a decision record for one model id against one parsed status.json
// document. Never throws: an unrecognized model id or an unreadable status
// document both come back through poolStateFor's own "unknown" shape
// (findModel returning null feeds poolStateFor's own "unknown model id"
// path) rather than this function reimplementing that check.
export function decideForModel(modelId, statusDoc) {
  const pool = poolStateFor(modelId, statusDoc || { providers: {} });
  if (pool.unknown) {
    return { modelId, unknown: true, reason: pool.reason };
  }

  const model = findModel(modelId);
  const decision = bandFor(pool.percent);
  const record = {
    modelId,
    unknown: false,
    percent: pool.percent,
    decision,
    resetsFriendly: pool.resetsFriendly,
    resetsCountdown: pool.resetsCountdown,
    partial: pool.partial,
    partialReason: pool.partialReason,
  };
  if (decision === 'spill') {
    record.spillTarget = spillTargetFor(model ? model.provider : null);
  }
  return record;
}

function formatResets(d) {
  return d.resetsFriendly ? `resets ${d.resetsFriendly}${d.resetsCountdown ? ' (' + d.resetsCountdown + ')' : ''}` : 'reset time unknown';
}

function formatLine(d) {
  if (d.unknown) {
    return `${d.modelId}: unknown: not headroom, ask (${d.reason})`;
  }
  const percentText = `${Math.round(d.percent)}%`;
  if (d.decision === 'spill') {
    return `${d.modelId}: ${percentText} -> spill: ${d.spillTarget} (pool full, ${formatResets(d)})`;
  }
  const partialNote = d.partial ? `; ${d.partialReason}, shown percent is from the other window` : '';
  return `${d.modelId}: ${percentText} -> ${d.decision} (${formatResets(d)}${partialNote})`;
}

// Pure: given a list of model ids and an already-parsed status document,
// returns { lines, exitCode }. Kept separate from any process.argv / fs
// reads so --check can drive it directly against fixture documents.
export function runPreflight(modelIds, statusDoc) {
  const lines = [];
  let anyUnknown = false;
  for (const modelId of modelIds) {
    const decision = decideForModel(modelId, statusDoc);
    if (decision.unknown) anyUnknown = true;
    lines.push(formatLine(decision));
  }
  return { lines, exitCode: anyUnknown ? 2 : 0 };
}

// ---------------------------------------------------------------------
// --check: self-test against fixture status documents
// ---------------------------------------------------------------------

function runCheck() {
  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const fixtureDir = path.join(scriptDir, 'fixtures', 'pool-preflight');

  const results = [];
  const record = (name, pass, detail) => {
    results.push({ name, pass });
    console.log(`[${pass ? 'PASS' : 'FAIL'}] ${name}${detail ? ' - ' + detail : ''}`);
  };

  const load = (name) => JSON.parse(fs.readFileSync(path.join(fixtureDir, name), 'utf8'));

  const headroom = load('status-headroom.json');
  const bands = load('status-bands.json');
  const full = load('status-full.json');
  const staleProvider = load('status-stale-provider.json');
  const expiredWindow = load('status-expired-window.json');
  const missingWindow = load('status-missing-window.json');
  const suspectWindow = load('status-suspect-window.json');

  // Real catalog model ids only (Lane 4 addendum 1): no effort suffix.
  record(
    'a model far under 80% resolves to primary',
    decideForModel('gemini-3.8-flash', headroom).decision === 'primary'
  );

  const alt = decideForModel('sonnet-5', bands);
  record('80 to 94 resolves to use alternate', alt.decision === 'use alternate', `got ${alt.decision} at ${alt.percent}%`);

  const finishSwitch = decideForModel('gpt-5.3-codex-spark', bands);
  record('95 to 99 resolves to finish then switch', finishSwitch.decision === 'finish then switch', `got ${finishSwitch.decision} at ${finishSwitch.percent}%`);

  // 100%: the fixed spill chain, one example per provider family.
  const claudeFull = decideForModel('sonnet-5', full);
  record('a Claude model at 100% spills to Gemini 3.8 Flash via agy', claudeFull.decision === 'spill' && claudeFull.spillTarget === 'Gemini 3.8 Flash (via agy)');
  const geminiFull = decideForModel('gemini-3.8-flash', full);
  record('a Gemini model at 100% spills to a Sonnet 5 helper', geminiFull.decision === 'spill' && geminiFull.spillTarget === 'Sonnet 5 helper');
  const codexFull = decideForModel('gpt-5.6-luna', full);
  record('a Codex model at 100% spills to Gemini 3.8 Flash via agy', codexFull.decision === 'spill' && codexFull.spillTarget === 'Gemini 3.8 Flash (via agy)');
  record('a spill decision line names the next rung', formatLine(claudeFull).includes('spill: Gemini 3.8 Flash (via agy)'));

  // Unknown cases: never headroom. One fixture each for stale, expired,
  // missing, and suspect, as the addendum requires.
  record('a stale provider is unknown', decideForModel('sonnet-5', staleProvider).unknown === true);
  record('an expired window is unknown, not treated as its last reading', decideForModel('sonnet-5', expiredWindow).unknown === true);
  record('a window absent from the document is unknown', decideForModel('gpt-5.6-luna', missingWindow).unknown === true);
  record('a window marked suspect is unknown, same as expired', decideForModel('gemini-3.8-flash', suspectWindow).unknown === true);
  record('an unrecognized model id is unknown rather than throwing', decideForModel('not-a-real-model', headroom).unknown === true);
  record('a null status document is unknown, not a throw', decideForModel('sonnet-5', null).unknown === true);

  // runPreflight: exit code and line-per-lane behavior, one case per
  // unknown fixture, each must exit 2 (Lane 4 addendum 1).
  const allKnown = runPreflight(['gemini-3.8-flash'], headroom);
  record('runPreflight exits 0 when every lane is known', allKnown.exitCode === 0);
  record('runPreflight prints one line per lane', allKnown.lines.length === 1);

  for (const [label, doc, modelId] of [
    ['stale provider', staleProvider, 'sonnet-5'],
    ['expired window', expiredWindow, 'sonnet-5'],
    ['missing window', missingWindow, 'gpt-5.6-luna'],
    ['suspect window', suspectWindow, 'gemini-3.8-flash'],
  ]) {
    const result = runPreflight([modelId], doc);
    record(`runPreflight exits 2 for a ${label}`, result.exitCode === 2);
    record(`runPreflight's ${label} line reads "unknown: not headroom, ask"`, result.lines[0].includes('unknown: not headroom, ask'));
  }

  const mixed = runPreflight(['gemini-3.8-flash', 'gpt-5.6-luna'], missingWindow);
  record('runPreflight still prints a line for a known lane alongside an unknown one', mixed.lines.some((l) => l.startsWith('gemini-3.8-flash:')));

  const failures = results.filter((r) => !r.pass);
  if (failures.length > 0) {
    throw new Error(`${failures.length} of ${results.length} --check assertion(s) failed`);
  }
  console.log(`pool-preflight.mjs --check: OK (${results.length} assertions passed)`);
}

// ---------------------------------------------------------------------
// CLI entry point
// ---------------------------------------------------------------------

function usage() {
  console.error('Usage: pool-preflight.mjs --lane <model-id> [--lane <model-id> ...] [--status <path>]');
  console.error('       pool-preflight.mjs --check');
}

function parseArgv(argv) {
  const lanes = [];
  let statusPath = REAL_STATUS_PATH;
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--lane') {
      lanes.push(argv[++i]);
    } else if (a === '--status') {
      statusPath = argv[++i];
    } else {
      throw new Error(`unrecognized argument: ${a}`);
    }
  }
  return { lanes, statusPath };
}

function main() {
  const argv = process.argv.slice(2);

  if (argv[0] === '--check') {
    runCheck();
    return;
  }

  let opts;
  try {
    opts = parseArgv(argv);
  } catch (err) {
    usage();
    console.error(`pool-preflight.mjs: ${err.message}`);
    process.exitCode = 1;
    return;
  }

  if (opts.lanes.length === 0) {
    usage();
    process.exitCode = 1;
    return;
  }

  let statusDoc = null;
  let statusUnreadable = null;
  try {
    statusDoc = JSON.parse(fs.readFileSync(opts.statusPath, 'utf8'));
  } catch (err) {
    statusUnreadable = err.message;
  }

  if (statusUnreadable) {
    for (const modelId of opts.lanes) {
      console.log(`${modelId}: unknown: not headroom, ask (status file unreadable at ${opts.statusPath}: ${statusUnreadable})`);
    }
    process.exitCode = 2;
    return;
  }

  const { lines, exitCode } = runPreflight(opts.lanes, statusDoc);
  for (const line of lines) console.log(line);
  process.exitCode = exitCode;
}

try {
  main();
} catch (err) {
  console.error(`pool-preflight.mjs: ${(err && err.message) || err}`);
  process.exit(1);
}
