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
// accepts are exactly the Lane Planner catalog's ids, never an
// effort-suffixed variant -- effort is a separate concern (lane-launch.mjs's
// own --effort), not part of the model id. Under the 2026-10-01 Opus 5.5
// only ruling the routable cards are opus-5-5, gpt-6-luna, gpt-6.1-sol,
// gpt-6-astra and gemini-3.8-flash; retired ids (sonnet-5, opus-5,
// haiku-4-5, fable-5-1, gpt-5.3-codex-spark, gemini-3.1-pro and the
// gpt-5.6 models) stay findable in the catalog with retired: true, so a
// pool reading for one still prints, but they are never a spill target.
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
//     spills to an Opus 5.5 helper; a Codex model spills to Gemini 3.8
//     Flash (via agy). This script only names the next rung; it is
//     pool-preflight's job to print a decision, never to launch anything,
//     so whether that rung itself has headroom, and the blocked-with-
//     reset-time fallback if it also refuses, is the caller's job (in this
//     plan, lane-launch.mjs and the coordinator).
//   - a lapsed window (Pool Reset Rule plan, 2026-09-07): poolStateFor
//     reports `lapsed: true` when a window carries `expired: true` on a
//     provider entry that is otherwise fresh. This is entered into the
//     bands at 0 percent, recorded as a lapsed window, not a confirmed
//     live reading, banded with "below 80%: primary" (routing.md rule
//     3's reset exception), but printed as its own decision, "reset
//     (lapsed <window key>, resets recorded <stamp>)", so it is never
//     confused with a confirmed live 0 percent reading. Counts as
//     known, not unknown, for the exit code below. This script reads
//     the lapsed window key(s) straight off the status document for
//     display only; the reset/unknown test itself still lives only in
//     poolStateFor. Two guards narrow this further, both added by the
//     Pool Reset Rule plan's correction round (M6, coordinator note):
//     an absolute freshness floor at this one live reader refuses
//     reset (falls back to unknown) when the status document's own
//     `generatedAt` is more than 10 minutes behind the wall clock --
//     see `documentIsCurrent` -- and when the lapsed window's sibling
//     window is unreadable (`pool.partial`), the reset line appends
//     `; <partialReason>` so a missing weekly window is never silent.
//     Correction round, Finding 2: `pool.lapsed` is now sticky in
//     poolStateFor, so a live sibling window can win the reduce (a real
//     nonzero percent) while `pool.lapsed` still reads true. That case
//     is not the reset branch above -- it bands on the live percent as
//     usual, but the printed line appends `; lapsed <keys>, not a
//     confirmed live reading` so it is never mistaken for a fully
//     confirmed live reading.
//   - missing, stale, suspect, or otherwise unreadable, including an
//     expired window whose own provider entry is stale or unreadable:
//     "unknown: not headroom, ask" -- unknown is never treated as
//     headroom.
//
// Exit code: 0 when every requested lane resolved to a known decision (a
// lapsed/reset window counts as known only when the status document
// itself is current -- see `documentIsCurrent`), 2 when any requested
// lane came back unknown (including an unrecognized model id, or a
// status file that could not be read at all), 1 on a usage error (no
// --lane given, bad argv).
//
// Node 24, ES module, no dependencies beyond the Lane Planner's own pure
// rules/catalog modules (also zero-dependency). This file's own source
// never contains a literal em dash or en dash character.

import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

// The Lane Planner's rules.js and catalog.js are read from the live
// dashboard checkout. POOL_PREFLIGHT_LANE_PLANNER_DIR points --check (and
// only --check; the live CLI path ignores it) at another copy of that
// folder, for example a lane worktree whose catalog already carries the
// opus-5-5 card and the retired flags before it lands in the live checkout.
const LIVE_LANE_PLANNER_DIR = '/Users/anthony/Projects/ai-usage-dashboard/dashboard/lane-planner';
const LANE_PLANNER_DIR =
  process.argv[2] === '--check' && process.env.POOL_PREFLIGHT_LANE_PLANNER_DIR
    ? process.env.POOL_PREFLIGHT_LANE_PLANNER_DIR
    : LIVE_LANE_PLANNER_DIR;
const { poolStateFor } = await import(path.join(LANE_PLANNER_DIR, 'rules.js'));
const { findModel } = await import(path.join(LANE_PLANNER_DIR, 'catalog.js'));

const REAL_STATUS_PATH = '/Users/anthony/Projects/ai-usage-dashboard/data/status.json';

// ---------------------------------------------------------------------
// Section B2 (Keep Organized Automations plan, Agent launch guard): a
// low-disk guard, separate from the pool-routing decisions above. Before
// approving a new lane launch, this refuses when free space on
// /System/Volumes/Data is under the urgent level recorded in Watchman's
// config.json (disk_warn_gb / disk_urgent_gb, D3 (a): urgent is 10 GB
// free). B1 adds that key to watchman's own config.json on its own
// branch and it merges to the live file later (Section B2 "Depends on:
// B1 (shares the thresholds)"), so the live file may not carry the key
// yet -- the default of 10 GB applies whenever the file or key is
// missing or unreadable. An explicit --ignore-disk flag lets Anthony
// override. If the disk read itself fails, this never blocks the
// launch; it only reports that free space could not be checked.
// ---------------------------------------------------------------------

const WATCHMAN_CONFIG_PATH = '/Users/anthony/Projects/watchman/config.json';
const DISK_VOLUME_PATH = '/System/Volumes/Data';
const DEFAULT_DISK_URGENT_GB = 10;

// Reads disk_urgent_gb from the Watchman config file. Returns the default
// (10 GB) whenever the file is missing, unreadable, not valid JSON, or the
// key itself is missing, not a finite number, or not greater than 0 --
// never throws. `configPath` is injectable so --check can point at a
// fixture or a deliberately missing path instead of the real Watchman
// config.
export function readDiskUrgentGb(configPath = WATCHMAN_CONFIG_PATH) {
  try {
    const raw = fs.readFileSync(configPath, 'utf8');
    const config = JSON.parse(raw);
    if (typeof config.disk_urgent_gb === 'number' && Number.isFinite(config.disk_urgent_gb) && config.disk_urgent_gb > 0) {
      return config.disk_urgent_gb;
    }
    return DEFAULT_DISK_URGENT_GB;
  } catch {
    return DEFAULT_DISK_URGENT_GB;
  }
}

// Reads free space in GB on the given volume path via fs.statfsSync
// (bavail, the count available to a non-privileged process, times
// bsize). Returns null, rather than throwing, when the read itself
// fails, so the caller can choose not to block a launch on a broken
// disk read. `volumePath` is injectable for the same reason as
// `configPath` above.
export function readFreeSpaceGb(volumePath = DISK_VOLUME_PATH) {
  try {
    const stats = fs.statfsSync(volumePath);
    const freeBytes = stats.bavail * stats.bsize;
    return freeBytes / 1024 ** 3;
  } catch {
    return null;
  }
}

// Pure decision: given free space in GB (or null when the disk read
// failed) and the urgent threshold in GB, decide whether to block a new
// lane launch. `ignoreDisk` is Anthony's --ignore-disk override and
// always allows, checked first and ahead of the freeGb === null case, so
// --ignore-disk allows a launch even when the disk read itself failed.
// Never throws.
export function decideDiskGuard(freeGb, urgentGb, ignoreDisk = false) {
  if (ignoreDisk) {
    return { blocked: false, message: null };
  }
  if (freeGb === null) {
    return {
      blocked: false,
      message: 'Free space could not be checked on this Mac; launching without a disk safety check.',
    };
  }
  if (freeGb < urgentGb) {
    return {
      blocked: true,
      message: `Not launching: only ${freeGb.toFixed(1)} GB free on this Mac, under the ${urgentGb} GB safety line. Free up space first, or rerun with --ignore-disk to override.`,
    };
  }
  return { blocked: false, message: null };
}

// Combines the three pieces above for the CLI entry point: reads the
// urgent threshold from Watchman's config (or the default), reads free
// space from the real disk unless a test overrides it with `freeGb`, and
// returns the same decision shape as decideDiskGuard. All three inputs
// are injectable so --check never touches the real disk or the real
// Watchman config. When `ignoreDisk` is true, this skips both the config
// read and the disk read entirely -- Anthony's override needs neither to
// take effect, and it must work even when the disk or the config file is
// itself the reason a read would fail.
export function runDiskGuard({ freeGb, configPath = WATCHMAN_CONFIG_PATH, volumePath = DISK_VOLUME_PATH, ignoreDisk = false } = {}) {
  if (ignoreDisk) {
    return { blocked: false, message: null };
  }
  const urgentGb = readDiskUrgentGb(configPath);
  const resolvedFreeGb = freeGb === undefined ? readFreeSpaceGb(volumePath) : freeGb;
  return decideDiskGuard(resolvedFreeGb, urgentGb, ignoreDisk);
}

// M6 (Pool Reset Rule plan correction round): an absolute wall-clock
// freshness floor, applied only here at the one live reader.
// poolStateFor's own staleness guard (in rules.js) is document-relative
// -- measured against status.generatedAt -- so fixtures stay
// deterministic, but that comparison is close to a tautology on a live
// document, since generatedAt and lastSuccessAt are stamped in the same
// collector cycle. If the collector daemon dies, status.json stops
// changing and that relative delta freezes small forever, so a lapsed
// window would read reset indefinitely. This floor catches that case by
// checking the document's own age against the real clock. 10 minutes
// matches pool-status-hook.py's STALE_SECONDS = 600 constant.
const DOCUMENT_FRESHNESS_GUARD_MS = 10 * 60 * 1000;

// Pure: true when statusDoc.generatedAt parses and is no more than 10
// minutes behind nowMs. nowMs defaults to the real clock; --check passes
// a fixed value so the assertion is deterministic. Exported so a caller
// can reuse the same floor rather than reimplementing it.
export function documentIsCurrent(statusDoc, nowMs = Date.now()) {
  if (!statusDoc || typeof statusDoc.generatedAt !== 'string') return false;
  const generatedTime = Date.parse(statusDoc.generatedAt);
  if (Number.isNaN(generatedTime)) return false;
  return nowMs - generatedTime <= DOCUMENT_FRESHNESS_GUARD_MS;
}

// ---------------------------------------------------------------------
// The fixed spill chain (Lane 4 addendum 1). Keyed by the requested
// model's catalog `provider`, never by its runtime label, since two
// runtimes (agy, codex-dispatch) can share intent but "provider" is what
// status.json actually genuinely gates.
// ---------------------------------------------------------------------

const SPILL_TARGET_BY_PROVIDER = {
  claude: 'Gemini 3.8 Flash (via agy)',
  codex: 'Gemini 3.8 Flash (via agy)',
  antigravity: 'Opus 5.5 helper',
};

function spillTargetFor(provider) {
  return SPILL_TARGET_BY_PROVIDER[provider] || 'Opus 5.5 helper';
}

function bandFor(percent) {
  if (percent >= 100) return 'spill';
  if (percent >= 95) return 'finish then switch';
  if (percent >= 80) return 'use alternate';
  return 'primary';
}

// Display-only helper: names which of a model's configured window keys
// the reset test in poolStateFor would actually accept as lapsed --
// `expired: true`, not `suspect: true`, not `limitReached: true` --  so
// a reset decision line can say which window lapsed. It is display
// only: poolStateFor only reports `lapsed` as a boolean on the whole
// pool state, not which window earned it, and this script's header
// comment already forbids reimplementing the reset/unknown test itself,
// so this reads the document's own flags for a label; it does not
// decide whether the window counts as reset or unknown (it also does
// not check provider freshness or the document freshness floor -- that
// stays poolStateFor's and documentIsCurrent's job entirely). Addendum
// minor (Pool Reset Rule plan correction round): this list must not
// include a window the reset test would refuse, so a future reader
// never sees a window labeled "lapsed" that the decision actually
// treated as unknown.
function lapsedWindowKeysFor(modelId, statusDoc) {
  const model = findModel(modelId);
  if (!model || !statusDoc || !statusDoc.providers) return [];
  const providerStatus = statusDoc.providers[model.provider];
  if (!providerStatus || !Array.isArray(providerStatus.windows)) return [];
  const configuredKeys = model.poolKeys.filter((key) => key != null);
  return providerStatus.windows
    .filter(
      (window) =>
        window &&
        configuredKeys.includes(window.key) &&
        window.expired === true &&
        window.suspect !== true &&
        window.limitReached !== true
    )
    .map((window) => window.key);
}

// ---------------------------------------------------------------------
// Pure decision logic
// ---------------------------------------------------------------------

// Returns a decision record for one model id against one parsed status.json
// document. Never throws: an unrecognized model id or an unreadable status
// document both come back through poolStateFor's own "unknown" shape
// (findModel returning null feeds poolStateFor's own "unknown model id"
// path) rather than this function reimplementing that check.
//
// A lapsed window (poolStateFor's `lapsed: true`, Pool Reset Rule plan,
// 2026-09-07) is its own branch, ahead of the ordinary band logic: it is
// entered into the bands at 0 percent (`unknown: false`), recorded as a
// lapsed window, not a confirmed live reading, and is never labeled
// "primary" the way a confirmed live 0 percent reading is, so a caller
// can never mistake a lapsed window for a fresh measurement. It only
// reads reset when the status document itself is current (M6, Pool
// Reset Rule plan correction round): see `documentIsCurrent` above. When
// the lapsed window's sibling window is unreadable (`pool.partial`),
// the returned record still carries `partial`/`partialReason` so
// `formatLine` can append the missing-window note rather than staying
// silent about it (coordinator note, same correction round).
//
// `nowMs` defaults to the real wall clock; --check passes a fixed value
// so the freshness-floor assertions are deterministic. The CLI entry
// point below never passes it, so the live path always uses the real
// clock.
export function decideForModel(modelId, statusDoc, nowMs = Date.now()) {
  // A retired card (catalog `retired: true`, 2026-10-01 Opus 5.5 only
  // ruling) stays findable but is never routed: no band, no spill target.
  const card = findModel(modelId);
  if (card && card.retired === true) {
    return { modelId, unknown: false, notRoutable: true, decision: 'retired', reason: 'retired, not routable' };
  }
  const pool = poolStateFor(modelId, statusDoc || { providers: {} });
  if (pool.unknown) {
    return { modelId, unknown: true, reason: pool.reason };
  }

  if (pool.lapsed) {
    if (!documentIsCurrent(statusDoc, nowMs)) {
      const generatedTime = Date.parse(statusDoc.generatedAt);
      const ageMinutes = Math.round((nowMs - generatedTime) / 60000);
      return {
        modelId,
        unknown: true,
        reason: `the status document is ${ageMinutes} minutes old; a lapsed window is only reset on a current document`,
      };
    }
    if (pool.percent === 0) {
      return {
        modelId,
        unknown: false,
        lapsed: true,
        percent: pool.percent,
        decision: 'reset',
        lapsedKeys: lapsedWindowKeysFor(modelId, statusDoc),
        resetsAt: pool.resetsAt,
        resetsFriendly: pool.resetsFriendly,
        resetsCountdown: pool.resetsCountdown,
        partial: pool.partial,
        partialReason: pool.partialReason,
      };
    }
    // A live sibling window won poolStateFor's reduce (Pool Reset Rule
    // plan correction round, Finding 2): `pool.percent` is that live
    // window's real reading, not the lapsed window's 0, so this falls
    // through to the ordinary band logic below rather than the reset
    // branch above. `pool.lapsed` stays `true` (it is sticky in
    // poolStateFor now), so the record built below still carries
    // `lapsed: true` and `lapsedKeys`, and `formatLine` appends a note
    // that the pool state rests partly on a lapsed window, never a
    // fully confirmed live reading.
  }

  const model = findModel(modelId);
  const decision = bandFor(pool.percent);
  const record = {
    modelId,
    unknown: false,
    lapsed: Boolean(pool.lapsed),
    percent: pool.percent,
    decision,
    resetsFriendly: pool.resetsFriendly,
    resetsCountdown: pool.resetsCountdown,
    partial: pool.partial,
    partialReason: pool.partialReason,
  };
  if (pool.lapsed) {
    record.lapsedKeys = lapsedWindowKeysFor(modelId, statusDoc);
  }
  if (decision === 'spill') {
    record.spillTarget = spillTargetFor(model ? model.provider : null);
  }
  return record;
}

function formatResets(d) {
  return d.resetsFriendly ? `resets ${d.resetsFriendly}${d.resetsCountdown ? ' (' + d.resetsCountdown + ')' : ''}` : 'reset time unknown';
}

function lapsedKeyLabel(d) {
  return d.lapsedKeys && d.lapsedKeys.length > 0 ? d.lapsedKeys.join(' and ') : 'window';
}

function formatLine(d) {
  if (d.notRoutable) {
    return `${d.modelId}: retired, not routable (pick a current model: opus-5-5, gpt-6-luna, gpt-6.1-sol, gpt-6-astra or gemini-3.8-flash)`;
  }
  if (d.unknown) {
    return `${d.modelId}: unknown: not headroom, ask (${d.reason})`;
  }
  if (d.decision === 'reset') {
    const stamp = d.resetsFriendly || d.resetsAt || 'unknown';
    const partialNote = d.partial ? `; ${d.partialReason}, shown percent is from the other window` : '';
    return `${d.modelId}: 0% -> reset (lapsed ${lapsedKeyLabel(d)}, resets recorded ${stamp}${partialNote})`;
  }
  const percentText = `${Math.round(d.percent)}%`;
  // Pool Reset Rule plan correction round, Finding 2: a live sibling
  // window can win poolStateFor's reduce while a companion window is
  // still lapsed, so `d.lapsed` can be true here even though the
  // decision is an ordinary band, not `reset`. Note it explicitly so
  // this line is never mistaken for a fully confirmed live reading.
  const lapsedNote = d.lapsed ? `; lapsed ${lapsedKeyLabel(d)}, not a confirmed live reading` : '';
  if (d.decision === 'spill') {
    return `${d.modelId}: ${percentText} -> spill: ${d.spillTarget} (pool full, ${formatResets(d)}${lapsedNote})`;
  }
  const partialNote = d.partial ? `; ${d.partialReason}, shown percent is from the other window` : '';
  return `${d.modelId}: ${percentText} -> ${d.decision} (${formatResets(d)}${partialNote}${lapsedNote})`;
}

// Pure: given a list of model ids and an already-parsed status document,
// returns { lines, exitCode }. Kept separate from any process.argv / fs
// reads so --check can drive it directly against fixture documents.
// `nowMs` is threaded straight through to decideForModel for the same
// reason it exists there: a fixed value for deterministic --check
// assertions of the freshness floor, the real clock (the default) on
// the live CLI path.
export function runPreflight(modelIds, statusDoc, nowMs = Date.now()) {
  const lines = [];
  let anyUnknown = false;
  for (const modelId of modelIds) {
    const decision = decideForModel(modelId, statusDoc, nowMs);
    if (decision.unknown || decision.notRoutable) anyUnknown = true;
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
  const resetWindow = load('status-reset-window.json');
  const resetLimitReached = load('status-reset-window-limit-reached.json');
  const resetPartial = load('status-reset-partial-window.json');
  const lapsedLiveSibling = load('status-lapsed-live-sibling.json');

  // Real catalog model ids only (Lane 4 addendum 1): no effort suffix.
  // The Claude probe is the current Opus 5.5 card. These checks need a
  // catalog that carries it and the retired flags (the Results tab plan's
  // Lane 3 catalog). Until that lands in the live dashboard checkout, run
  // with POOL_PREFLIGHT_LANE_PLANNER_DIR=<that lane's
  // dashboard/lane-planner folder>.
  const CLAUDE_PROBE = 'opus-5-5';
  record(
    `the catalog in use carries the current opus-5-5 card (${LANE_PLANNER_DIR})`,
    Boolean(findModel(CLAUDE_PROBE)) && findModel(CLAUDE_PROBE).retired !== true
  );
  const finishSwitchDoc = load('status-finish-switch.json');
  record(
    'a model far under 80% resolves to primary',
    decideForModel('gemini-3.8-flash', headroom).decision === 'primary'
  );

  const alt = decideForModel(CLAUDE_PROBE, bands);
  record('80 to 94 resolves to use alternate', alt.decision === 'use alternate', `got ${alt.decision} at ${alt.percent}%`);

  const finishSwitch = decideForModel('gpt-6.1-sol', finishSwitchDoc);
  record('95 to 99 resolves to finish then switch', finishSwitch.decision === 'finish then switch', `got ${finishSwitch.decision} at ${finishSwitch.percent}%`);

  // 100%: the fixed spill chain, one example per provider family.
  const claudeFull = decideForModel(CLAUDE_PROBE, full);
  record('a Claude model at 100% spills to Gemini 3.8 Flash via agy', claudeFull.decision === 'spill' && claudeFull.spillTarget === 'Gemini 3.8 Flash (via agy)');
  const geminiFull = decideForModel('gemini-3.8-flash', full);
  record('a Gemini model at 100% spills to an Opus 5.5 helper (never Sonnet)', geminiFull.decision === 'spill' && geminiFull.spillTarget === 'Opus 5.5 helper');
  const codexFull = decideForModel('gpt-6-luna', full);
  record('a Codex model at 100% spills to Gemini 3.8 Flash via agy', codexFull.decision === 'spill' && codexFull.spillTarget === 'Gemini 3.8 Flash (via agy)');
  record('a spill decision line names the next rung', formatLine(claudeFull).includes('spill: Gemini 3.8 Flash (via agy)'));

  // Retired cards (2026-10-01 Opus 5.5 only ruling): findable, never routed.
  for (const retiredId of ['sonnet-5', 'haiku-4-5', 'fable-5-1']) {
    const d = decideForModel(retiredId, headroom);
    record(
      `${retiredId} comes back retired, not routable (no band, no spill target)`,
      d.notRoutable === true && d.decision === 'retired' && d.reason === 'retired, not routable' && d.spillTarget === undefined
    );
    const retiredFull = decideForModel(retiredId, full);
    record(`${retiredId} at 100% is still not routable, never a spill`, retiredFull.notRoutable === true && retiredFull.decision !== 'spill');
  }
  const retiredRun = runPreflight(['sonnet-5'], headroom);
  record('runPreflight exits 2 for a retired model', retiredRun.exitCode === 2);
  record('the retired line reads "retired, not routable"', retiredRun.lines[0].startsWith('sonnet-5: retired, not routable'));
  const mixedRetired = runPreflight(['opus-5-5', 'haiku-4-5'], headroom);
  record('a current model beside a retired one still gets its own pool line', mixedRetired.lines[0].startsWith('opus-5-5:') && !mixedRetired.lines[0].includes('retired') && mixedRetired.exitCode === 2);

  // Unknown cases: never headroom. One fixture each for stale, expired,
  // missing, and suspect, as the addendum requires.
  record('a stale provider is unknown', decideForModel(CLAUDE_PROBE, staleProvider).unknown === true);
  record('an expired window is unknown, not treated as its last reading', decideForModel(CLAUDE_PROBE, expiredWindow).unknown === true);
  record('a window absent from the document is unknown', decideForModel('gpt-6-luna', missingWindow).unknown === true);
  record('a window marked suspect is unknown, same as expired', decideForModel('gemini-3.8-flash', suspectWindow).unknown === true);
  record('an unrecognized model id is unknown rather than throwing', decideForModel('not-a-real-model', headroom).unknown === true);
  record('a null status document is unknown, not a throw', decideForModel(CLAUDE_PROBE, null).unknown === true);

  // Reset case (Pool Reset Rule plan, 2026-09-07): a lapsed window on a
  // fresh, current provider entry is entered into the bands at 0
  // percent, never unknown. M6 (correction round) added an absolute
  // wall-clock freshness floor at this one live reader (documentIsCurrent),
  // so a fixed-timestamp fixture needs an explicit nowMs inside that
  // floor to stay deterministic as real time passes -- the default
  // (the real clock) is for the live CLI path only, never for --check.
  const resetGeneratedTime = Date.parse(resetWindow.generatedAt);
  const nowInsideFloor = resetGeneratedTime + 5 * 60 * 1000;
  const nowOutsideFloor = resetGeneratedTime + 60 * 60 * 1000;

  const resetDecision = decideForModel('gpt-6-luna', resetWindow, nowInsideFloor);
  record(
    'a lapsed window on a fresh provider entry resolves to reset, not unknown',
    resetDecision.unknown === false && resetDecision.lapsed === true && resetDecision.decision === 'reset',
    `got ${JSON.stringify(resetDecision)}`
  );
  record(
    'a reset decision line names the lapsed window and the recorded reset stamp',
    formatLine(resetDecision) === 'gpt-6-luna: 0% -> reset (lapsed primary, resets recorded today 3:18 PM)',
    `got "${formatLine(resetDecision)}"`
  );
  const resetPreflight = runPreflight(['gpt-6-luna'], resetWindow, nowInsideFloor);
  record('runPreflight exits 0 for a lapsed window, never 2', resetPreflight.exitCode === 0, `got exit ${resetPreflight.exitCode}`);

  // M6 (Pool Reset Rule plan correction round): the freshness floor
  // itself. Read with nowMs an hour after the fixture's own generatedAt
  // (well outside the 10 minute floor), the same fixture becomes
  // unknown and exits 2, even though poolStateFor's own document-relative
  // guard never fires (generatedAt and lastSuccessAt are only 68 seconds
  // apart in the fixture) -- this is the case a dead collector produces:
  // a frozen document whose internal deltas stay small forever.
  const resetOutsideFloor = runPreflight(['gpt-6-luna'], resetWindow, nowOutsideFloor);
  record(
    'the same fixture read an hour later becomes unknown with exit 2',
    resetOutsideFloor.exitCode === 2 && resetOutsideFloor.lines[0].includes('unknown: not headroom, ask'),
    `got exit ${resetOutsideFloor.exitCode}: "${resetOutsideFloor.lines[0]}"`
  );

  // M5 (Pool Reset Rule plan correction round): limitReached on the
  // lapsed window's own provider entry still refuses reset, since the
  // provider itself is reporting the limit reached (the Spark-incident
  // field, mechanically enforced rather than only honoured in prose).
  const limitReachedDecision = decideForModel('gpt-6-luna', resetLimitReached);
  record(
    'a lapsed window whose provider also reports limitReached stays unknown, not reset',
    limitReachedDecision.unknown === true,
    `got ${JSON.stringify(limitReachedDecision)}`
  );
  const limitReachedPreflight = runPreflight(['gpt-6-luna'], resetLimitReached);
  record(
    'runPreflight exits 2 for a lapsed window whose provider reports limitReached',
    limitReachedPreflight.exitCode === 2,
    `got exit ${limitReachedPreflight.exitCode}`
  );

  // Coordinator note (Pool Reset Rule plan correction round, Lane 2
  // review): a lapsed window whose sibling window is unreadable still
  // resolves to reset (locked decision 1: a lapsed window counts as
  // readable for the partial logic), but the reset line carries the
  // partial reason so a missing weekly window is never silent. Shaped
  // like the live Antigravity entry: gemini_bucket expired on a fresh
  // provider, gemini_weekly_bucket absent entirely.
  const resetPartialInsideFloor = Date.parse(resetPartial.generatedAt) + 5 * 60 * 1000;
  const resetPartialDecision = decideForModel('gemini-3.8-flash', resetPartial, resetPartialInsideFloor);
  record(
    'a lapsed window with an unreadable sibling still resolves to reset, carrying the partial reason',
    resetPartialDecision.unknown === false &&
      resetPartialDecision.lapsed === true &&
      resetPartialDecision.decision === 'reset' &&
      resetPartialDecision.partial === true,
    `got ${JSON.stringify(resetPartialDecision)}`
  );
  const resetPartialPreflight = runPreflight(['gemini-3.8-flash'], resetPartial, resetPartialInsideFloor);
  record(
    "runPreflight exits 0 for a lapsed window with a partial sibling, and the line names the missing window",
    resetPartialPreflight.exitCode === 0 &&
      resetPartialPreflight.lines[0].startsWith('gemini-3.8-flash: 0% -> reset') &&
      resetPartialPreflight.lines[0].includes('gemini_weekly_bucket'),
    `got exit ${resetPartialPreflight.exitCode}: "${resetPartialPreflight.lines[0]}"`
  );

  // Pool Reset Rule plan correction round, Finding 2: `pool.lapsed` is
  // sticky in poolStateFor now, so a live sibling window can win the
  // reduce (a real nonzero percent) while a companion window is still
  // lapsed. This is not the reset branch -- it bands on the live
  // percent as usual (below 80% here) -- but the record and the printed
  // line must still say the pool state rests partly on a lapsed window,
  // not a fully confirmed live reading. gemini_bucket is expired on a
  // fresh, current antigravity provider entry; gemini_weekly_bucket is
  // live at 5%, which wins the reduce and sets the percent and decision.
  const lapsedLiveSiblingInsideFloor = Date.parse(lapsedLiveSibling.generatedAt) + 5 * 60 * 1000;
  const lapsedLiveSiblingDecision = decideForModel('gemini-3.8-flash', lapsedLiveSibling, lapsedLiveSiblingInsideFloor);
  record(
    'a live sibling window that wins the reduce still carries lapsed true and bands on its own percent, not reset',
    lapsedLiveSiblingDecision.unknown === false &&
      lapsedLiveSiblingDecision.lapsed === true &&
      lapsedLiveSiblingDecision.percent === 5 &&
      lapsedLiveSiblingDecision.decision === 'primary',
    `got ${JSON.stringify(lapsedLiveSiblingDecision)}`
  );
  const lapsedLiveSiblingPreflight = runPreflight(['gemini-3.8-flash'], lapsedLiveSibling, lapsedLiveSiblingInsideFloor);
  record(
    'runPreflight exits 0 for a live sibling win, and the line carries the lapsed-not-confirmed note',
    lapsedLiveSiblingPreflight.exitCode === 0 &&
      lapsedLiveSiblingPreflight.lines[0].startsWith('gemini-3.8-flash: 5% -> primary') &&
      lapsedLiveSiblingPreflight.lines[0].includes('lapsed gemini_bucket, not a confirmed live reading'),
    `got exit ${lapsedLiveSiblingPreflight.exitCode}: "${lapsedLiveSiblingPreflight.lines[0]}"`
  );

  // runPreflight: exit code and line-per-lane behavior, one case per
  // unknown fixture, each must exit 2 (Lane 4 addendum 1).
  const allKnown = runPreflight(['gemini-3.8-flash'], headroom);
  record('runPreflight exits 0 when every lane is known', allKnown.exitCode === 0);
  record('runPreflight prints one line per lane', allKnown.lines.length === 1);

  for (const [label, doc, modelId] of [
    ['stale provider', staleProvider, CLAUDE_PROBE],
    ['expired window', expiredWindow, CLAUDE_PROBE],
    ['missing window', missingWindow, 'gpt-6-luna'],
    ['suspect window', suspectWindow, 'gemini-3.8-flash'],
  ]) {
    const result = runPreflight([modelId], doc);
    record(`runPreflight exits 2 for a ${label}`, result.exitCode === 2);
    record(`runPreflight's ${label} line reads "unknown: not headroom, ask"`, result.lines[0].includes('unknown: not headroom, ask'));
  }

  const mixed = runPreflight(['gemini-3.8-flash', 'gpt-6-luna'], missingWindow);
  record('runPreflight still prints a line for a known lane alongside an unknown one', mixed.lines.some((l) => l.startsWith('gemini-3.8-flash:')));

  // ---------------------------------------------------------------------
  // Section B2 (Agent launch guard): the low-disk guard. All cases inject
  // free space and/or the config path so none of them touch the real
  // disk or the real Watchman config.json (Acceptance: "All existing
  // --check fixture cases ... still pass unchanged" -- these are new
  // cases, not changes to the ones above).
  // ---------------------------------------------------------------------

  const refused = decideDiskGuard(5, DEFAULT_DISK_URGENT_GB, false);
  record(
    '5 GB free is refused with the plain sentence',
    refused.blocked === true &&
      refused.message === 'Not launching: only 5.0 GB free on this Mac, under the 10 GB safety line. Free up space first, or rerun with --ignore-disk to override.',
    `got ${JSON.stringify(refused)}`
  );

  const allowed = decideDiskGuard(30, DEFAULT_DISK_URGENT_GB, false);
  record('30 GB free is allowed', allowed.blocked === false && allowed.message === null, `got ${JSON.stringify(allowed)}`);

  const overridden = decideDiskGuard(5, DEFAULT_DISK_URGENT_GB, true);
  record('--ignore-disk allows launch at 5 GB free', overridden.blocked === false, `got ${JSON.stringify(overridden)}`);

  // Landing review fix 1: --ignore-disk must short-circuit ahead of the
  // freeGb === null case too, since a null free-space reading is only
  // one of the reasons a disk read can fail -- the override should not
  // depend on the read having succeeded, or even having been attempted.
  const ignoreDiskWithNullFree = decideDiskGuard(null, DEFAULT_DISK_URGENT_GB, true);
  record(
    '--ignore-disk short-circuits ahead of a null (unreadable) free-space reading',
    ignoreDiskWithNullFree.blocked === false && ignoreDiskWithNullFree.message === null,
    `got ${JSON.stringify(ignoreDiskWithNullFree)}`
  );
  const runDiskGuardIgnoreSkipsReads = runDiskGuard({
    freeGb: null,
    configPath: '/definitely/does/not/exist/watchman-config.json',
    ignoreDisk: true,
  });
  record(
    'runDiskGuard with --ignore-disk allows with no message, skipping the disk and config reads entirely',
    runDiskGuardIgnoreSkipsReads.blocked === false && runDiskGuardIgnoreSkipsReads.message === null,
    `got ${JSON.stringify(runDiskGuardIgnoreSkipsReads)}`
  );

  record(
    'a missing or unreadable Watchman config falls back to the 10 GB default',
    readDiskUrgentGb('/definitely/does/not/exist/watchman-config.json') === DEFAULT_DISK_URGENT_GB
  );

  record(
    'an unreadable disk volume path reads as null free space, not a throw',
    readFreeSpaceGb('/definitely/does/not/exist/volume') === null
  );

  const unreadableDiskDecision = decideDiskGuard(null, DEFAULT_DISK_URGENT_GB, false);
  record(
    'a disk read that could not be checked never blocks the launch',
    unreadableDiskDecision.blocked === false && unreadableDiskDecision.message.includes('could not be checked'),
    `got ${JSON.stringify(unreadableDiskDecision)}`
  );

  const guardViaRunDiskGuard = runDiskGuard({ freeGb: 5, configPath: '/definitely/does/not/exist/watchman-config.json' });
  record(
    'runDiskGuard combines an injected free space with the default urgent threshold',
    guardViaRunDiskGuard.blocked === true && guardViaRunDiskGuard.message.includes('10 GB safety line'),
    `got ${JSON.stringify(guardViaRunDiskGuard)}`
  );

  // A real (temp, non-fixture) config file, to prove readDiskUrgentGb
  // actually reads disk_urgent_gb off disk rather than only exercising
  // the fallback path above. Written under the OS temp dir, never under
  // scripts/fixtures/pool-preflight/, and removed immediately after.
  const tmpConfigPath = path.join(os.tmpdir(), `pool-preflight-disk-guard-check-${process.pid}.json`);
  try {
    fs.writeFileSync(tmpConfigPath, JSON.stringify({ disk_urgent_gb: 20 }), 'utf8');
    record('a config file carrying disk_urgent_gb is read and used as the threshold', readDiskUrgentGb(tmpConfigPath) === 20);
    const customThreshold = runDiskGuard({ freeGb: 15, configPath: tmpConfigPath });
    record(
      '15 GB free is refused when the config threshold is 20 GB',
      customThreshold.blocked === true && customThreshold.message.includes('20 GB safety line'),
      `got ${JSON.stringify(customThreshold)}`
    );
  } finally {
    fs.rmSync(tmpConfigPath, { force: true });
  }

  // Landing review fix 3: disk_urgent_gb of 0 or negative falls back to
  // the 10 GB default, not to a non-positive threshold that would never
  // refuse a launch.
  const tmpZeroConfigPath = path.join(os.tmpdir(), `pool-preflight-disk-guard-check-zero-${process.pid}.json`);
  try {
    fs.writeFileSync(tmpZeroConfigPath, JSON.stringify({ disk_urgent_gb: 0 }), 'utf8');
    record(
      'disk_urgent_gb of 0 falls back to the 10 GB default, not 0',
      readDiskUrgentGb(tmpZeroConfigPath) === DEFAULT_DISK_URGENT_GB
    );
  } finally {
    fs.rmSync(tmpZeroConfigPath, { force: true });
  }

  const tmpNegativeConfigPath = path.join(os.tmpdir(), `pool-preflight-disk-guard-check-negative-${process.pid}.json`);
  try {
    fs.writeFileSync(tmpNegativeConfigPath, JSON.stringify({ disk_urgent_gb: -5 }), 'utf8');
    record(
      'a negative disk_urgent_gb falls back to the 10 GB default',
      readDiskUrgentGb(tmpNegativeConfigPath) === DEFAULT_DISK_URGENT_GB
    );
  } finally {
    fs.rmSync(tmpNegativeConfigPath, { force: true });
  }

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
  console.error('Usage: pool-preflight.mjs --lane <model-id> [--lane <model-id> ...] [--status <path>] [--ignore-disk]');
  console.error('       pool-preflight.mjs --check');
}

function parseArgv(argv) {
  const lanes = [];
  let statusPath = REAL_STATUS_PATH;
  let ignoreDisk = false;
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--lane') {
      lanes.push(argv[++i]);
    } else if (a === '--status') {
      statusPath = argv[++i];
    } else if (a === '--ignore-disk') {
      ignoreDisk = true;
    } else {
      throw new Error(`unrecognized argument: ${a}`);
    }
  }
  return { lanes, statusPath, ignoreDisk };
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

  const diskGuard = runDiskGuard({ ignoreDisk: opts.ignoreDisk });
  if (diskGuard.blocked) {
    // The refusal is the whole point of the run, so it stays on stdout.
    console.log(diskGuard.message);
    process.exitCode = 3;
    return;
  }
  if (diskGuard.message) {
    // Non-blocking ("could not be checked"): stderr, so stdout line 1
    // stays the pool line lane-launch.mjs reads.
    console.error(diskGuard.message);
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
