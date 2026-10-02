#!/usr/bin/env node
// lane-launch.mjs - starts one lane's agy helper as a detached background
// process, records its state through lane-record.mjs, and later collects
// its finished output.
//
// Usage:
//   node lane-launch.mjs <run-tree> <lane-id> --order <order.md> --runtime agy
//       [--worktree <path>] [--model <id>] [--effort <level>] [--timeout <min>]
//       [--agy-settings <path>] [--pool-status <path>]
//   node lane-launch.mjs <run-tree> <lane-id> --collect [--output <path>]
//   node lane-launch.mjs --check
//
// --agy-settings and --pool-status are internal override knobs (this
// script's own --check uses them against fixtures); production runs never
// need to pass them, since they default to the real files.
//
// Coordinator ruling (Lane 4 addendum 2, 2026-09-06, plan critique
// rulings), all three applied here:
//
// (a) codex dropped entirely. This script launches only agy; a codex-dispatch
//     run is a different, already-proven runner
//     (skills/codex-dispatch/scripts/dispatch.mjs, "codex exec" managed
//     directly by that skill, with its own timeouts and JSON summary) and
//     is never reached through lane-launch.mjs. `--runtime codex` (or
//     anything other than "agy") prints one line naming the codex-dispatch
//     skill and exits 2; there is no flag to force a codex launch here.
//
// (b) The agy readiness predicate is exact, not a prefix or glob match:
//     /Users/anthony/.gemini/antigravity-cli/settings.json must parse as
//     JSON, and its permissions.allow array must contain the exact string
//     "write_file(/Users/anthony/.claude/worktrees/**)". Anything else
//     (file missing, invalid JSON, a near-miss entry, a differently
//     shaped glob) fails closed: this script prints the spill instruction
//     (run the lane directly as a Sonnet 5 - high helper, Lane Planner
//     Wave 2 decision 1) and exits 2, without starting anything. This
//     check is never bypassable by a flag.
//
// (c) The agy command line is built from a fixed flag allowlist (--print,
//     --add-dir, --mode accept-edits, --model, --effort, --print-timeout,
//     --disable-slash-commands, --output-format text) and nothing else;
//     buildAgyCommand refuses (throws, caught by the CLI as a refusal,
//     exit 2) to build a command for any --model that does not match
//     gemini-* (agy only ever runs a Gemini model in this plan), and
//     assertOnlyAllowedAgyFlags is a second, independently testable check
//     that no other flag -- in particular never --dangerously-skip-permissions
//     or --sandbox -- can appear in the built argv.
//
// Both the launched process is started detached via plain nohup (spawn
// "/usr/bin/nohup <command> <args...>", stdio redirected to the launch
// output file, detached: true, unref()) -- macOS has no setsid, so nohup is
// what this recipe actually uses. lane-launch.mjs itself never blocks
// waiting for the child; --collect is the companion call that reads the
// finished output later.
//
// Every run-tree mutation (setting a lane's front matter state, appending a
// log entry) is done by spawning lane-record.mjs next to this script, never
// by hand-editing a lane file or INDEX.md here (Lane 4 fact sheet: "spawn
// it, do not reimplement").
//
// Node 24, ES module, no dependencies. This file's own source never
// contains a literal em dash or en dash character.

import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { spawn, spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url));
const LANE_RECORD_SCRIPT = path.join(SCRIPT_DIR, 'lane-record.mjs');
const POOL_PREFLIGHT_SCRIPT = path.join(SCRIPT_DIR, 'pool-preflight.mjs');
const DEFAULT_WORKTREE_ROOT = '/Users/anthony/.claude/worktrees';
const DEFAULT_AGY_SETTINGS_PATH = '/Users/anthony/.gemini/antigravity-cli/settings.json';
const REAL_STATUS_PATH = '/Users/anthony/Projects/ai-usage-dashboard/data/status.json';
const CODEX_DISPATCH_SKILL = '/Users/anthony/.claude/skills/codex-dispatch/SKILL.md';

// The exact permissions.allow entry the agy readiness predicate requires
// (Lane 4 addendum 2b). No prefix match, no glob-family reasoning: the
// string must appear in the array verbatim.
const REQUIRED_AGY_ALLOW_ENTRY = 'write_file(/Users/anthony/.claude/worktrees/**)';

// The only flags buildAgyCommand may ever emit (Lane 4 addendum 2c).
const AGY_ALLOWED_FLAGS = Object.freeze([
  '--print',
  '--add-dir',
  '--mode',
  '--model',
  '--effort',
  '--print-timeout',
  '--disable-slash-commands',
  '--output-format',
]);

// Same id shape lane-record.mjs validates: an L, S, ST, or P prefix plus
// letters and digits, checked before any path is built from it.
const LANE_ID_RE = /^[A-Za-z0-9]{1,40}$/;

function validateLaneId(laneId) {
  if (typeof laneId !== 'string' || laneId === '' || !LANE_ID_RE.test(laneId)) {
    throw new Error(`invalid lane id "${laneId}"; expected 1 to 40 letters and digits only`);
  }
}

// ---------------------------------------------------------------------
// agy allow-rule gate (Lane 4 addendum 2b): an exact string match, never a
// prefix or glob-family reasoning.
// ---------------------------------------------------------------------

export function hasExactAgyWorktreeAllow(settingsDoc) {
  const allow = settingsDoc && settingsDoc.permissions && settingsDoc.permissions.allow;
  return Array.isArray(allow) && allow.includes(REQUIRED_AGY_ALLOW_ENTRY);
}

// Reads and checks the agy settings file. Never throws: a missing file, an
// unreadable one, or malformed JSON are all "not ok" (fail closed), same as
// a readable file that simply lacks the exact entry.
export function checkAgyAllowRules(settingsPath) {
  let doc;
  try {
    doc = JSON.parse(fs.readFileSync(settingsPath, 'utf8'));
  } catch (err) {
    return { ok: false, reason: `agy settings file unreadable or invalid JSON at ${settingsPath}: ${err.message}` };
  }
  if (hasExactAgyWorktreeAllow(doc)) return { ok: true, reason: null };
  return {
    ok: false,
    reason: `permissions.allow in ${settingsPath} does not contain the exact entry "${REQUIRED_AGY_ALLOW_ENTRY}"`,
  };
}

export function spillInstruction(laneId) {
  return (
    `spill: run lane ${laneId} directly as a Sonnet 5 · high helper instead of dispatching to agy ` +
    `(Lane Planner Wave 2 decision 1: agy only once the scoped allow-rules are in place; until then, ` +
    `Sonnet 5 · high helpers directly, per the gate)`
  );
}

export function codexUnsupportedMessage(laneId) {
  return (
    `lane-launch.mjs never launches codex (Lane 4 addendum 2a); dispatch lane ${laneId} through the ` +
    `codex-dispatch skill instead: ${CODEX_DISPATCH_SKILL}`
  );
}

// ---------------------------------------------------------------------
// Command construction (pure: no fs writes, no spawning)
// ---------------------------------------------------------------------

// The subset of AGY_ALLOWED_FLAGS that take a value in the following argv
// position (Lane 4 addendum L3, round 4 completion review): that value
// position is scanned as data, never as a flag, no matter what it looks
// like -- in particular the order text after --print, which can
// legitimately start with "---" (YAML front matter). --disable-slash-commands
// is the only allowed flag that takes no value.
const AGY_VALUE_TAKING_FLAGS = new Set([
  '--print',
  '--add-dir',
  '--mode',
  '--model',
  '--effort',
  '--print-timeout',
  '--output-format',
]);

// Throws if `args` carries any flag-shaped token outside AGY_ALLOWED_FLAGS,
// skipping the value position that immediately follows a value-taking
// flag so a value's own content (an order's "---" front matter, a path, a
// model id) is never itself checked as if it were a flag. A second,
// independently callable safety net alongside the allowlist used to build
// the command in the first place, so --check can prove neither path ever
// lets an unlisted flag (in particular --dangerously-skip-permissions or
// --sandbox) reach the argv, in a real flag position.
export function assertOnlyAllowedAgyFlags(args) {
  let skipNext = false;
  for (const token of args) {
    if (skipNext) {
      skipNext = false;
      continue;
    }
    if (typeof token === 'string' && token.startsWith('--')) {
      if (!AGY_ALLOWED_FLAGS.includes(token)) {
        throw new Error(`agy argv carries a flag outside the fixed allowlist: "${token}"`);
      }
      if (AGY_VALUE_TAKING_FLAGS.has(token)) {
        skipNext = true;
      }
    }
  }
  return true;
}

const GEMINI_MODEL_RE = /^gemini-/;

// Lane 4 addendum L1 (round 4 completion review): the agy allow-rule
// (checkAgyAllowRules above) only grants write_file access under
// /Users/anthony/.claude/worktrees, so a --worktree outside that root
// would ask agy to write somewhere its own allow-rule was never scoped to
// cover, no matter how the rest of the readiness gate came out. `root` is
// a parameter (not hard-coded to DEFAULT_WORKTREE_ROOT here) purely so
// --check can point this at a scratch stand-in for its own many
// unrelated fixtures; planLaunch itself always resolves against the real
// DEFAULT_WORKTREE_ROOT unless a caller explicitly overrides it.
export function assertWorktreeUnderRoot(worktreePath, root) {
  const resolvedWorktree = path.resolve(worktreePath);
  const resolvedRoot = path.resolve(root);
  const relative = path.relative(resolvedRoot, resolvedWorktree);
  const isUnderRoot = relative !== '' && relative !== '..' && !relative.startsWith(`..${path.sep}`) && !path.isAbsolute(relative);
  if (!isUnderRoot) {
    throw new Error(
      `--worktree must be a path under ${resolvedRoot} (the worktrees root the agy allow-rule grants write access to); got ${resolvedWorktree}`
    );
  }
  return resolvedWorktree;
}

export function buildAgyCommand({ orderText, worktree, model, effort, timeoutMin }) {
  if (!GEMINI_MODEL_RE.test(String(model))) {
    throw new Error(`refusing to build an agy command for non-Gemini model "${model}"; agy only ever runs a gemini-* model`);
  }
  const args = [
    '--print',
    orderText,
    '--add-dir',
    worktree,
    '--mode',
    'accept-edits',
    '--model',
    model,
    '--effort',
    effort,
    '--print-timeout',
    `${timeoutMin}m`,
    '--disable-slash-commands',
    '--output-format',
    'text',
  ];
  assertOnlyAllowedAgyFlags(args);
  return { command: 'agy', args };
}

const DEFAULT_AGY_MODEL = 'gemini-3.8-flash-high';

// Strips a trailing agy effort suffix (-high, -medium, -low) from a model
// id, mapping an agy runtime id to the Lane Planner catalog's model id
// (Lane 4 addendum M4, round 4 completion review): the catalog
// (dashboard/lane-planner/catalog.js, read by pool-preflight.mjs) knows
// "gemini-3.8-flash" but not "gemini-3.8-flash-high" -- effort is a
// separate concern from the model id there, same as pool-preflight.mjs's
// own header comment already says. This never touches the id actually
// sent to agy itself (buildAgyCommand's --model argv value keeps the full
// agy id, suffix included); it only affects what is asked of
// pool-preflight.
const AGY_EFFORT_SUFFIX_RE = /-(?:high|medium|low)$/;

export function catalogModelIdForAgy(agyModelId) {
  return String(agyModelId).replace(AGY_EFFORT_SUFFIX_RE, '');
}

// ---------------------------------------------------------------------
// planLaunch: resolves defaults, applies the codex-drop and agy gates, and
// builds the command to run. Reads files (the order text, the agy
// settings file) but never writes anything and never spawns anything, so
// --check can drive it directly against fixtures. Returns either
// { refused: true, code, reason, spillMessage? } or a runnable plan.
// ---------------------------------------------------------------------

export function planLaunch({
  runTree,
  laneId,
  orderPath,
  runtime,
  worktree,
  model,
  effort,
  timeoutMin,
  agySettingsPath,
  worktreeRoot,
}) {
  validateLaneId(laneId);

  if (runtime === 'codex') {
    return { refused: true, code: 'codex-unsupported', reason: 'codex is not launched by lane-launch.mjs', spillMessage: codexUnsupportedMessage(laneId) };
  }
  if (runtime !== 'agy') {
    throw new Error(`--runtime must be "agy" (codex is refused, not accepted; got: ${runtime})`);
  }
  if (!orderPath || !fs.existsSync(orderPath)) {
    throw new Error(`--order file not found: ${orderPath}`);
  }

  const effectiveWorktreeRoot = worktreeRoot || DEFAULT_WORKTREE_ROOT;
  const resolvedWorktree = worktree
    ? assertWorktreeUnderRoot(worktree, effectiveWorktreeRoot)
    : path.join(effectiveWorktreeRoot, laneId);
  const resolvedModel = model || DEFAULT_AGY_MODEL;
  const resolvedEffort = effort || 'high';
  const resolvedTimeout = timeoutMin || 45;

  const settingsPath = agySettingsPath || DEFAULT_AGY_SETTINGS_PATH;
  const allowCheck = checkAgyAllowRules(settingsPath);
  if (!allowCheck.ok) {
    return { refused: true, code: 'agy-not-ready', reason: allowCheck.reason, spillMessage: spillInstruction(laneId) };
  }

  if (!GEMINI_MODEL_RE.test(resolvedModel)) {
    return {
      refused: true,
      code: 'bad-model',
      reason: `--model "${resolvedModel}" is not a Gemini id; agy only ever runs a gemini-* model`,
      spillMessage: spillInstruction(laneId),
    };
  }

  if (!fs.existsSync(resolvedWorktree) || !fs.statSync(resolvedWorktree).isDirectory()) {
    throw new Error(`worktree does not exist: ${resolvedWorktree}`);
  }

  const orderText = fs.readFileSync(orderPath, 'utf8');
  const { command, args } = buildAgyCommand({
    orderText,
    worktree: resolvedWorktree,
    model: resolvedModel,
    effort: resolvedEffort,
    timeoutMin: resolvedTimeout,
  });
  return {
    refused: false,
    runtime: 'agy',
    command,
    args,
    cwd: resolvedWorktree,
    worktree: resolvedWorktree,
    model: resolvedModel,
    effort: resolvedEffort,
    timeoutMin: resolvedTimeout,
  };
}

// ---------------------------------------------------------------------
// Pool preflight (informational only): spawns pool-preflight.mjs next to
// this script and returns its one printed line, or a note that it could
// not be run. Never blocks or changes the launch decision (decision 7:
// pool-preflight only prints; lane-launch only launches and records).
// ---------------------------------------------------------------------

export function preflightPoolLine(modelId, statusPath) {
  const catalogModelId = catalogModelIdForAgy(modelId);
  const result = spawnSync(
    process.execPath,
    [POOL_PREFLIGHT_SCRIPT, '--lane', catalogModelId, '--status', statusPath || REAL_STATUS_PATH],
    { encoding: 'utf8' }
  );
  if (result.error) {
    return `pool: preflight unavailable (${result.error.message})`;
  }
  const line = (result.stdout || '').trim().split('\n')[0];
  return line || `pool: preflight produced no output (exit ${result.status})`;
}

// ---------------------------------------------------------------------
// Side-effecting launch: spawn detached via plain nohup, write the pid
// file, and record the new state through lane-record.mjs.
// ---------------------------------------------------------------------

// A real (event-loop-yielding) async sleep, not a synchronous busy-wait.
// This matters specifically for --check's exit-detection poll below: Node
// only reaps an exited detached child (clearing its zombie entry, which is
// what makes a later process.kill(pid, 0) correctly report "gone") when its
// own event loop gets to run; a synchronous blocking sleep (Atomics.wait)
// would starve that loop for the whole poll window and make a process that
// has already finished look permanently "alive".
function sleepMs(ms) {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function runLaneRecord(runTree, args) {
  const result = spawnSync(process.execPath, [LANE_RECORD_SCRIPT, runTree, ...args], { encoding: 'utf8' });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    throw new Error(`lane-record.mjs ${args[0]} exited with code ${result.status}: ${(result.stderr || result.stdout || '').trim()}`);
  }
  return result.stdout;
}

// Spawns { command, args } detached via "/usr/bin/nohup <command>
// <args...>", cwd set to opts.cwd, stdout+stderr redirected to outPath,
// and returns the child's pid without waiting for it to finish.
function spawnDetachedViaNohup(command, args, { cwd, outPath }) {
  const outFd = fs.openSync(outPath, 'w');
  let child;
  try {
    child = spawn('/usr/bin/nohup', [command, ...args], {
      cwd,
      detached: true,
      stdio: ['ignore', outFd, outFd],
    });
  } finally {
    fs.closeSync(outFd);
  }
  child.unref();
  return child.pid;
}

// Executes an already-built, non-refused plan: creates <run-tree>/launch/,
// starts the detached process, writes the pid file, and records state
// "running" plus a launch log entry through lane-record.mjs. Returns the
// output file path (what the CLI prints per the settled interface).
export function executeLaunch(plan, { runTree, laneId }) {
  if (plan.refused) {
    throw new Error('executeLaunch called with a refused plan; check plan.refused first');
  }
  const launchDir = path.join(runTree, 'launch');
  fs.mkdirSync(launchDir, { recursive: true });
  const outPath = path.join(launchDir, `${laneId}.out`);
  const pidPath = path.join(launchDir, `${laneId}.pid`);

  const pid = spawnDetachedViaNohup(plan.command, plan.args, { cwd: plan.cwd, outPath });
  fs.writeFileSync(pidPath, `${pid}\n`, 'utf8');

  runLaneRecord(runTree, [
    'set',
    laneId,
    'state=running',
    `model=${plan.model}`,
    `worktree=${plan.worktree}`,
    `runner=${plan.runtime}`,
  ]);
  runLaneRecord(runTree, ['log', laneId, `launched: ${plan.runtime} ${plan.model}`]);

  return { outPath, pidPath, pid };
}

// ---------------------------------------------------------------------
// --collect: read the finished output, set state landed (or blocked when
// the output shows agy did nothing), log it.
// ---------------------------------------------------------------------

// agy exits 0 even when it did no work: a tool refused in headless mode
// ("no output produced ... auto-denied"), a used-up Gemini bucket (429
// RESOURCE_EXHAUSTED, printed only on stderr), or an empty reply. Runs on
// 2026-09-10 (mothers-love color polish) and 2026-09-17 (instruction refactor)
// were recorded landed that way. Such output lands the lane as blocked.
const FAILED_OUTPUT_PATTERNS = [/no output produced/i, /was auto-denied/i, /RESOURCE_EXHAUSTED/];

export function failedOutputReason(text) {
  const withoutExitLine = String(text).replace(/^agy exit=\d+\s*$/gm, '');
  if (!withoutExitLine.trim()) return 'empty output';
  const hit = FAILED_OUTPUT_PATTERNS.find((re) => re.test(withoutExitLine));
  return hit ? `output matches ${hit}` : null;
}

function isPidAlive(pid) {
  if (!Number.isFinite(pid)) return false;
  try {
    process.kill(pid, 0);
    return true;
  } catch {
    return false;
  }
}

export function collectLane({ runTree, laneId, outputPath }) {
  validateLaneId(laneId);
  const launchDir = path.join(runTree, 'launch');
  const outPath = outputPath || path.join(launchDir, `${laneId}.out`);
  const pidPath = path.join(launchDir, `${laneId}.pid`);

  if (!fs.existsSync(outPath)) {
    throw new Error(`no launch output found at ${outPath}; has this lane been launched?`);
  }

  let pid = null;
  if (fs.existsSync(pidPath)) {
    pid = parseInt(fs.readFileSync(pidPath, 'utf8').trim(), 10);
  }
  if (isPidAlive(pid)) {
    return { collected: false, reason: `process still running (pid ${pid})`, outPath };
  }

  const failure = failedOutputReason(fs.readFileSync(outPath, 'utf8'));
  const state = failure ? 'blocked' : 'landed';
  runLaneRecord(runTree, ['set', laneId, `state=${state}`]);
  runLaneRecord(runTree, ['log', laneId, failure ? `blocked, ${failure}` : 'landed', '--body-file', outPath]);
  return { collected: true, outPath, state, failure };
}

// ---------------------------------------------------------------------
// --check: self-test against fixtures, using /bin/sh as a stand-in for the
// real agy binary so this never spends a real pool call or depends on
// network access.
// ---------------------------------------------------------------------

async function runCheck() {
  const fixtureDir = path.join(SCRIPT_DIR, 'fixtures', 'lane-launch');
  const results = [];
  const record = (name, pass, detail) => {
    results.push({ name, pass });
    console.log(`[${pass ? 'PASS' : 'FAIL'}] ${name}${detail ? ' - ' + detail : ''}`);
  };

  // --- pure checks: allow-rule gate (exact string match) -----------------
  const withAllow = JSON.parse(fs.readFileSync(path.join(fixtureDir, 'agy-settings-with-allow.json'), 'utf8'));
  const withoutAllow = JSON.parse(fs.readFileSync(path.join(fixtureDir, 'agy-settings-without-allow.json'), 'utf8'));
  const nearMiss = JSON.parse(fs.readFileSync(path.join(fixtureDir, 'agy-settings-near-miss.json'), 'utf8'));
  record('the exact required entry passes the gate', hasExactAgyWorktreeAllow(withAllow) === true);
  record('a settings doc missing the entry fails the gate', hasExactAgyWorktreeAllow(withoutAllow) === false);
  record(
    'a near-miss entry (different glob shape) fails the exact-match gate',
    hasExactAgyWorktreeAllow(nearMiss) === false
  );

  const checkWith = checkAgyAllowRules(path.join(fixtureDir, 'agy-settings-with-allow.json'));
  record('checkAgyAllowRules: ok when the exact entry is present', checkWith.ok === true);
  const checkWithout = checkAgyAllowRules(path.join(fixtureDir, 'agy-settings-without-allow.json'));
  record('checkAgyAllowRules: not ok when the entry is absent', checkWithout.ok === false);
  const checkNearMiss = checkAgyAllowRules(path.join(fixtureDir, 'agy-settings-near-miss.json'));
  record('checkAgyAllowRules: not ok for a near-miss glob shape', checkNearMiss.ok === false);
  const checkMalformed = checkAgyAllowRules(path.join(fixtureDir, 'agy-settings-malformed.json'));
  record('checkAgyAllowRules: unreadable/malformed settings fail closed, not throw', checkMalformed.ok === false);
  const checkMissing = checkAgyAllowRules(path.join(fixtureDir, 'does-not-exist.json'));
  record('checkAgyAllowRules: a missing settings file fails closed', checkMissing.ok === false);

  // --- pure checks: command construction and the fixed flag allowlist ---
  const agyCmd = buildAgyCommand({
    orderText: 'ORDER TEXT HERE',
    worktree: '/tmp/wt/L1',
    model: 'gemini-3.8-flash',
    effort: 'high',
    timeoutMin: 45,
  });
  record('agy command is the agy binary', agyCmd.command === 'agy');
  record('agy command carries --print with the order text verbatim', agyCmd.args[0] === '--print' && agyCmd.args[1] === 'ORDER TEXT HERE');
  record('agy command carries --add-dir with the worktree', agyCmd.args.includes('--add-dir') && agyCmd.args.includes('/tmp/wt/L1'));
  record('agy command carries --mode accept-edits', agyCmd.args.includes('--mode') && agyCmd.args.includes('accept-edits'));
  record('agy command carries the model and effort', agyCmd.args.includes('--model') && agyCmd.args.includes('gemini-3.8-flash') && agyCmd.args.includes('--effort') && agyCmd.args.includes('high'));
  record('agy command formats the timeout as "<n>m"', agyCmd.args.includes('--print-timeout') && agyCmd.args.includes('45m'));
  record('agy command disables slash commands and sets text output', agyCmd.args.includes('--disable-slash-commands') && agyCmd.args.includes('--output-format') && agyCmd.args.includes('text'));
  record('the built argv never carries --dangerously-skip-permissions', !agyCmd.args.includes('--dangerously-skip-permissions'));
  record('the built argv never carries --sandbox', !agyCmd.args.includes('--sandbox'));
  record('assertOnlyAllowedAgyFlags accepts the real built argv', assertOnlyAllowedAgyFlags(agyCmd.args) === true);

  let threwUnknownFlag = false;
  try {
    assertOnlyAllowedAgyFlags(['--print', 'x', '--dangerously-skip-permissions']);
  } catch {
    threwUnknownFlag = true;
  }
  record('assertOnlyAllowedAgyFlags rejects --dangerously-skip-permissions', threwUnknownFlag);

  let threwSandboxFlag = false;
  try {
    assertOnlyAllowedAgyFlags(['--print', 'x', '--sandbox', 'workspace-write']);
  } catch {
    threwSandboxFlag = true;
  }
  record('assertOnlyAllowedAgyFlags rejects --sandbox', threwSandboxFlag);

  // --- L3 (round 4 completion review): an order's own text is a value,
  // never scanned as argv, so YAML front matter starting with "---" is
  // accepted, while a stray disallowed flag in a real flag position is
  // still refused ---------------------------------------------------------
  const yamlFrontMatterOrder = '---\ntitle: Lane order\n---\n\nBody text here.';
  const yamlOrderCmd = buildAgyCommand({
    orderText: yamlFrontMatterOrder,
    worktree: '/tmp/wt/L1',
    model: 'gemini-3.8-flash',
    effort: 'high',
    timeoutMin: 45,
  });
  let yamlOrderAccepted = false;
  try {
    yamlOrderAccepted = assertOnlyAllowedAgyFlags(yamlOrderCmd.args) === true;
  } catch {
    yamlOrderAccepted = false;
  }
  record('an order starting with YAML front matter ("---") is accepted, not refused as a stray flag', yamlOrderAccepted);

  let threwStraySandboxAlongsideYamlOrder = false;
  try {
    assertOnlyAllowedAgyFlags(['--print', yamlFrontMatterOrder, '--add-dir', '/tmp/wt/L1', '--sandbox', 'workspace-write']);
  } catch {
    threwStraySandboxAlongsideYamlOrder = true;
  }
  record(
    'a stray --sandbox in a real flag position is still refused even alongside a YAML-front-matter order value',
    threwStraySandboxAlongsideYamlOrder
  );

  let threwStraySkipPermissionsAnywhere = false;
  try {
    assertOnlyAllowedAgyFlags(['--print', yamlFrontMatterOrder, '--model', 'gemini-3.8-flash', '--dangerously-skip-permissions']);
  } catch {
    threwStraySkipPermissionsAnywhere = true;
  }
  record(
    'a stray --dangerously-skip-permissions after real flags is still refused alongside a YAML-front-matter order value',
    threwStraySkipPermissionsAnywhere
  );

  let threwNonGeminiModel = false;
  let nonGeminiMessage = '';
  try {
    buildAgyCommand({ orderText: 'x', worktree: '/tmp/wt', model: 'sonnet-5', effort: 'high', timeoutMin: 45 });
  } catch (err) {
    threwNonGeminiModel = true;
    nonGeminiMessage = err.message;
  }
  record('buildAgyCommand refuses a non-Gemini model', threwNonGeminiModel);
  record('the refusal names the rejected model', nonGeminiMessage.includes('sonnet-5'));

  // --- planLaunch: fixtures -------------------------------------------
  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'lane-launch-check-'));
  const runTree = path.join(tmpDir, 'run-tree');
  fs.cpSync(path.join(fixtureDir, 'run-tree'), runTree, { recursive: true });
  const orderPath = path.join(fixtureDir, 'order.md');
  const worktree = path.join(tmpDir, 'worktree-L1');
  fs.mkdirSync(worktree, { recursive: true });

  // (a) codex is refused, never accepted, always exit-2-shaped.
  const codexPlan = planLaunch({ runTree, laneId: 'L1', orderPath, runtime: 'codex', worktree, worktreeRoot: tmpDir });
  record('planLaunch refuses codex outright', codexPlan.refused === true && codexPlan.code === 'codex-unsupported');
  record('the codex refusal names the codex-dispatch skill', codexPlan.spillMessage.includes('codex-dispatch'));
  record('a codex refusal never touches the filesystem', !fs.existsSync(path.join(runTree, 'launch')));

  let threwOtherRuntime = false;
  try {
    planLaunch({ runTree, laneId: 'L1', orderPath, runtime: 'claude', worktree, worktreeRoot: tmpDir });
  } catch {
    threwOtherRuntime = true;
  }
  record('planLaunch rejects a runtime that is neither agy nor codex (never a Claude helper)', threwOtherRuntime);

  // (b) exact allow-rule gate.
  const refusedPlan = planLaunch({
    runTree,
    laneId: 'L1',
    orderPath,
    runtime: 'agy',
    worktree,
    worktreeRoot: tmpDir,
    agySettingsPath: path.join(fixtureDir, 'agy-settings-without-allow.json'),
  });
  record('planLaunch refuses agy when the exact allow-rule is absent', refusedPlan.refused === true && refusedPlan.code === 'agy-not-ready');
  record('the refusal names the missing exact permission string', refusedPlan.reason.includes(REQUIRED_AGY_ALLOW_ENTRY));
  record('the refusal carries a spill instruction naming Sonnet 5', /Sonnet 5/.test(refusedPlan.spillMessage));
  const laneFileBeforeRefusal = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'), 'utf8');
  record('a refused plan is never executed (no launch dir created)', !fs.existsSync(path.join(runTree, 'launch')));
  record('a refused plan leaves the lane record untouched', /^state: planned$/m.test(laneFileBeforeRefusal));

  const nearMissPlan = planLaunch({
    runTree,
    laneId: 'L1',
    orderPath,
    runtime: 'agy',
    worktree,
    worktreeRoot: tmpDir,
    agySettingsPath: path.join(fixtureDir, 'agy-settings-near-miss.json'),
  });
  record('planLaunch refuses agy for a near-miss glob shape too (exact match only)', nearMissPlan.refused === true && nearMissPlan.code === 'agy-not-ready');

  // (b)+(c) allowed path, real recipe shape end to end, default model is
  // the agy id with its effort suffix (Lane 4 addendum M4).
  const allowedPlan = planLaunch({
    runTree,
    laneId: 'L1',
    orderPath,
    runtime: 'agy',
    worktree,
    worktreeRoot: tmpDir,
    agySettingsPath: path.join(fixtureDir, 'agy-settings-with-allow.json'),
  });
  record('planLaunch allows agy when the exact allow-rule is present', allowedPlan.refused === false);
  record('the resolved plan defaults to the gemini-3.8-flash-high agy model id', allowedPlan.model === 'gemini-3.8-flash-high');
  record('the resolved plan defaults to a 45 minute agy timeout', allowedPlan.timeoutMin === 45);
  record('the resolved plan carries the order text through into --print', allowedPlan.args.includes(fs.readFileSync(orderPath, 'utf8')));
  record('the built argv still carries the full agy model id, effort suffix included', allowedPlan.args.includes('--model') && allowedPlan.args.includes('gemini-3.8-flash-high'));

  // (c) a non-Gemini --model is refused even when the allow-rule is fine.
  const badModelPlan = planLaunch({
    runTree,
    laneId: 'L1',
    orderPath,
    runtime: 'agy',
    worktree,
    worktreeRoot: tmpDir,
    model: 'sonnet-5',
    agySettingsPath: path.join(fixtureDir, 'agy-settings-with-allow.json'),
  });
  record('planLaunch refuses a non-Gemini --model even with the allow-rule present', badModelPlan.refused === true && badModelPlan.code === 'bad-model');
  record('a bad-model refusal never touches the filesystem', !fs.existsSync(path.join(runTree, 'launch')));

  let threwMissingOrder = false;
  try {
    planLaunch({ runTree, laneId: 'L1', orderPath: path.join(tmpDir, 'no-such-order.md'), runtime: 'agy', worktree, worktreeRoot: tmpDir });
  } catch {
    threwMissingOrder = true;
  }
  record('planLaunch throws when the order file does not exist', threwMissingOrder);

  let threwMissingWorktree = false;
  try {
    planLaunch({
      runTree,
      laneId: 'L1',
      orderPath,
      runtime: 'agy',
      worktree: path.join(tmpDir, 'no-such-worktree'),
      worktreeRoot: tmpDir,
      agySettingsPath: path.join(fixtureDir, 'agy-settings-with-allow.json'),
    });
  } catch {
    threwMissingWorktree = true;
  }
  record('planLaunch throws when the worktree directory does not exist', threwMissingWorktree);

  // --- L1 (round 4 completion review): worktree containment against the
  // REAL worktrees root, not a fixture override -- this is the one place
  // --check touches /Users/anthony/.claude/worktrees directly, since the
  // containment boundary itself is what is under test. A temp directory
  // is created directly under the real root for the accepted case and
  // removed afterward. --------------------------------------------------
  let threwOutsideWorktreeRoot = false;
  let outsideWorktreeRootMessage = '';
  try {
    planLaunch({
      runTree,
      laneId: 'L1',
      orderPath,
      runtime: 'agy',
      worktree: '/Users/anthony/Projects',
      agySettingsPath: path.join(fixtureDir, 'agy-settings-with-allow.json'),
    });
  } catch (err) {
    threwOutsideWorktreeRoot = true;
    outsideWorktreeRootMessage = err.message;
  }
  record('planLaunch refuses a --worktree outside the real worktrees root', threwOutsideWorktreeRoot);
  record('the refusal names the real worktrees root', outsideWorktreeRootMessage.includes(DEFAULT_WORKTREE_ROOT));

  const realWorktreeUnderRoot = fs.mkdtempSync(path.join(DEFAULT_WORKTREE_ROOT, 'lane-launch-check-'));
  try {
    const underRealRootPlan = planLaunch({
      runTree,
      laneId: 'L1',
      orderPath,
      runtime: 'agy',
      worktree: realWorktreeUnderRoot,
      agySettingsPath: path.join(fixtureDir, 'agy-settings-with-allow.json'),
    });
    record('planLaunch accepts a real --worktree that sits under the real worktrees root', underRealRootPlan.refused === false);
  } finally {
    try {
      fs.rmSync(realWorktreeUnderRoot, { recursive: true, force: true });
    } catch {
      // best effort cleanup only
    }
  }

  // --- M4 (round 4 completion review): the model id fed to pool-preflight
  // is the catalog id, with any agy effort suffix stripped, while the
  // built agy argv still carries the full agy id ------------------------
  record('catalogModelIdForAgy strips a -high suffix', catalogModelIdForAgy('gemini-3.8-flash-high') === 'gemini-3.8-flash');
  record('catalogModelIdForAgy strips a -medium suffix', catalogModelIdForAgy('gemini-3.8-flash-medium') === 'gemini-3.8-flash');
  record('catalogModelIdForAgy strips a -low suffix', catalogModelIdForAgy('gemini-3.8-flash-low') === 'gemini-3.8-flash');
  record('catalogModelIdForAgy leaves a plain catalog id unchanged (no suffix to strip)', catalogModelIdForAgy('gemini-3.8-flash') === 'gemini-3.8-flash');

  const poolLineWithSuffix = preflightPoolLine('gemini-3.8-flash-high', path.join(fixtureDir, '..', 'pool-preflight', 'status-headroom.json'));
  record(
    'preflightPoolLine maps the agy effort-suffixed id to the catalog id before asking pool-preflight',
    poolLineWithSuffix.includes('gemini-3.8-flash') && !poolLineWithSuffix.includes('unknown')
  );

  // --- executeLaunch / collectLane: full detach-and-record cycle, using
  // /bin/sh as a stand-in so this never runs a real agy process.
  const quickPlan = {
    refused: false,
    runtime: 'agy',
    command: '/bin/sh',
    args: ['-c', 'printf "stub agy output\\n"; exit 0'],
    cwd: worktree,
    worktree,
    model: 'gemini-3.8-flash',
    effort: 'high',
    timeoutMin: 1,
  };
  const launched = executeLaunch(quickPlan, { runTree, laneId: 'L1' });
  record('executeLaunch returns the output file path', launched.outPath === path.join(runTree, 'launch', 'L1.out'));
  record('executeLaunch writes a pid file', fs.existsSync(launched.pidPath));

  const laneFileAfterLaunch = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'), 'utf8');
  record('executeLaunch records state running', /^state: running$/m.test(laneFileAfterLaunch));
  record('executeLaunch records the resolved model', /^model: gemini-3\.8-flash$/m.test(laneFileAfterLaunch));
  record('executeLaunch records the worktree', laneFileAfterLaunch.includes(`worktree: ${worktree}`));

  // Give the quick stand-in process a moment to actually exit before
  // collecting (it prints one line and exits immediately, but the detached
  // spawn is still asynchronous from this process's point of view).
  let exited = false;
  for (let i = 0; i < 100 && !exited; i++) {
    if (!isPidAlive(launched.pid)) exited = true;
    else await sleepMs(20);
  }
  record('the stand-in process actually exits within the poll window', exited);

  const collected = collectLane({ runTree, laneId: 'L1' });
  record('collectLane reports collected once the process has exited', collected.collected === true);
  const laneFileAfterCollect = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'), 'utf8');
  record('collectLane records state landed', /^state: landed$/m.test(laneFileAfterCollect));

  const logsDir = path.join(runTree, 'logs');
  const logFiles = fs.existsSync(logsDir) ? fs.readdirSync(logsDir) : [];
  record('a launch log entry was appended', logFiles.some((f) => f.includes('L1') && /launch/.test(fs.readFileSync(path.join(logsDir, f), 'utf8'))));
  record(
    'a landed log entry was appended, carrying the captured output',
    logFiles.some((f) => {
      const body = fs.readFileSync(path.join(logsDir, f), 'utf8');
      return body.includes('landed') && body.includes('stub agy output');
    })
  );

  // --collect while the process is still running does not flip the state.
  const slowWorktree = path.join(tmpDir, 'worktree-slow');
  fs.mkdirSync(slowWorktree, { recursive: true });
  const slowPlan = {
    refused: false,
    runtime: 'agy',
    command: '/bin/sh',
    args: ['-c', 'sleep 2'],
    cwd: slowWorktree,
    worktree: slowWorktree,
    model: 'gemini-3.8-flash',
    effort: 'high',
    timeoutMin: 1,
  };
  const slowLaunched = executeLaunch(slowPlan, { runTree, laneId: 'L2' });
  const stillRunningResult = collectLane({ runTree, laneId: 'L2' });
  record('collectLane refuses to collect a still-running process', stillRunningResult.collected === false);
  const laneL2AfterAttempt = fs.readFileSync(path.join(runTree, 'lanes', 'L2.md'), 'utf8');
  record('a still-running collect attempt leaves state as running, not landed', /^state: running$/m.test(laneL2AfterAttempt));
  try {
    process.kill(slowLaunched.pid, 'SIGKILL');
  } catch {
    // already exited; nothing to clean up
  }

  // --collect on output that shows agy did nothing records blocked, not landed.
  record('failedOutputReason: ordinary output is not a failure', failedOutputReason('stub agy output\nagy exit=0\n') === null);
  record('failedOutputReason: an exit line alone counts as empty output', failedOutputReason('agy exit=0\n') === 'empty output');
  record('failedOutputReason: a used-up Gemini bucket is a failure', failedOutputReason('Error: 429 RESOURCE_EXHAUSTED\n') !== null);
  for (const [laneId, script] of [
    ['L3', 'printf "jetski: no output produced, a tool required the command permission, so it was auto-denied.\\n"; exit 0'],
    ['L4', 'exit 0'],
  ]) {
    const deniedWorktree = path.join(tmpDir, `worktree-${laneId}`);
    fs.mkdirSync(deniedWorktree, { recursive: true });
    const laneTemplate = fs.readFileSync(path.join(fixtureDir, 'run-tree', 'lanes', 'L2.md'), 'utf8');
    fs.writeFileSync(path.join(runTree, 'lanes', `${laneId}.md`), laneTemplate.replaceAll('L2', laneId), 'utf8');
    const deniedLaunched = executeLaunch(
      { ...quickPlan, args: ['-c', script], cwd: deniedWorktree, worktree: deniedWorktree },
      { runTree, laneId }
    );
    for (let i = 0; i < 100 && isPidAlive(deniedLaunched.pid); i++) await sleepMs(20);
    const deniedResult = collectLane({ runTree, laneId });
    const laneFile = fs.readFileSync(path.join(runTree, 'lanes', `${laneId}.md`), 'utf8');
    const what = laneId === 'L3' ? 'a refused-tool reply' : 'an empty reply';
    record(`collectLane records ${what} as blocked`, deniedResult.state === 'blocked' && /^state: blocked$/m.test(laneFile));
  }

  let threwCollectMissingOutput = false;
  try {
    collectLane({ runTree, laneId: 'L1', outputPath: path.join(tmpDir, 'no-such-output.out') });
  } catch {
    threwCollectMissingOutput = true;
  }
  record('collectLane throws when no launch output exists at the given path', threwCollectMissingOutput);

  // --- preflightPoolLine: informational, never throws on a bad path -----
  const poolLine = preflightPoolLine('gemini-3.8-flash', path.join(fixtureDir, '..', 'pool-preflight', 'status-headroom.json'));
  record('preflightPoolLine returns a line naming the model', poolLine.includes('gemini-3.8-flash'));

  try {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  } catch {
    // best effort cleanup only
  }

  const failures = results.filter((r) => !r.pass);
  if (failures.length > 0) {
    throw new Error(`${failures.length} of ${results.length} --check assertion(s) failed`);
  }
  console.log(`lane-launch.mjs --check: OK (${results.length} assertions passed)`);
}

// ---------------------------------------------------------------------
// CLI entry point
// ---------------------------------------------------------------------

function usage() {
  console.error('Usage: lane-launch.mjs <run-tree> <lane-id> --order <order.md> --runtime agy');
  console.error('           [--worktree <path>] [--model <id>] [--effort <level>] [--timeout <min>]');
  console.error('           [--agy-settings <path>] [--pool-status <path>]');
  console.error('       lane-launch.mjs <run-tree> <lane-id> --collect [--output <path>]');
  console.error('       lane-launch.mjs --check');
  console.error('Note: codex is not launched here; dispatch it through the codex-dispatch skill.');
}

function parseLaunchFlags(rest) {
  const opts = {};
  for (let i = 0; i < rest.length; i++) {
    const a = rest[i];
    if (a === '--order') opts.orderPath = rest[++i];
    else if (a === '--runtime') opts.runtime = rest[++i];
    else if (a === '--worktree') opts.worktree = rest[++i];
    else if (a === '--model') opts.model = rest[++i];
    else if (a === '--effort') opts.effort = rest[++i];
    else if (a === '--timeout') opts.timeoutMin = Number(rest[++i]);
    else if (a === '--agy-settings') opts.agySettingsPath = rest[++i];
    else if (a === '--pool-status') opts.poolStatusPath = rest[++i];
    else if (a === '--collect') opts.collect = true;
    else if (a === '--output') opts.outputPath = rest[++i];
    else throw new Error(`unrecognized argument: ${a}`);
  }
  return opts;
}

async function main() {
  const argv = process.argv.slice(2);

  if (argv[0] === '--check') {
    await runCheck();
    return;
  }

  if (argv.length < 2) {
    usage();
    process.exitCode = 1;
    return;
  }

  const [runTree, laneId, ...rest] = argv;
  const opts = parseLaunchFlags(rest);

  if (opts.collect) {
    const result = collectLane({ runTree, laneId, outputPath: opts.outputPath });
    if (!result.collected) {
      console.log(`not collected: ${result.reason}`);
      process.exitCode = 1;
      return;
    }
    console.log(result.outPath);
    if (result.failure) {
      console.error(`lane ${laneId} recorded blocked: ${result.failure}. Rerun the lane's checks before assuming its worktree changes are lost.`);
      process.exitCode = 2;
    }
    return;
  }

  if (!opts.orderPath || !opts.runtime) {
    usage();
    process.exitCode = 1;
    return;
  }

  const plan = planLaunch({
    runTree,
    laneId,
    orderPath: opts.orderPath,
    runtime: opts.runtime,
    worktree: opts.worktree,
    model: opts.model,
    effort: opts.effort,
    timeoutMin: opts.timeoutMin,
    agySettingsPath: opts.agySettingsPath,
  });

  if (plan.refused) {
    console.error(`lane-launch.mjs: refusing to launch lane ${laneId}: ${plan.reason}`);
    console.error(plan.spillMessage);
    process.exitCode = 2;
    return;
  }

  const poolLine = preflightPoolLine(plan.model, opts.poolStatusPath);
  console.log(poolLine);

  const { outPath } = executeLaunch(plan, { runTree, laneId });
  console.log(outPath);
}

// Guarded so importing this file as a module (as this script's own --check
// harness effectively could, and as a future caller might) never also runs
// the CLI against that other process's argv.
const isMainModule = process.argv[1] && import.meta.url === `file://${process.argv[1]}`;
if (isMainModule) {
  main().catch((err) => {
    console.error(`lane-launch.mjs: ${(err && err.message) || err}`);
    process.exit(1);
  });
}
