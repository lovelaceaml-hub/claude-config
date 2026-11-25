#!/usr/bin/env node
// lane-launch.mjs - starts one lane's agy helper as a detached background
// process, records its state through lane-record.mjs, and later collects
// its finished output.
//
// Usage:
//   node lane-launch.mjs <run-tree> <lane-id> --order <order.md> --runtime agy
//       [--worktree <path>] [--model <id>] [--effort <level>] [--timeout <min>]
//       [--project <name>] [--section <text>] [--role <role>] [--attempt <n>]
//       [--agy-settings <path>] [--pool-status <path>]
//   node lane-launch.mjs <run-tree> <lane-id> --collect [--output <path>] [--no-ledger]
//   node lane-launch.mjs --check
//
// Ledger (Results tab plan, 2026-10, Lane 5): agy runs with
// --output-format json, so the finished output carries the final reply,
// any denied_actions, and token usage. --collect parses that JSON and
// appends one row to the orchestrator ledger through the codex-dispatch
// skill's ledger-append.sh (model, effort, duration, tokens, outcome
// landed or blocked). --project and --section label that row; without
// them the project is read from the run tree's "Plan file:" path and the
// section is "<Plan ID>/<lane-id>". The ledger path follows ledger-append.sh
// (LEDGER_PATH, default the real ledger); --no-ledger skips the row, and
// LANE_LAUNCH_LEDGER_APPEND overrides the ledger-append.sh path. --check
// always points LEDGER_PATH at a temp file and proves the real ledger is
// untouched.
//
// The agy lane row, field by field (Lane 0 critique ruling 4):
//   dispatch_id   lane-<Plan ID>-<lane-id>-<launch UTC stamp, YYYYMMDDTHHMMSSZ>,
//                 fixed at launch in launch/<lane-id>.meta.json, so a
//                 relaunch of the same lane gets a new id
//   attempt       1, unless --attempt <n> was passed at launch (a rerun)
//   project       --project, else the folder under /Users/anthony/Projects
//                 holding the run tree's "Plan file:", else "unknown"
//   section       --section, else "<Plan ID>/<lane-id>"
//   role          executor, unless --role was passed (the lane order says
//                 otherwise); ledger-append.sh enforces the vocabulary
//   model, effort the agy model id and effort recorded at launch
//                 ("not-recorded" when no launch metadata exists)
//   sandbox       accept-edits (the agy --mode)
//   thread_id     the reply's conversation_id
//   duration_s    the reply's duration_seconds, else launch to output end
//   token columns agy's raw usage numbers, recorded as reported, never
//                 recomputed (Lane 1 reads them per row):
//                   input_tokens        = usage.input_tokens; EXCLUDES cache
//                                         reads (unlike a Codex row, whose
//                                         input includes its cached part)
//                   cached_input_tokens = usage.cache_read_tokens, held
//                                         separately and NOT inside total
//                   output_tokens       = usage.output_tokens, which already
//                                         INCLUDES usage.thinking_tokens
//                                         (thinking is never added again; it
//                                         is only named in the notes)
//                   total_tokens        = usage.total_tokens, which equals
//                                         input_tokens + output_tokens
//                 Live check, 2026-10-02 smoke run: input 85021 + output
//                 6492 = total 91513, thinking 5585, cache reads 333947.
//                 A missing total is filled as input + output only when agy
//                 sent no total. All four are empty, never 0, when agy
//                 reported no usage block.
//   outcome       landed, or blocked when failedOutputReason finds a reason
//                 (any status other than SUCCESS, any non-empty error,
//                 denied_actions, an empty reply, a failure pattern on
//                 stderr, or no parseable JSON reply from a JSON-mode launch)
// --collect exits 0 landed, 2 blocked, 3 when the ledger row could not be
// written (the message prints the row's arguments so it can be re-added).
//   notes         what was collected and anything not recorded
// stdout goes to launch/<lane-id>.out and stderr to launch/<lane-id>.err.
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
//     (run the lane directly as an Opus 5.5 - high helper; the 2026-10-01
//     Opus 5.5 only ruling replaced the earlier Sonnet 5 helper, Lane Planner
//     Wave 2 decision 1) and exits 2, without starting anything. This
//     check is never bypassable by a flag.
//
// (c) The agy command line is built from a fixed flag allowlist (--print,
//     --add-dir, --mode accept-edits, --model, --print-timeout,
//     --disable-slash-commands, --output-format json) and nothing else;
//     buildAgyCommand refuses (throws, caught by the CLI as a refusal,
//     exit 2) to build a command for any --model that does not match
//     only Gemini 4 Hydrogen medium or Gemini 4 Neon medium, and
//     assertOnlyAllowedAgyFlags is a second, independently testable check
//     that no other flag -- in particular never --dangerously-skip-permissions
//     or --sandbox -- can appear in the built argv, and that --output-format
//     only ever carries "json" (the format --collect parses).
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
const DEFAULT_LEDGER_APPEND_SCRIPT = '/Users/anthony/.claude/skills/codex-dispatch/scripts/ledger-append.sh';
const PROJECTS_ROOT = '/Users/anthony/Projects';

// The one agy output format this script asks for and knows how to parse.
const AGY_OUTPUT_FORMAT = 'json';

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
    `spill: run lane ${laneId} directly as an Opus 5.5 · high helper instead of dispatching to agy ` +
    `(Lane Planner Wave 2 decision 1: agy only once the scoped allow-rules are in place; until then, ` +
    `Claude helpers directly, per the gate; Claude helpers are Opus 5.5 only since 2026-10-01)`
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
  for (let i = 0; i < args.length; i++) {
    const token = args[i];
    if (typeof token === 'string' && token.startsWith('--')) {
      if (!AGY_ALLOWED_FLAGS.includes(token)) {
        throw new Error(`agy argv carries a flag outside the fixed allowlist: "${token}"`);
      }
      if (token === '--output-format' && args[i + 1] !== AGY_OUTPUT_FORMAT) {
        throw new Error(`agy --output-format must be "${AGY_OUTPUT_FORMAT}" (the format --collect parses); got "${args[i + 1]}"`);
      }
      if (AGY_VALUE_TAKING_FLAGS.has(token)) {
        i += 1;
      }
    }
  }
  return true;
}

const DEFAULT_AGY_MODEL = 'gemini-4-hydrogen-medium';
const ALLOWED_AGY_MODELS = new Set([DEFAULT_AGY_MODEL, 'gemini-4-neon-medium']);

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
  if (!ALLOWED_AGY_MODELS.has(model) || effort !== 'medium') {
    throw new Error(`agy requires Hydrogen or Neon with medium effort; got "${model}" at "${effort}"`);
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
    '--print-timeout',
    `${timeoutMin}m`,
    '--disable-slash-commands',
    '--output-format',
    AGY_OUTPUT_FORMAT,
  ];
  assertOnlyAllowedAgyFlags(args);
  return { command: 'agy', args };
}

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
  project,
  section,
  role,
  attempt,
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
  const resolvedEffort = effort || 'medium';
  const resolvedTimeout = timeoutMin || 45;

  const settingsPath = agySettingsPath || DEFAULT_AGY_SETTINGS_PATH;
  const allowCheck = checkAgyAllowRules(settingsPath);
  if (!allowCheck.ok) {
    return { refused: true, code: 'agy-not-ready', reason: allowCheck.reason, spillMessage: spillInstruction(laneId) };
  }

  if (!ALLOWED_AGY_MODELS.has(resolvedModel) || resolvedEffort !== 'medium') {
    return {
      refused: true,
      code: 'bad-model',
      reason: `agy requires Hydrogen or Neon with medium effort; got "${resolvedModel}" at "${resolvedEffort}"`,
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
    ledgerLabels: {
      project: project || null,
      section: section || null,
      role: role || 'executor',
      attempt: attempt ? String(attempt) : '1',
    },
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
// <args...>", cwd set to opts.cwd, stdout redirected to outPath and stderr
// to errPath (kept apart so the agy JSON reply on stdout is never mixed
// with stderr lines such as a 429 RESOURCE_EXHAUSTED; Lane 0 critique
// ruling 1), and returns the child's pid without waiting for it to finish.
function spawnDetachedViaNohup(command, args, { cwd, outPath, errPath }) {
  const outFd = fs.openSync(outPath, 'w');
  const errFd = fs.openSync(errPath, 'w');
  let child;
  try {
    child = spawn('/usr/bin/nohup', [command, ...args], {
      cwd,
      detached: true,
      stdio: ['ignore', outFd, errFd],
    });
  } finally {
    fs.closeSync(outFd);
    fs.closeSync(errFd);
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
  const errPath = path.join(launchDir, `${laneId}.err`);
  const pidPath = path.join(launchDir, `${laneId}.pid`);

  const startedAt = new Date();
  const pid = spawnDetachedViaNohup(plan.command, plan.args, { cwd: plan.cwd, outPath, errPath });
  fs.writeFileSync(pidPath, `${pid}\n`, 'utf8');
  writeLaunchMeta(runTree, laneId, plan, startedAt);

  runLaneRecord(runTree, [
    'set',
    laneId,
    'state=running',
    `model=${plan.model}`,
    `worktree=${plan.worktree}`,
    `runner=${plan.runtime}`,
  ]);
  runLaneRecord(runTree, ['log', laneId, `launched: ${plan.runtime} ${plan.model}`]);

  return { outPath, errPath, pidPath, pid };
}

// ---------------------------------------------------------------------
// Launch metadata: what --collect needs to write the ledger row (start
// time, model, effort, labels). Written next to the pid file at launch.
// ---------------------------------------------------------------------

function launchMetaPath(runTree, laneId) {
  return path.join(runTree, 'launch', `${laneId}.meta.json`);
}

// Reads "Plan ID:" and "Plan file:" from the run tree's INDEX.md. Missing
// file or fields give nulls, never a throw.
export function readRunTreeIdentity(runTree) {
  let text = '';
  try {
    text = fs.readFileSync(path.join(runTree, 'INDEX.md'), 'utf8');
  } catch {
    return { planId: null, planFile: null };
  }
  const field = (name) => {
    const m = text.match(new RegExp(`^${name}:[ \\t]*(.+?)[ \\t]*$`, 'm'));
    return m ? m[1] : null;
  };
  return { planId: field('Plan ID'), planFile: field('Plan file') };
}

// The project a ledger row is filed under: the folder right below
// /Users/anthony/Projects that holds the plan file, else "unknown".
export function projectFromPlanFile(planFile) {
  if (!planFile) return 'unknown';
  const relative = path.relative(PROJECTS_ROOT, path.resolve(planFile));
  if (!relative || relative.startsWith('..') || path.isAbsolute(relative)) return 'unknown';
  const first = relative.split(path.sep)[0];
  return first && first !== path.basename(relative) ? first : 'unknown';
}

function compactUtcStamp(date) {
  return date.toISOString().replace(/[-:]/g, '').replace(/\.\d+Z$/, 'Z');
}

function writeLaunchMeta(runTree, laneId, plan, startedAt) {
  const labels = plan.ledgerLabels || {};
  const identity = readRunTreeIdentity(runTree);
  const planId = identity.planId || path.basename(path.resolve(runTree));
  const meta = {
    laneId,
    startedAt: startedAt.toISOString(),
    dispatchId: `lane-${planId}-${laneId}-${compactUtcStamp(startedAt)}`,
    attempt: labels.attempt || '1',
    project: labels.project || projectFromPlanFile(identity.planFile),
    section: labels.section || `${planId}/${laneId}`,
    role: labels.role || 'executor',
    model: plan.model,
    effort: plan.effort,
    mode: 'accept-edits',
    timeoutMin: plan.timeoutMin,
    worktree: plan.worktree,
  };
  fs.writeFileSync(launchMetaPath(runTree, laneId), `${JSON.stringify(meta, null, 2)}\n`, 'utf8');
  return meta;
}

function readLaunchMeta(runTree, laneId) {
  try {
    return JSON.parse(fs.readFileSync(launchMetaPath(runTree, laneId), 'utf8'));
  } catch {
    return null;
  }
}

// ---------------------------------------------------------------------
// agy JSON output parsing (ported from the retired AI OS antigravity
// parser, runtime/providers/antigravity/parser.mjs). The real agy reply
// with --output-format json is one object:
//   { conversation_id, status, response, duration_seconds, num_turns,
//     usage: { input_tokens, output_tokens, thinking_tokens,
//              cache_read_tokens, total_tokens },
//     denied_actions?: [{ action, display_name }] }
// stdout (<lane>.out) and stderr (<lane>.err) are captured separately. The
// LAST reply object on stdout is the one parsed (Lane 0 critique ruling 1);
// any other stdout text is kept as `noise`. The failure patterns (429
// RESOURCE_EXHAUSTED, "no output produced", auto-denied) are matched
// against that noise plus all of stderr, never against the reply text.
// A lane launched before the split has stderr inside its .out file; the
// noise check still finds it there.
// ---------------------------------------------------------------------

const AGY_EXIT_LINE_RE = /^agy exit=\d+\s*$/gm;

function tryParseObject(text) {
  try {
    const value = JSON.parse(text);
    return value !== null && typeof value === 'object' && !Array.isArray(value) ? value : null;
  } catch {
    return null;
  }
}

const AGY_REPLY_KEYS = ['response', 'result', 'usage', 'conversation_id', 'denied_actions', 'error', 'status'];

// Finds the LAST agy reply object in stdout: the whole text if it parses,
// else, scanning line-start "{" positions from the last one backwards, the
// first slice up to a later "}" that parses as an object carrying at least
// one agy reply key. The shortest such slice wins for a given start, so two
// objects in a row are never merged.
function locateAgyObject(text) {
  const whole = tryParseObject(text.trim());
  if (whole) return { object: whole, start: 0, end: text.length };
  const starts = [];
  for (let i = 0; i < text.length; i++) {
    if (text[i] === '{' && (i === 0 || text[i - 1] === '\n')) starts.push(i);
  }
  for (const start of starts.reverse()) {
    let end = text.indexOf('}', start);
    while (end !== -1) {
      const candidate = tryParseObject(text.slice(start, end + 1));
      if (candidate && AGY_REPLY_KEYS.some((k) => k in candidate)) {
        return { object: candidate, start, end: end + 1 };
      }
      end = text.indexOf('}', end + 1);
    }
  }
  return null;
}

function firstNumber(obj, keys) {
  if (!obj || typeof obj !== 'object') return null;
  for (const key of keys) {
    if (typeof obj[key] === 'number' && Number.isFinite(obj[key])) return obj[key];
  }
  return null;
}

// Maps agy's usage block (and the older Gemini API names) onto ledger
// token columns. Returns null when no usage block was reported at all.
export function mapAgyUsage(usage) {
  if (!usage || typeof usage !== 'object' || Array.isArray(usage)) return null;
  const input = firstNumber(usage, ['input_tokens', 'inputTokens', 'prompt_tokens', 'promptTokenCount']);
  const output = firstNumber(usage, ['output_tokens', 'outputTokens', 'candidates_tokens', 'candidatesTokenCount']);
  const thinking = firstNumber(usage, ['thinking_tokens', 'thoughtsTokenCount']);
  const cached = firstNumber(usage, ['cache_read_tokens', 'cacheReadTokens', 'cached_input_tokens', 'cachedContentTokenCount']);
  let total = firstNumber(usage, ['total_tokens', 'totalTokenCount']);
  if (total === null && (input !== null || output !== null)) {
    total = (input || 0) + (output || 0);
  }
  if (input === null && output === null && thinking === null && cached === null && total === null) return null;
  return {
    input_tokens: input,
    cached_input_tokens: cached,
    // agy's output_tokens already include its thinking tokens: the live
    // smoke run of 2026-10-02 reported input 85021 + output 6492 = total
    // 91513 with thinking 5585, so thinking is never added again. It is
    // only named in the notes. cache_read_tokens sit outside total_tokens.
    output_tokens: output,
    thinking_tokens: thinking,
    total_tokens: total,
  };
}

// Any non-empty `error` value, whatever its type, as one line of text:
// a string as is, an object or array as JSON (an empty one is no error),
// a number or true as its string. null, undefined, false and "" are none.
function errorText(value) {
  if (value === null || value === undefined || value === false) return null;
  if (typeof value === 'string') return value.trim() ? value : null;
  if (typeof value === 'object') {
    const isEmpty = Array.isArray(value) ? value.length === 0 : Object.keys(value).length === 0;
    return isEmpty ? null : JSON.stringify(value);
  }
  return String(value);
}

// Parses the captured launch output (stdout, plus stderr when it was kept
// apart). `structured` is false when no agy reply object was found on
// stdout (a lane launched before the JSON switch, or agy crashing before it
// printed one); the text checks still apply then.
export function parseAgyOutput(stdoutText, stderrText = '') {
  const raw = String(stdoutText ?? '').replace(AGY_EXIT_LINE_RE, '');
  const stderr = String(stderrText ?? '');
  const located = locateAgyObject(raw);
  if (!located) {
    return {
      structured: false,
      stdoutEmpty: !raw.trim(),
      finalMessage: raw.trim() ? raw : '',
      noise: `${raw}\n${stderr}`,
      deniedActions: [],
      usage: null,
    };
  }
  const obj = located.object;
  const noise = `${raw.slice(0, located.start)}\n${raw.slice(located.end)}\n${stderr}`;
  let finalMessage = null;
  for (const key of ['response', 'result', 'text', 'content']) {
    if (typeof obj[key] === 'string') {
      finalMessage = obj[key];
      break;
    }
  }
  let conversationId = null;
  for (const key of ['conversation_id', 'conversationId', 'session_id', 'sessionId']) {
    if (typeof obj[key] === 'string') {
      conversationId = obj[key];
      break;
    }
  }
  let usageBlock = null;
  for (const key of ['usage', 'usageMetadata', 'usage_metadata']) {
    if (obj[key] && typeof obj[key] === 'object' && !Array.isArray(obj[key])) {
      usageBlock = obj[key];
      break;
    }
  }
  const deniedActions = Array.isArray(obj.denied_actions)
    ? obj.denied_actions.map((d) => (d && typeof d.action === 'string' ? d.action : 'unknown'))
    : [];
  return {
    structured: true,
    stdoutEmpty: false,
    finalMessage: finalMessage === null ? '' : finalMessage,
    conversationId,
    status: typeof obj.status === 'string' ? obj.status : null,
    error: errorText(obj.error),
    durationSeconds: firstNumber(obj, ['duration_seconds', 'durationSeconds']),
    numTurns: firstNumber(obj, ['num_turns', 'numTurns']),
    deniedActions,
    usage: mapAgyUsage(usageBlock),
    noise,
  };
}

// agy exits 0 even when it did no work: a tool refused in headless mode
// ("no output produced ... auto-denied", or a JSON reply carrying
// denied_actions), a used-up Gemini bucket (429 RESOURCE_EXHAUSTED, printed
// only on stderr), or an empty reply. Runs on 2026-09-10 (mothers-love
// color polish) and 2026-09-17 (instruction refactor) were recorded landed
// that way. Such output lands the lane as blocked.
const FAILED_OUTPUT_PATTERNS = [/no output produced/i, /was auto-denied/i, /RESOURCE_EXHAUSTED/];

// `expectJson` is true for a lane launched by this version (it has a
// launch metadata file, so agy ran with --output-format json): then stdout
// without a parseable reply object (truncated or garbled output) is
// blocked, never landed. Without it (an older text-mode lane), plain text
// output still lands unless a failure pattern matches.
//
// A parsed reply is blocked when, in this order: a failure pattern
// matches its surroundings or error; it carries any non-empty `error`
// (string or object); its `status` is present and is not "success"
// (any case: agy prints "SUCCESS"), so error, timeout, cancelled and the
// like never land even with reply text; it lists denied_actions; or its
// final message is empty.
export function failedOutputReason(stdoutText, stderrText = '', { expectJson = false } = {}) {
  const parsed = parseAgyOutput(stdoutText, stderrText);
  if (!parsed.structured) {
    const hit = FAILED_OUTPUT_PATTERNS.find((re) => re.test(parsed.noise));
    if (hit) return `output matches ${hit}`;
    if (parsed.stdoutEmpty) return 'empty output';
    return expectJson ? 'no parseable agy JSON reply on stdout (truncated or garbled output)' : null;
  }
  // With a JSON reply, the pattern checks look only at what surrounds the
  // reply (stderr) and its error field, never the reply text itself, so a
  // lane whose answer merely mentions RESOURCE_EXHAUSTED is not misread.
  const around = `${parsed.noise}\n${parsed.error || ''}`;
  const hit = FAILED_OUTPUT_PATTERNS.find((re) => re.test(around));
  if (hit) return `output matches ${hit}`;
  if (parsed.error) return `agy reported an error: ${parsed.error}`;
  if (parsed.status !== null && parsed.status.toLowerCase() !== 'success') return `agy status ${parsed.status}, not SUCCESS`;
  if (parsed.deniedActions.length > 0) return `denied_actions: ${parsed.deniedActions.join(', ')}`;
  if (!parsed.finalMessage.trim()) return 'empty reply';
  return null;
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

// Reads one front matter value from the lane file (used only when a lane
// was launched before launch metadata existed).
function laneFrontMatterValue(runTree, laneId, key) {
  try {
    const text = fs.readFileSync(path.join(runTree, 'lanes', `${laneId}.md`), 'utf8');
    const m = text.match(new RegExp(`^${key}:[ \\t]*"?(.*?)"?[ \\t]*$`, 'm'));
    return m ? m[1] : null;
  } catch {
    return null;
  }
}

// Pure: the key=value arguments ledger-append.sh gets for one collected
// lane. Token columns stay empty (never 0) when agy reported no usage, and
// the notes say so; effort is "not-recorded" rather than blank when the
// launch metadata is missing.
export function buildLedgerArgs({ meta, legacyModel, parsed, state, failure, durationSeconds, laneId }) {
  const m = meta || {};
  const usage = parsed && parsed.usage;
  const cell = (v) => (v === null || v === undefined ? '' : String(v));
  const notes = [`agy lane ${laneId} collected by lane-launch.mjs`];
  if (failure) notes.push(`blocked: ${failure}`);
  if (!parsed || !parsed.structured) notes.push('no agy JSON reply found; tokens not recorded');
  else if (!usage) notes.push('agy reported no token usage; tokens not recorded');
  else if (usage.thinking_tokens) notes.push(`output_tokens includes ${usage.thinking_tokens} thinking tokens (agy counts them there)`);
  if (!meta) notes.push('no launch metadata; launched by an older lane-launch.mjs');
  return [
    `dispatch_id=${m.dispatchId || `lane-${laneId}-${compactUtcStamp(new Date())}`}`,
    `attempt=${m.attempt || '1'}`,
    `project=${m.project || 'unknown'}`,
    `section=${m.section || laneId}`,
    `role=${m.role || 'executor'}`,
    `model=${m.model || (legacyModel && legacyModel !== 'pending' ? legacyModel : 'not-recorded')}`,
    `effort=${m.effort || 'not-recorded'}`,
    `sandbox=${m.mode || 'accept-edits'}`,
    `thread_id=${cell(parsed && parsed.conversationId)}`,
    `duration_s=${durationSeconds === null || durationSeconds === undefined ? '' : Number(durationSeconds).toFixed(1)}`,
    `input_tokens=${cell(usage && usage.input_tokens)}`,
    `cached_input_tokens=${cell(usage && usage.cached_input_tokens)}`,
    `output_tokens=${cell(usage && usage.output_tokens)}`,
    `total_tokens=${cell(usage && usage.total_tokens)}`,
    `outcome=${state}`,
    `notes=${notes.join('; ')}`,
  ];
}

// Spawns ledger-append.sh with the row. `ledger.ledgerPath` (when given)
// becomes the child's LEDGER_PATH; otherwise the child inherits this
// process's environment, so ledger-append.sh's own default applies.
function appendLedgerRow(args, ledger = {}) {
  const script = ledger.appendScript || process.env.LANE_LAUNCH_LEDGER_APPEND || DEFAULT_LEDGER_APPEND_SCRIPT;
  const env = { ...process.env };
  if (ledger.ledgerPath) env.LEDGER_PATH = ledger.ledgerPath;
  if (ledger.quotaStatusPath) env.QUOTA_STATUS_FILE = ledger.quotaStatusPath;
  const result = spawnSync('/bin/bash', [script, ...args], { encoding: 'utf8', env });
  if (result.error) return { ok: false, error: result.error.message };
  if (result.status !== 0) return { ok: false, error: `ledger-append.sh exited ${result.status}: ${(result.stderr || '').trim()}` };
  return { ok: true, error: null };
}

export function collectLane({ runTree, laneId, outputPath, ledger = {} }) {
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

  const outText = fs.readFileSync(outPath, 'utf8');
  const errPath = outputPath
    ? (outputPath.endsWith('.out') ? `${outputPath.slice(0, -4)}.err` : `${outputPath}.err`)
    : path.join(launchDir, `${laneId}.err`);
  let errText = '';
  try {
    errText = fs.readFileSync(errPath, 'utf8');
  } catch {
    // no separate stderr file: a lane launched before the split
  }
  const parsed = parseAgyOutput(outText, errText);
  const launchedWithJson = fs.existsSync(launchMetaPath(runTree, laneId));
  const failure = failedOutputReason(outText, errText, { expectJson: launchedWithJson });
  const state = failure ? 'blocked' : 'landed';

  // The log body is the final reply (plus any denied actions) when agy
  // returned JSON, else the raw captured output as before.
  let bodyPath = outPath;
  if (parsed.structured) {
    bodyPath = path.join(launchDir, `${laneId}.reply.md`);
    const lines = [parsed.finalMessage || '(empty reply)'];
    if (parsed.deniedActions.length > 0) lines.push('', `denied_actions: ${parsed.deniedActions.join(', ')}`);
    if (parsed.noise.trim()) lines.push('', 'Other output:', parsed.noise.trim());
    fs.writeFileSync(bodyPath, `${lines.join('\n')}\n`, 'utf8');
  }

  runLaneRecord(runTree, ['set', laneId, `state=${state}`]);
  runLaneRecord(runTree, ['log', laneId, failure ? `blocked, ${failure}` : 'landed', '--body-file', bodyPath]);

  // A lane launched by an older lane-launch.mjs has no metadata file; its
  // row still gets filed, with the model the lane record holds.
  const meta = readLaunchMeta(runTree, laneId);
  const legacyModel = meta ? null : laneFrontMatterValue(runTree, laneId, 'model');
  let durationSeconds = parsed.durationSeconds ?? null;
  if (durationSeconds === null && meta && meta.startedAt) {
    const finished = fs.statSync(outPath).mtimeMs;
    durationSeconds = Math.max(0, (finished - Date.parse(meta.startedAt)) / 1000);
  }

  let ledgerResult = { ok: false, error: 'skipped (--no-ledger)', args: null };
  if (!ledger.disabled) {
    const args = buildLedgerArgs({
      meta,
      legacyModel,
      parsed,
      state,
      failure,
      durationSeconds,
      laneId,
    });
    ledgerResult = { ...appendLedgerRow(args, ledger), args };
  }

  return { collected: true, outPath, state, failure, parsed, ledger: ledgerResult };
}

// ---------------------------------------------------------------------
// --check: self-test against fixtures, using /bin/sh as a stand-in for the
// real agy binary so this never spends a real pool call or depends on
// network access.
// ---------------------------------------------------------------------

// Minimal CSV reader for --check's scratch ledger (quoted fields, doubled
// quotes inside them, as ledger-append.sh writes).
function parseCsv(text) {
  const rows = [];
  let row = [];
  let field = '';
  let quoted = false;
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"' && text[i + 1] === '"') {
        field += '"';
        i++;
      } else if (c === '"') quoted = false;
      else field += c;
    } else if (c === '"') quoted = true;
    else if (c === ',') {
      row.push(field);
      field = '';
    } else if (c === '\n') {
      row.push(field);
      rows.push(row);
      row = [];
      field = '';
    } else field += c;
  }
  if (field !== '' || row.length > 0) {
    row.push(field);
    rows.push(row);
  }
  const [header, ...body] = rows;
  return body.map((r) => Object.fromEntries(header.map((h, idx) => [h, r[idx] ?? ''])));
}

function fileFingerprint(p) {
  try {
    const st = fs.statSync(p);
    return `${st.size}:${st.mtimeMs}`;
  } catch {
    return 'missing';
  }
}

async function runCheck() {
  const fixtureDir = path.join(SCRIPT_DIR, 'fixtures', 'lane-launch');
  const results = [];

  // Ledger safety: every ledger-append.sh this check spawns (directly or
  // through collectLane) writes to a scratch ledger, never the real one,
  // and reads a quota status path that does not exist. The real ledger's
  // size and mtime are compared at the end.
  const REAL_LEDGER_PATH = '/Users/anthony/Projects/docs/orchestrator-ledger.csv';
  const realLedgerBefore = fileFingerprint(REAL_LEDGER_PATH);
  const ledgerScratchDir = fs.mkdtempSync(path.join(os.tmpdir(), 'lane-launch-ledger-'));
  const scratchLedger = path.join(ledgerScratchDir, 'ledger.csv');
  process.env.LEDGER_PATH = scratchLedger;
  process.env.QUOTA_STATUS_FILE = path.join(ledgerScratchDir, 'no-such-status.json');
  const checkLedger = { ledgerPath: scratchLedger, quotaStatusPath: process.env.QUOTA_STATUS_FILE };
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
    model: 'gemini-4-hydrogen-medium',
    effort: 'medium',
    timeoutMin: 45,
  });
  record('agy command is the agy binary', agyCmd.command === 'agy');
  record('agy command carries --print with the order text verbatim', agyCmd.args[0] === '--print' && agyCmd.args[1] === 'ORDER TEXT HERE');
  record('agy command carries --add-dir with the worktree', agyCmd.args.includes('--add-dir') && agyCmd.args.includes('/tmp/wt/L1'));
  record('agy command carries --mode accept-edits', agyCmd.args.includes('--mode') && agyCmd.args.includes('accept-edits'));
  record('agy command carries the medium model ID', agyCmd.args.includes('--model') && agyCmd.args.includes('gemini-4-hydrogen-medium') && !agyCmd.args.includes('--effort'));
  record('agy command formats the timeout as "<n>m"', agyCmd.args.includes('--print-timeout') && agyCmd.args.includes('45m'));
  record('agy command disables slash commands', agyCmd.args.includes('--disable-slash-commands'));
  record(
    'agy command asks for JSON output (--output-format json, never text)',
    agyCmd.args[agyCmd.args.indexOf('--output-format') + 1] === 'json' && !agyCmd.args.includes('text')
  );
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

  for (const format of ['text', 'stream-json']) {
    let threwFormat = false;
    try {
      assertOnlyAllowedAgyFlags(['--print', 'x', '--output-format', format]);
    } catch {
      threwFormat = true;
    }
    record(`assertOnlyAllowedAgyFlags rejects --output-format ${format} (only json is parsed)`, threwFormat);
  }

  // --- L3 (round 4 completion review): an order's own text is a value,
  // never scanned as argv, so YAML front matter starting with "---" is
  // accepted, while a stray disallowed flag in a real flag position is
  // still refused ---------------------------------------------------------
  const yamlFrontMatterOrder = '---\ntitle: Lane order\n---\n\nBody text here.';
  const yamlOrderCmd = buildAgyCommand({
    orderText: yamlFrontMatterOrder,
    worktree: '/tmp/wt/L1',
    model: 'gemini-4-hydrogen-medium',
    effort: 'medium',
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
  record(
    'the refusal carries a spill instruction naming Opus 5.5 (the Opus 5.5 only ruling), never Sonnet',
    /Opus 5\.5/.test(refusedPlan.spillMessage) && !/Sonnet/.test(refusedPlan.spillMessage)
  );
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
  record('the resolved plan defaults to Hydrogen medium', allowedPlan.model === 'gemini-4-hydrogen-medium');
  record('the resolved plan defaults to a 45 minute agy timeout', allowedPlan.timeoutMin === 45);
  record('the resolved plan carries the order text through into --print', allowedPlan.args.includes(fs.readFileSync(orderPath, 'utf8')));
  record('the built argv still carries the full agy model id, effort suffix included', allowedPlan.args.includes('--model') && allowedPlan.args.includes('gemini-4-hydrogen-medium'));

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
    args: ['-c', `printf '%s\\n' '{"status":"SUCCESS","response":"stub agy output"}'; exit 0`],
    cwd: worktree,
    worktree,
    model: 'gemini-4-hydrogen-medium',
    effort: 'medium',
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

  const collected = collectLane({ runTree, laneId: 'L1', ledger: checkLedger });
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
    model: 'gemini-4-hydrogen-medium',
    effort: 'medium',
    timeoutMin: 1,
  };
  const slowLaunched = executeLaunch(slowPlan, { runTree, laneId: 'L2' });
  const stillRunningResult = collectLane({ runTree, laneId: 'L2', ledger: checkLedger });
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
    const deniedResult = collectLane({ runTree, laneId, ledger: checkLedger });
    const laneFile = fs.readFileSync(path.join(runTree, 'lanes', `${laneId}.md`), 'utf8');
    const what = laneId === 'L3' ? 'a refused-tool reply' : 'an empty reply';
    record(`collectLane records ${what} as blocked`, deniedResult.state === 'blocked' && /^state: blocked$/m.test(laneFile));
  }

  let threwCollectMissingOutput = false;
  try {
    collectLane({ runTree, laneId: 'L1', outputPath: path.join(tmpDir, 'no-such-output.out'), ledger: checkLedger });
  } catch {
    threwCollectMissingOutput = true;
  }
  record('collectLane throws when no launch output exists at the given path', threwCollectMissingOutput);

  // --- JSON output (Results tab plan, Lane 5): parsing, blocked detection,
  // and the ledger row --collect appends, all against fixtures --------------
  const agyOut = path.join(fixtureDir, 'agy-output');
  const readFixture = (name) => {
    const p = path.join(agyOut, name);
    return fs.existsSync(p) ? fs.readFileSync(p, 'utf8') : '';
  };
  const parseFixture = (stem) => parseAgyOutput(readFixture(`${stem}.out`), readFixture(`${stem}.err`));
  const reasonFor = (stem) => failedOutputReason(readFixture(`${stem}.out`), readFixture(`${stem}.err`));

  const okParse = parseFixture('json-success');
  record('parseAgyOutput reads the final reply from a JSON reply', okParse.structured && okParse.finalMessage === 'Listed 3 files: a.txt, b.txt, c.txt.');
  record('parseAgyOutput reads the conversation id', okParse.conversationId === 'conv-fixture-success');
  record(
    'parseAgyOutput maps agy usage (input, cache read, output with thinking already inside, total)',
    okParse.usage &&
      okParse.usage.input_tokens === 27973 &&
      okParse.usage.cached_input_tokens === 0 &&
      okParse.usage.output_tokens === 283 &&
      okParse.usage.total_tokens === 28256
  );
  record('parseAgyOutput reads duration_seconds', okParse.durationSeconds === 12.5);

  const prettyParse = parseFixture('json-pretty-with-stderr');
  record(
    'a pretty-printed reply after a stdout progress line still parses, braces in the reply text included',
    prettyParse.structured && prettyParse.finalMessage === 'Done. The {braces} in this reply are data.' && prettyParse.usage.cached_input_tokens === 400
  );
  record('stderr kept in its own file does not stop the reply from parsing', prettyParse.noise.includes('--mode plan has no effect'));

  const lastParse = parseFixture('json-two-objects');
  record('with two reply objects on stdout, the LAST one is parsed', lastParse.finalMessage === 'Final reply.' && lastParse.usage.total_tokens === 330);

  const noUsageParse = parseFixture('json-no-usage');
  record('a reply without a usage block parses with usage null (never zeros)', noUsageParse.structured && noUsageParse.usage === null);
  record('mapAgyUsage maps the older Gemini API names too', mapAgyUsage({ promptTokenCount: 9, candidatesTokenCount: 1, totalTokenCount: 10 }).total_tokens === 10);
  record('mapAgyUsage returns null for an empty usage block', mapAgyUsage({}) === null);
  record(
    'mapAgyUsage never adds thinking tokens on top of output (live 2026-10-02 shape)',
    (() => {
      const u = mapAgyUsage({ input_tokens: 85021, output_tokens: 6492, thinking_tokens: 5585, cache_read_tokens: 333947, total_tokens: 91513 });
      return u.output_tokens === 6492 && u.total_tokens === 91513 && u.cached_input_tokens === 333947;
    })()
  );
  record('mapAgyUsage derives a missing total as input plus output', mapAgyUsage({ input_tokens: 10, output_tokens: 5, thinking_tokens: 3 }).total_tokens === 15);

  record('failedOutputReason: a JSON reply with a real answer is not a failure', reasonFor('json-success') === null);
  record('failedOutputReason: the pretty reply with harmless stderr is not a failure', reasonFor('json-pretty-with-stderr') === null);
  record('failedOutputReason: an empty JSON response is blocked', /empty reply/.test(String(reasonFor('json-empty-response'))));
  record('failedOutputReason: {"result":""} (empty final message) is blocked', /empty reply/.test(String(reasonFor('json-result-empty'))));
  record('failedOutputReason: denied_actions with an empty reply is blocked', /denied_actions: write_file/.test(String(reasonFor('json-denied-empty'))));
  record('failedOutputReason: denied_actions beside a non-empty reply is still blocked', /denied_actions: run_command/.test(String(reasonFor('json-denied-with-reply'))));
  record('failedOutputReason: RESOURCE_EXHAUSTED on stderr is blocked', /RESOURCE_EXHAUSTED/.test(String(reasonFor('json-exhausted'))));
  record('failedOutputReason: a JSON error field is blocked', /turn failed/.test(String(reasonFor('json-error'))));
  record('failedOutputReason: a reply that merely mentions RESOURCE_EXHAUSTED is not blocked', reasonFor('json-mentions-exhausted') === null);
  record('failedOutputReason: empty stdout with only stderr noise is blocked as empty output', failedOutputReason('', 'some warning\n') === 'empty output');
  record('failedOutputReason: "no output produced" on stderr is blocked', failedOutputReason('', 'no output produced\n') !== null);

  record('projectFromPlanFile: the folder under /Users/anthony/Projects', projectFromPlanFile('/Users/anthony/Projects/ai-usage-dashboard/docs/PLAN.md') === 'ai-usage-dashboard');
  record('projectFromPlanFile: a file directly in Projects or elsewhere is unknown', projectFromPlanFile('/Users/anthony/Projects/README.md') === 'unknown' && projectFromPlanFile('/fake/plan.md') === 'unknown');

  // End to end: launch a stand-in that prints a fixture's stdout and
  // stderr, collect it, and read the row back from the scratch ledger.
  const laneTemplateForJson = fs.readFileSync(path.join(fixtureDir, 'run-tree', 'lanes', 'L2.md'), 'utf8');
  const runJsonLane = async (laneId, stem, labels, collectOpts = {}) => {
    fs.writeFileSync(path.join(runTree, 'lanes', `${laneId}.md`), laneTemplateForJson.replaceAll('L2', laneId), 'utf8');
    const wt = path.join(tmpDir, `worktree-${laneId}`);
    fs.mkdirSync(wt, { recursive: true });
    const outFixture = path.join(agyOut, `${stem}.out`);
    const errFixture = path.join(agyOut, `${stem}.err`);
    const script = fs.existsSync(errFixture) ? `cat "${outFixture}"; cat "${errFixture}" >&2` : `cat "${outFixture}"`;
    const launchedJson = executeLaunch(
      {
        refused: false,
        runtime: 'agy',
        command: '/bin/sh',
        args: ['-c', script],
        cwd: wt,
        worktree: wt,
        model: 'gemini-3.8-flash-high',
        effort: 'high',
        timeoutMin: 1,
        ledgerLabels: labels,
      },
      { runTree, laneId }
    );
    for (let i = 0; i < 100 && isPidAlive(launchedJson.pid); i++) await sleepMs(20);
    return { launchedJson, collected: collectLane({ runTree, laneId, ledger: { ...checkLedger, ...collectOpts } }) };
  };
  const ledgerRows = () => (fs.existsSync(scratchLedger) ? parseCsv(fs.readFileSync(scratchLedger, 'utf8')) : []);
  const rowFor = (section) => ledgerRows().filter((r) => r.section === section).pop();

  const rowsBeforeJson = ledgerRows().length;
  const j1 = await runJsonLane('J1', 'json-success', { project: 'ai-usage-dashboard', section: 'check/J1', role: 'executor', attempt: '1' });
  record('stderr goes to its own launch file', fs.existsSync(j1.launchedJson.errPath) && j1.launchedJson.errPath.endsWith('J1.err'));
  record('a JSON success lands the lane', j1.collected.state === 'landed');
  record('collectLane appends a ledger row through ledger-append.sh', j1.collected.ledger.ok === true && ledgerRows().length === rowsBeforeJson + 1);
  const r1 = rowFor('check/J1') || {};
  record('the row carries project and section labels', r1.project === 'ai-usage-dashboard' && r1.section === 'check/J1');
  record('the row carries model and effort', r1.model === 'gemini-3.8-flash-high' && r1.effort === 'high');
  record('the row carries duration from the reply', r1.duration_s === '12.5');
  record(
    'the row carries the token columns',
    r1.input_tokens === '27973' && r1.cached_input_tokens === '0' && r1.output_tokens === '283' && r1.total_tokens === '28256'
  );
  record('the row outcome is landed and role executor, attempt 1', r1.outcome === 'landed' && r1.role === 'executor' && r1.attempt === '1');
  record('the row thread_id is the conversation id', r1.thread_id === 'conv-fixture-success');
  record('the row dispatch_id is lane-<plan>-<lane>-<stamp>', /^lane-sample-lane-launch-fixture-J1-\d{8}T\d{6}Z$/.test(r1.dispatch_id || ''));
  record('the row sandbox is the agy mode', r1.sandbox === 'accept-edits');
  const j1Log = fs.readdirSync(path.join(runTree, 'logs')).filter((f) => f.includes('J1')).map((f) => fs.readFileSync(path.join(runTree, 'logs', f), 'utf8')).join('\n');
  record('the landed log carries the parsed reply, not raw JSON', j1Log.includes('Listed 3 files') && !j1Log.includes('"usage"'));

  const j2 = await runJsonLane('J2', 'json-no-usage', { project: 'ai-usage-dashboard', section: 'check/J2' });
  const r2 = rowFor('check/J2') || {};
  record('a reply without usage still lands and still writes a row', j2.collected.state === 'landed' && r2.outcome === 'landed');
  record('missing usage leaves the token columns empty, not 0', r2.total_tokens === '' && r2.input_tokens === '' && r2.output_tokens === '');
  record('missing usage is said in the notes', /tokens not recorded/.test(r2.notes || ''));

  const j3 = await runJsonLane('J3', 'json-denied-empty', { project: 'ai-usage-dashboard', section: 'check/J3' });
  const r3 = rowFor('check/J3') || {};
  record('denied_actions records the lane blocked', j3.collected.state === 'blocked' && /^state: blocked$/m.test(fs.readFileSync(path.join(runTree, 'lanes', 'J3.md'), 'utf8')));
  record('a blocked lane still writes a row, outcome blocked, with its tokens', r3.outcome === 'blocked' && r3.total_tokens === '29235');

  const j4 = await runJsonLane('J4', 'json-exhausted', { project: 'ai-usage-dashboard', section: 'check/J4' });
  record('RESOURCE_EXHAUSTED on the real stderr stream records blocked', j4.collected.state === 'blocked' && /RESOURCE_EXHAUSTED/.test(j4.collected.failure || ''));

  const j5 = await runJsonLane('J5', 'json-result-empty', { project: 'ai-usage-dashboard', section: 'check/J5' });
  record('{"result":""} end to end records blocked', j5.collected.state === 'blocked');

  const j6 = await runJsonLane('J6', 'json-success', {}, {});
  const r6 = ledgerRows().filter((r) => (r.dispatch_id || '').includes('-J6-')).pop() || {};
  record(
    'without labels, project comes from the plan file and section is <Plan ID>/<lane>',
    j6.collected.ledger.ok && r6.project === 'unknown' && r6.section === 'sample-lane-launch-fixture/J6' && r6.role === 'executor'
  );

  const rowsBeforeNoLedger = ledgerRows().length;
  const j7 = await runJsonLane('J7', 'json-success', { section: 'check/J7' }, { disabled: true });
  record('--no-ledger collects without writing a row', j7.collected.collected && ledgerRows().length === rowsBeforeNoLedger);

  // A lane launched before launch metadata existed: the row still goes in,
  // effort "not-recorded" rather than blank, model from the lane record.
  fs.rmSync(path.join(runTree, 'launch', 'J7.meta.json'));
  runLaneRecord(runTree, ['set', 'J7', 'model=gemini-3.8-flash-high']);
  const legacy = collectLane({ runTree, laneId: 'J7', ledger: checkLedger });
  const r7 = ledgerRows().pop() || {};
  record(
    'a lane without launch metadata records effort not-recorded and the lane record model',
    legacy.ledger.ok && r7.effort === 'not-recorded' && r7.model === 'gemini-3.8-flash-high' && /no launch metadata/.test(r7.notes || '')
  );

  // Review corrections (coordinator, 2026-10-02): a non-SUCCESS status, an
  // error of any type, and truncated JSON from a JSON-mode launch all block.
  for (const st of ['error', 'timeout', 'cancelled']) {
    record(
      `failedOutputReason: status ${st.toUpperCase()} with reply text is blocked`,
      /status/.test(String(reasonFor(`json-status-${st}`)))
    );
  }
  record('failedOutputReason: status "SUCCESS" (agy\'s live casing) is not a failure', failedOutputReason('{"status":"SUCCESS","response":"ok"}') === null);
  record('failedOutputReason: an object error beside reply text is blocked', /backend unavailable/.test(String(reasonFor('json-object-error'))));
  record('failedOutputReason: an empty object error is no error', failedOutputReason('{"status":"SUCCESS","response":"ok","error":{}}') === null);
  record(
    'failedOutputReason: truncated JSON from a JSON-mode launch is blocked',
    /no parseable agy JSON reply/.test(String(failedOutputReason(readFixture('json-truncated.out'), '', { expectJson: true })))
  );
  record('failedOutputReason: plain text from an older text-mode lane still lands', failedOutputReason('stub agy output\n', '', { expectJson: false }) === null);
  for (const [laneId, stem] of [['J8', 'json-status-timeout'], ['J9', 'json-object-error'], ['J10', 'json-truncated']]) {
    const res = await runJsonLane(laneId, stem, { project: 'ai-usage-dashboard', section: `check/${laneId}` });
    const row = rowFor(`check/${laneId}`) || {};
    record(`${stem} end to end records blocked, with its ledger row outcome blocked`, res.collected.state === 'blocked' && row.outcome === 'blocked');
  }

  // A ledger row that cannot be written makes --collect exit 3 with a clear
  // message (never silently lost); the lane state is still recorded.
  const failingAppend = path.join(ledgerScratchDir, 'failing-ledger-append.sh');
  fs.writeFileSync(failingAppend, 'echo "simulated ledger failure" >&2\nexit 7\n', 'utf8');
  {
    fs.writeFileSync(path.join(runTree, 'lanes', 'J11.md'), laneTemplateForJson.replaceAll('L2', 'J11'), 'utf8');
    const wt = path.join(tmpDir, 'worktree-J11');
    fs.mkdirSync(wt, { recursive: true });
    const l = executeLaunch(
      { ...quickPlan, args: ['-c', `cat "${path.join(agyOut, 'json-success.out')}"`], cwd: wt, worktree: wt, ledgerLabels: { section: 'check/J11' } },
      { runTree, laneId: 'J11' }
    );
    for (let i = 0; i < 100 && isPidAlive(l.pid); i++) await sleepMs(20);
    const rowsBefore = ledgerRows().length;
    const cli = spawnSync(process.execPath, [fileURLToPath(import.meta.url), runTree, 'J11', '--collect'], {
      encoding: 'utf8',
      env: { ...process.env, LANE_LAUNCH_LEDGER_APPEND: failingAppend, LEDGER_PATH: scratchLedger },
    });
    record('--collect exits 3 when the ledger append fails', cli.status === 3, `exit ${cli.status}`);
    record('the failure message says the row was NOT written and names the cause', /NOT written/.test(cli.stderr) && /exited 7/.test(cli.stderr));
    record('a failed append adds no row and still records the lane state', ledgerRows().length === rowsBefore && /^state: landed$/m.test(fs.readFileSync(path.join(runTree, 'lanes', 'J11.md'), 'utf8')));
  }

  const builtArgs = buildLedgerArgs({ meta: null, parsed: null, state: 'blocked', failure: 'empty output', durationSeconds: null, laneId: 'X1' });
  record('buildLedgerArgs never leaves model or effort blank', builtArgs.includes('model=not-recorded') && builtArgs.includes('effort=not-recorded'));

  // --- preflightPoolLine: informational, never throws on a bad path -----
  const poolLine = preflightPoolLine('gemini-3.8-flash', path.join(fixtureDir, '..', 'pool-preflight', 'status-headroom.json'));
  record('preflightPoolLine returns a line naming the model', poolLine.includes('gemini-3.8-flash'));

  try {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  } catch {
    // best effort cleanup only
  }

  record('the real ledger was not touched by --check', fileFingerprint(REAL_LEDGER_PATH) === realLedgerBefore);
  try {
    fs.rmSync(ledgerScratchDir, { recursive: true, force: true });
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
  console.error('           [--project <name>] [--section <text>] [--role <role>] [--attempt <n>]');
  console.error('       lane-launch.mjs <run-tree> <lane-id> --collect [--output <path>] [--no-ledger]');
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
    else if (a === '--project') opts.project = rest[++i];
    else if (a === '--section') opts.section = rest[++i];
    else if (a === '--role') opts.role = rest[++i];
    else if (a === '--attempt') opts.attempt = rest[++i];
    else if (a === '--no-ledger') opts.noLedger = true;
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
    const result = collectLane({ runTree, laneId, outputPath: opts.outputPath, ledger: { disabled: !!opts.noLedger } });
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
    if (result.ledger.ok) {
      console.log(`ledger row appended: ${result.ledger.args.filter((a) => /^(dispatch_id|model|effort|duration_s|total_tokens|outcome)=/.test(a)).join(' ')}`);
    } else if (!opts.noLedger) {
      // Exit 3 wins over 2: a lost ledger row must never pass silently.
      console.error(`lane-launch.mjs: ERROR: the ledger row for lane ${laneId} was NOT written: ${result.ledger.error}`);
      console.error(`The lane state was still recorded. Append the row by hand with ledger-append.sh: ${result.ledger.args ? result.ledger.args.map((a) => JSON.stringify(a)).join(' ') : '(no row built)'}`);
      process.exitCode = 3;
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
    project: opts.project,
    section: opts.section,
    role: opts.role,
    attempt: opts.attempt,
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
