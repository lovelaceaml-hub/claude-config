#!/usr/bin/env node
// lane-record.mjs - coordinator tool for updating one lane's record during a
// parallel plan run: set front matter fields (mirrored into INDEX.md),
// append a timestamped log entry, or regenerate the lane board.
//
// Usage:
//   node lane-record.mjs <run-tree> set <lane-id> key=value [key=value ...]
//   node lane-record.mjs <run-tree> log <lane-id> "<title>" [--body-file <path>]
//   node lane-record.mjs <run-tree> board [<out.html>]
//   node lane-record.mjs --check
//
// Every subcommand that takes a lane id validates it (letters and digits
// only, 1 to 40 characters, matching what new-run-tree.sh actually
// produces: an L, S, ST, or P prefix plus digits) before any path is built
// from it, and independently checks that the resulting path still resolves
// inside the run tree; a value like "../../x" or "L1/x" is rejected before
// anything is read or written.
//
// "set" reads and validates everything first (the lane id, every state
// value, that lanes/<lane-id>.md exists and parses, that INDEX.md exists),
// computes both files' new content in memory, then writes each one via a
// temp file plus rename; a run tree missing INDEX.md, or a lane file that
// fails to parse, is left byte for byte as found. It bumps `updated` to
// now and mirrors the same keys into the INDEX.md table row (title, state,
// model, worktree, review, depends_on) and comment line (state, model,
// worktree, review, updated) for that lane. It exits 1 on an unknown lane
// (no lanes/<lane-id>.md under the run tree) or a `state` value outside the
// known vocabulary: planned, running, landed, reviewed, merged, deployed,
// blocked (the same vocabulary lane-board.mjs recognizes). Every other key
// is written to the lane file as given; a key with no matching INDEX.md
// column or comment field (for example `runner`) only updates the lane
// file. A front matter value is quoted (with a plain double quote pair,
// nothing escaped inside it) only when leaving it bare would change its
// meaning: it contains a comma, a colon followed by whitespace, leading or
// trailing whitespace, or is empty; this matches the quoting
// lane-board.mjs's own parser actually reads.
//
// "log" writes logs/<UTC stamp>-<lane-id>-<slug>.md, stamp and heading using
// the same moment (minute resolution, colon form in the heading, hyphen form
// in the filename, matching the record tree's existing log files). A
// collision on the same lane, minute, and slug gets a numeric suffix rather
// than overwriting.
//
// "board" runs lane-board.mjs (found next to this script) against the run
// tree and prints the output path, default <run-tree>/board/lane-board.html.
//
// Node 24, ES module, no dependencies. This file's own source never
// contains a literal em dash or en dash character.

import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

// ---------------------------------------------------------------------
// Shared vocabulary and helpers
// ---------------------------------------------------------------------

// Kept identical to lane-board.mjs's KNOWN_STATES so a state this tool
// accepts is always one the board renders with a known color, never the
// "unknown" fallback.
const KNOWN_STATES = ['planned', 'running', 'landed', 'reviewed', 'merged', 'deployed', 'blocked'];

// Front matter keys that have a matching INDEX.md Lanes table column, and
// the zero based column index of that column (Lane, Title, State, Model,
// Worktree, Review, Depends on).
const TABLE_COLUMN_FOR_KEY = {
  title: 1,
  state: 2,
  model: 3,
  worktree: 4,
  review: 5,
  depends_on: 6,
};


function escapeRegExp(s) {
  return String(s).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

// The id shapes new-run-tree.sh actually produces: an L, S, ST, or P prefix
// plus letters and digits (for example L1, ST3, P12). Checked before any
// path is built from a lane id, in every subcommand that takes one, so a
// value like "../../x" or "L1/x" is rejected before path.join ever runs.
const LANE_ID_RE = /^[A-Za-z0-9]{1,40}$/;

function validateLaneId(laneId) {
  if (typeof laneId !== 'string' || laneId === '' || !LANE_ID_RE.test(laneId)) {
    throw new Error(
      `invalid lane id "${laneId}"; expected 1 to 40 letters and digits only (matching ${LANE_ID_RE})`
    );
  }
}

// Defense in depth alongside validateLaneId: even a lane id that somehow
// passed validation (or a path built some other way) must still resolve
// inside the run tree before this tool writes to it.
function assertInsideRunTree(runTreeDir, candidatePath, label) {
  const root = path.resolve(runTreeDir);
  const resolved = path.resolve(candidatePath);
  if (resolved !== root && !resolved.startsWith(root + path.sep)) {
    throw new Error(`${label} path "${resolved}" escapes the run tree "${root}"`);
  }
  return resolved;
}

function nowParts() {
  const d = new Date();
  const pad = (n) => String(n).padStart(2, '0');
  const y = d.getUTCFullYear();
  const mo = pad(d.getUTCMonth() + 1);
  const day = pad(d.getUTCDate());
  const h = pad(d.getUTCHours());
  const mi = pad(d.getUTCMinutes());
  return {
    colon: `${y}-${mo}-${day}T${h}:${mi}Z`,
    hyphen: `${y}-${mo}-${day}T${h}-${mi}Z`,
  };
}

function slugify(text, maxLen) {
  const limit = maxLen || 50;
  let s = String(text)
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
  if (s.length > limit) {
    s = s.slice(0, limit).replace(/-+$/, '');
  }
  return s || 'event';
}

// ---------------------------------------------------------------------
// Front matter: line preserving parse and single field updates, so every
// line this tool does not touch survives byte for byte.
// ---------------------------------------------------------------------

function splitFrontMatter(lines, filePathForErrors) {
  if ((lines[0] || '').trim() !== '---') {
    throw new Error(`${filePathForErrors}: missing front matter opening delimiter`);
  }
  let fmEnd = -1;
  for (let i = 1; i < lines.length; i++) {
    if (lines[i].trim() === '---') {
      fmEnd = i;
      break;
    }
  }
  if (fmEnd === -1) {
    throw new Error(`${filePathForErrors}: missing front matter closing delimiter`);
  }
  return fmEnd;
}

// A value is quoted only when leaving it bare would be ambiguous or change
// meaning: it contains a comma, a colon followed by whitespace (the only
// colon shape that could be mistaken for a nested "key: value" pair; a bare
// colon with no following space, as in a timestamp like
// 2026-09-05T18:05Z, is left unquoted, matching the real lane files'
// convention), starts or ends with whitespace, or is empty.
//
// Quoting itself follows the convention lane-board.mjs's own stripQuotes
// actually implements (that file is protected, read only, for this lane; it
// was re-read to confirm this): it strips exactly one leading and one
// trailing double quote character when both are present, and nothing else.
// It does not recognize single quotes at all. So the only wrapper that
// round trips through it is a plain double quote pair, written around the
// value with no escaping of characters inside it (an internal double quote
// survives because stripQuotes only looks at the two outermost
// characters); backslash escapes are never written, matching a coordinator
// ruling on this file's exact quoting behavior, 2026-09-06.
function formatFrontMatterValue(value) {
  const v = String(value);
  // Coordinator ruling, 2026-09-06, second landing review, finding 1: a
  // raw value that already starts and ends with a double quote (for
  // example already-quoted content passed through verbatim) must also be
  // wrapped in an outer pair, or lane-board.mjs's stripQuotes (which only
  // ever removes one matching outer pair) would strip the value's own
  // quotes on read and hand back a corrupted, shorter string.
  const alreadyLooksQuoted = v.length >= 2 && v[0] === '"' && v[v.length - 1] === '"';
  const needsQuote = v === '' || /,/.test(v) || /:\s/.test(v) || /^\s|\s$/.test(v) || alreadyLooksQuoted;
  if (!needsQuote) return v;
  return `"${v}"`;
}

// Returns the (possibly shifted, if a new line was inserted) fmEnd index.
function setFrontMatterField(lines, fmEnd, key, value) {
  const formatted = formatFrontMatterValue(value);
  const re = new RegExp(`^${escapeRegExp(key)}:\\s*.*$`);
  for (let i = 1; i < fmEnd; i++) {
    if (re.test(lines[i])) {
      lines[i] = `${key}: ${formatted}`;
      return fmEnd;
    }
  }
  lines.splice(fmEnd, 0, `${key}: ${formatted}`);
  return fmEnd + 1;
}

// ---------------------------------------------------------------------
// set: rewrite lanes/<lane-id>.md, mirror into INDEX.md
// ---------------------------------------------------------------------

function parseKeyValue(arg) {
  const eq = arg.indexOf('=');
  if (eq <= 0) {
    throw new Error(`malformed key=value argument: "${arg}"`);
  }
  return [arg.slice(0, eq), arg.slice(eq + 1)];
}

// Writes content to targetPath by writing a sibling temp file first and
// renaming it into place, so a crash or a full disk mid-write never leaves
// targetPath half written. rename(2) within the same directory is atomic
// on the local filesystems this tool runs against.
function writeFileAtomic(targetPath, content) {
  const dir = path.dirname(targetPath);
  const tmpPath = path.join(
    dir,
    `.${path.basename(targetPath)}.tmp-${process.pid}-${Date.now()}-${Math.random().toString(36).slice(2)}`
  );
  fs.writeFileSync(tmpPath, content, 'utf8');
  fs.renameSync(tmpPath, targetPath);
}

// Pure computation: reads INDEX.md and returns the new file content it
// would need (or the original content, unchanged, if neither the table row
// nor the comment block for this lane was found). Never writes anything,
// so doSet can validate and compute every change before touching disk.
function computeIndexUpdate(indexFile, laneId, pairMap, stamp) {
  const content = fs.readFileSync(indexFile, 'utf8');
  const lines = content.split(/\r?\n/);

  let mirroredTable = false;
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    const trimmed = line.trim();
    if (!trimmed.startsWith('|') || !trimmed.endsWith('|')) continue;
    const cells = line.split('|').slice(1, -1).map((c) => c.trim());
    if (cells.length !== 7 || cells[0] !== laneId) continue;
    const newCells = cells.slice();
    for (const [key, col] of Object.entries(TABLE_COLUMN_FOR_KEY)) {
      // A literal "|" in a value would break this markdown table row, so it
      // is replaced with "/" here only (the front matter value written by
      // setFrontMatterField keeps the real character); this mirrors how
      // new-run-tree.sh builds its own table_title.
      if (pairMap.has(key)) newCells[col] = String(pairMap.get(key)).replace(/\|/g, '/');
    }
    lines[i] = '| ' + newCells.join(' | ') + ' |';
    mirroredTable = true;
    break;
  }

  const commentRe = new RegExp(
    '^<!--\\s*lane:\\s*' +
      escapeRegExp(laneId) +
      '\\s+state:\\s*(.+?)\\s+model:\\s*(.+?)\\s+worktree:\\s*(.+?)\\s+review:\\s*(.+?)\\s+updated:\\s*(.+?)\\s*-->\\s*$'
  );
  let mirroredComment = false;
  for (let i = 0; i < lines.length; i++) {
    const m = lines[i].match(commentRe);
    if (!m) continue;
    const state = pairMap.has('state') ? pairMap.get('state') : m[1];
    const model = pairMap.has('model') ? pairMap.get('model') : m[2];
    const worktree = pairMap.has('worktree') ? pairMap.get('worktree') : m[3];
    const review = pairMap.has('review') ? pairMap.get('review') : m[4];
    lines[i] = `<!-- lane: ${laneId} state: ${state} model: ${model} worktree: ${worktree} review: ${review} updated: ${stamp} -->`;
    mirroredComment = true;
    break;
  }

  return {
    newContent: lines.join('\n'),
    changed: mirroredTable || mirroredComment,
    mirroredTable,
    mirroredComment,
  };
}

// Everything that can fail is validated and every new file body computed
// in memory before this function writes anything (coordinator ruling,
// 2026-09-06): a missing lane file, a malformed one, or a missing
// INDEX.md all throw before either file is touched, so a set that cannot
// fully succeed leaves the run tree byte for byte as it found it.
function doSet(runTreeDir, laneId, pairs) {
  validateLaneId(laneId);
  if (!pairs || pairs.length === 0) throw new Error('at least one key=value pair is required');

  for (const [key, value] of pairs) {
    // Coordinator ruling, 2026-09-06, second landing review, finding 2: a
    // newline or carriage return in a value would corrupt both the lane
    // file's single-line front matter field and the INDEX.md table row it
    // is mirrored into, so it is rejected before any write, naming the key.
    if (/[\n\r]/.test(String(value))) {
      throw new Error(`value for key "${key}" contains a newline or carriage return character, which is not allowed`);
    }
    if (key === 'state' && !KNOWN_STATES.includes(value)) {
      throw new Error(
        `state "${value}" is outside the known vocabulary (${KNOWN_STATES.join(', ')})`
      );
    }
  }

  const laneFile = path.join(runTreeDir, 'lanes', `${laneId}.md`);
  assertInsideRunTree(runTreeDir, laneFile, 'lane file');
  if (!fs.existsSync(laneFile)) {
    throw new Error(`unknown lane "${laneId}" (no lanes/${laneId}.md under ${runTreeDir})`);
  }

  // Read and validate the lane file (throws on a malformed front matter
  // block) without writing anything yet.
  const original = fs.readFileSync(laneFile, 'utf8');
  const lines = original.split(/\r?\n/);
  let fmEnd = splitFrontMatter(lines, laneFile);

  // Validate INDEX.md exists before computing or writing anything: a run
  // tree missing it must fail closed, not half apply the lane file change.
  const indexFile = path.join(runTreeDir, 'INDEX.md');
  if (!fs.existsSync(indexFile)) {
    throw new Error(`INDEX.md not found under ${runTreeDir}; refusing to change ${laneFile} without it`);
  }

  // Compute the new lane file content in memory.
  const updatedKeys = [];
  for (const [key, value] of pairs) {
    fmEnd = setFrontMatterField(lines, fmEnd, key, value);
    updatedKeys.push(key);
  }
  const stamp = nowParts().colon;
  fmEnd = setFrontMatterField(lines, fmEnd, 'updated', stamp);
  const newLaneContent = lines.join('\n');

  // Compute the new INDEX.md content in memory.
  const pairMap = new Map(pairs);
  const indexUpdate = computeIndexUpdate(indexFile, laneId, pairMap, stamp);

  // Only now, with both new bodies computed and nothing left that can
  // throw for a content reason, write both files (each via temp file plus
  // rename).
  writeFileAtomic(laneFile, newLaneContent);
  if (indexUpdate.changed) {
    writeFileAtomic(indexFile, indexUpdate.newContent);
  }

  if (!indexUpdate.mirroredTable) {
    process.stderr.write(
      `lane-record.mjs: warning: no INDEX.md Lanes table row found for lane ${laneId}; table not updated\n`
    );
  }
  if (!indexUpdate.mirroredComment) {
    process.stderr.write(
      `lane-record.mjs: warning: no INDEX.md comment block found for lane ${laneId}; comment not updated\n`
    );
  }

  return {
    laneFile,
    indexFile,
    mirroredTable: indexUpdate.mirroredTable,
    mirroredComment: indexUpdate.mirroredComment,
    updatedKeys,
    updated: stamp,
  };
}

// ---------------------------------------------------------------------
// log: logs/<stamp>-<lane-id>-<slug>.md
// ---------------------------------------------------------------------

function doLog(runTreeDir, laneId, title, bodyFile) {
  validateLaneId(laneId);
  if (!title) throw new Error('a log title is required');
  // Coordinator ruling, 2026-09-06, second landing review, finding 2: a
  // newline or carriage return in the title would corrupt the log file's
  // one-line heading, so it is rejected before any path or fs work. The
  // body file's own content is unrestricted; it is expected to be
  // multi-line.
  if (/[\n\r]/.test(String(title))) {
    throw new Error('log title contains a newline or carriage return character, which is not allowed');
  }
  if (bodyFile && !fs.existsSync(bodyFile)) {
    throw new Error(`--body-file not found: ${bodyFile}`);
  }

  const logsDir = path.join(runTreeDir, 'logs');
  assertInsideRunTree(runTreeDir, logsDir, 'logs directory');

  const { colon, hyphen } = nowParts();
  const slug = slugify(title);
  let filename = `${hyphen}-${laneId}-${slug}.md`;
  let outPath = path.join(logsDir, filename);
  let suffix = 2;
  while (fs.existsSync(outPath)) {
    filename = `${hyphen}-${laneId}-${slug}-${suffix}.md`;
    outPath = path.join(logsDir, filename);
    suffix++;
  }
  assertInsideRunTree(runTreeDir, outPath, 'log file');

  const body = bodyFile ? fs.readFileSync(bodyFile, 'utf8').replace(/\s+$/, '') : '';
  const content = `# ${colon} ${laneId} ${title}\n\n${body ? body + '\n' : ''}`;

  // logsDir is created only after every validation above has passed, so a
  // rejected lane id or an escaping path never causes a side effect first.
  fs.mkdirSync(logsDir, { recursive: true });
  fs.writeFileSync(outPath, content, 'utf8');
  return outPath;
}

// ---------------------------------------------------------------------
// board: delegate to lane-board.mjs
// ---------------------------------------------------------------------

function doBoard(runTreeDir, outArg) {
  const outPath = outArg || path.join(runTreeDir, 'board', 'lane-board.html');
  fs.mkdirSync(path.dirname(outPath), { recursive: true });

  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const laneBoardScript = path.join(scriptDir, 'lane-board.mjs');
  if (!fs.existsSync(laneBoardScript)) {
    throw new Error(`lane-board.mjs not found next to lane-record.mjs at ${laneBoardScript}`);
  }

  const result = spawnSync(process.execPath, [laneBoardScript, runTreeDir, outPath], {
    encoding: 'utf8',
  });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    throw new Error(
      `lane-board.mjs exited with code ${result.status}: ${(result.stderr || result.stdout || '').trim()}`
    );
  }
  return outPath;
}

// Reads the KNOWN_STATES array literal straight out of lane-board.mjs's own
// source, so --check can assert the two lists agree without importing that
// script as a module (importing it would run its own main() against this
// process's argv). Coordinator ruling, 2026-09-06: the state vocabulary is
// normative and must agree with lane-board.mjs.
function readLaneBoardKnownStates() {
  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const laneBoardPath = path.join(scriptDir, 'lane-board.mjs');
  const src = fs.readFileSync(laneBoardPath, 'utf8');
  const m = src.match(/const KNOWN_STATES\s*=\s*\[([^\]]*)\]/);
  if (!m) throw new Error(`could not find KNOWN_STATES in ${laneBoardPath}`);
  const items = m[1].match(/'[^']*'|"[^"]*"/g) || [];
  return items.map((s) => s.slice(1, -1));
}

// ---------------------------------------------------------------------
// --check: self-test against bundled fixtures
// ---------------------------------------------------------------------

function runCheck() {
  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const fixtureDir = path.join(scriptDir, 'fixtures', 'lane-record', 'sample-tree');

  const results = [];
  const record = (name, pass, detail) => {
    results.push({ name, pass });
    console.log(`[${pass ? 'PASS' : 'FAIL'}] ${name}${detail ? ' - ' + detail : ''}`);
  };

  record(
    'the state vocabulary matches lane-board.mjs KNOWN_STATES exactly',
    JSON.stringify(KNOWN_STATES) === JSON.stringify(readLaneBoardKnownStates()),
    `lane-record: [${KNOWN_STATES.join(', ')}]; lane-board: [${readLaneBoardKnownStates().join(', ')}]`
  );

  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'lane-record-check-'));
  const runTree = path.join(tmpDir, 'run-tree');

  try {
    fs.cpSync(fixtureDir, runTree, { recursive: true });

    doSet(runTree, 'L1', [
      ['state', 'running'],
      ['model', 'sonnet-5'],
      ['worktree', '/tmp/worktrees/L1'],
      ['review', 'controller'],
    ]);
    const l1 = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'), 'utf8');
    record('set: lane state updated', /^state: running$/m.test(l1));
    record('set: lane model updated', /^model: sonnet-5$/m.test(l1));
    record('set: lane title untouched by an unrelated key', l1.includes('title: Sample lane one'));
    record('set: lane runner untouched by an unrelated key', /^runner: pending$/m.test(l1));

    const idxAfterFirstSet = fs.readFileSync(path.join(runTree, 'INDEX.md'), 'utf8');
    record(
      'set: INDEX table row mirrors the new state',
      /\|\s*L1\s*\|[^|]*\|\s*running\s*\|/.test(idxAfterFirstSet)
    );
    record(
      'set: INDEX comment mirrors the new fields',
      /<!-- lane: L1 state: running model: sonnet-5 worktree: \/tmp\/worktrees\/L1 review: controller updated: \S+ -->/.test(
        idxAfterFirstSet
      )
    );
    record(
      'set: INDEX table row for the other lane is untouched',
      /\|\s*L2\s*\|[^|]*\|\s*planned\s*\|/.test(idxAfterFirstSet)
    );

    doSet(runTree, 'L2', [['title', 'Weird | Title']]);
    const l2AfterPipeTitle = fs.readFileSync(path.join(runTree, 'lanes', 'L2.md'), 'utf8');
    record('set: a pipe in a value is kept as-is in the lane file', l2AfterPipeTitle.includes('title: Weird | Title'));
    const idxAfterPipeTitle = fs.readFileSync(path.join(runTree, 'INDEX.md'), 'utf8');
    record(
      'set: a pipe in a value is replaced with / in the INDEX table only',
      idxAfterPipeTitle.includes('| L2 | Weird / Title |')
    );
    record(
      'set: the bumped updated timestamp is left unquoted (a bare colon is not comma-shaped ambiguity)',
      /^updated: \d{4}-\d{2}-\d{2}T\d{2}:\d{2}Z$/m.test(l2AfterPipeTitle)
    );

    let threwBadState = false;
    try {
      doSet(runTree, 'L1', [['state', 'bogus-state']]);
    } catch {
      threwBadState = true;
    }
    record('set: a state outside the vocabulary throws', threwBadState);
    const l1AfterBadState = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'), 'utf8');
    record(
      'set: a rejected state does not mutate the lane file',
      /^state: running$/m.test(l1AfterBadState)
    );

    let threwUnknownLane = false;
    try {
      doSet(runTree, 'L9', [['state', 'running']]);
    } catch {
      threwUnknownLane = true;
    }
    record('set: an unknown lane id throws', threwUnknownLane);

    // Finding 2 (landing review, 2026-09-06): a lane id argument must be
    // validated (letters and digits only) before any path work, in every
    // subcommand that takes one, and the resolved path must independently
    // be checked to stay inside the run tree.
    let threwSetDotDot = false;
    try {
      doSet(runTree, '../../x', [['state', 'running']]);
    } catch {
      threwSetDotDot = true;
    }
    record('set: a lane id containing ".." is rejected', threwSetDotDot);
    record(
      'set: rejecting ".." wrote nothing outside the run tree',
      !fs.existsSync(path.join(tmpDir, 'x.md'))
    );

    let threwSetSlash = false;
    try {
      doSet(runTree, 'L1/x', [['state', 'running']]);
    } catch {
      threwSetSlash = true;
    }
    record('set: a lane id containing a slash is rejected', threwSetSlash);
    record(
      'set: rejecting a slash lane id wrote no file under lanes/L1/',
      !fs.existsSync(path.join(runTree, 'lanes', 'L1', 'x.md'))
    );

    let threwLogDotDot = false;
    try {
      doLog(runTree, '../../x', 'title');
    } catch {
      threwLogDotDot = true;
    }
    record('log: a lane id containing ".." is rejected', threwLogDotDot);
    record(
      'log: rejecting ".." wrote nothing outside the run tree',
      !fs.readdirSync(tmpDir).some((f) => f.endsWith('.md') && f !== 'body.txt')
    );

    let threwLogSlash = false;
    try {
      doLog(runTree, 'L1/x', 'title');
    } catch {
      threwLogSlash = true;
    }
    record('log: a lane id containing a slash is rejected', threwLogSlash);
    record(
      'log: rejecting a slash lane id wrote no file under logs/L1/',
      !fs.existsSync(path.join(runTree, 'logs', 'L1'))
    );

    const logPath = doLog(runTree, 'L2', 'landed');
    record('log: file created', fs.existsSync(logPath));
    record(
      'log: filename matches <stamp>-<lane>-<slug>.md',
      /\/\d{4}-\d{2}-\d{2}T\d{2}-\d{2}Z-L2-landed\.md$/.test(logPath)
    );
    const logContent = fs.readFileSync(logPath, 'utf8');
    record(
      'log: heading carries the colon-form stamp, lane id, and title',
      /^# \d{4}-\d{2}-\d{2}T\d{2}:\d{2}Z L2 landed$/m.test(logContent)
    );

    const bodyFile = path.join(tmpDir, 'body.txt');
    fs.writeFileSync(bodyFile, 'Extra detail line from the body file.\n');
    const logPath2 = doLog(runTree, 'L2', 'landed with detail', bodyFile);
    record('log: a second call with the same lane and minute does not collide', logPath2 !== logPath);
    const logContent2 = fs.readFileSync(logPath2, 'utf8');
    record('log: --body-file content is included', logContent2.includes('Extra detail line from the body file.'));

    let threwMissingBodyFile = false;
    try {
      doLog(runTree, 'L2', 'landed again', path.join(tmpDir, 'no-such-file.txt'));
    } catch {
      threwMissingBodyFile = true;
    }
    record('log: a missing --body-file throws', threwMissingBodyFile);

    const boardPath = doBoard(runTree, null);
    record(
      'board: default output path is <run-tree>/board/lane-board.html',
      boardPath === path.join(runTree, 'board', 'lane-board.html')
    );
    record('board: output file exists', fs.existsSync(boardPath));
    const boardHtml = fs.readFileSync(boardPath, 'utf8');
    record('board: rendered fragment has no doctype', !/<!doctype/i.test(boardHtml));
    record('board: rendered fragment reflects the updated lane state', boardHtml.includes('state-running'));

    const customOut = path.join(tmpDir, 'custom-board.html');
    const boardPath2 = doBoard(runTree, customOut);
    record(
      'board: a custom output path is honored',
      boardPath2 === customOut && fs.existsSync(customOut)
    );

    // Finding 3 (landing review, 2026-09-06): a value containing an inner
    // double quote and a comma must round trip through lane-board.mjs's own
    // parser (parseFrontMatter -> stripQuotes) to the exact original text,
    // with no backslash escapes ever written. Proven end to end by
    // actually spawning lane-board.mjs (via doBoard) against the run tree
    // this value was written into, rather than re-implementing its parser
    // here, so this test fails if lane-board.mjs's real, protected
    // behavior ever disagrees with what this script assumes about it.
    const trickyTitle = 'Weird "Title", quoted';
    doSet(runTree, 'L1', [['title', trickyTitle]]);
    const l1WithTrickyTitle = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'), 'utf8');
    record(
      'set: a quoted value with an inner double quote carries no backslash escape',
      l1WithTrickyTitle.includes(`title: "${trickyTitle}"`) && !l1WithTrickyTitle.includes('\\"')
    );
    const idxWithTrickyTitle = fs.readFileSync(path.join(runTree, 'INDEX.md'), 'utf8');
    record(
      'set: the INDEX.md mirror shows the exact same raw text',
      idxWithTrickyTitle.includes(`| L1 | ${trickyTitle} |`)
    );
    const trickyBoardPath = doBoard(runTree, path.join(tmpDir, 'tricky-board.html'));
    const trickyBoardHtml = fs.readFileSync(trickyBoardPath, 'utf8');
    // The same escaping lane-board.mjs's own esc() applies, so this checks
    // the exact substring its real rendering produces from the value
    // lane-board.mjs's real parser read back.
    const expectedEscaped = trickyTitle
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
    record(
      'board: lane-board.mjs itself reads the title back to the exact original text',
      trickyBoardHtml.includes(expectedEscaped)
    );

    // Finding 1 (second landing review, 2026-09-06): a raw value that
    // already starts and ends with a double quote must ALSO be wrapped in
    // an outer pair, or lane-board.mjs's stripQuotes would remove the
    // value's own quotes on read.
    const alreadyQuotedTitle = '"already quoted"';
    doSet(runTree, 'L2', [['title', alreadyQuotedTitle]]);
    const l2WithAlreadyQuotedTitle = fs.readFileSync(path.join(runTree, 'lanes', 'L2.md'), 'utf8');
    record(
      'set: a value that already looks quoted is wrapped in an outer pair',
      l2WithAlreadyQuotedTitle.includes(`title: "${alreadyQuotedTitle}"`)
    );
    const idxWithAlreadyQuotedTitle = fs.readFileSync(path.join(runTree, 'INDEX.md'), 'utf8');
    record(
      'set: the INDEX.md mirror still shows the raw (singly quoted) value',
      idxWithAlreadyQuotedTitle.includes(`| L2 | ${alreadyQuotedTitle} |`)
    );
    const alreadyQuotedBoardPath = doBoard(runTree, path.join(tmpDir, 'already-quoted-board.html'));
    const alreadyQuotedBoardHtml = fs.readFileSync(alreadyQuotedBoardPath, 'utf8');
    const expectedAlreadyQuotedEscaped = alreadyQuotedTitle
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
    record(
      'board: lane-board.mjs reads an already-quoted value back to the exact original text',
      alreadyQuotedBoardHtml.includes(expectedAlreadyQuotedEscaped)
    );

    // Finding 2 (second landing review, 2026-09-06): a newline or carriage
    // return in a value or a log title is rejected before any write.
    const laneFileBeforeNewline = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'));
    const indexBeforeNewline = fs.readFileSync(path.join(runTree, 'INDEX.md'));
    let threwNewlineValue = false;
    let newlineValueMessage = '';
    try {
      doSet(runTree, 'L1', [['title', 'line one\nline two']]);
    } catch (err) {
      threwNewlineValue = true;
      newlineValueMessage = err.message;
    }
    record('set: a value containing a newline is rejected', threwNewlineValue);
    record('set: the rejection message names the key', newlineValueMessage.includes('"title"'));
    const laneFileAfterNewline = fs.readFileSync(path.join(runTree, 'lanes', 'L1.md'));
    const indexAfterNewline = fs.readFileSync(path.join(runTree, 'INDEX.md'));
    record(
      'set: the lane file is byte for byte identical after a rejected newline value',
      Buffer.compare(laneFileBeforeNewline, laneFileAfterNewline) === 0
    );
    record(
      'set: INDEX.md is byte for byte identical after a rejected newline value',
      Buffer.compare(indexBeforeNewline, indexAfterNewline) === 0
    );

    let threwCarriageReturnValue = false;
    try {
      doSet(runTree, 'L1', [['worktree', 'line one\rline two']]);
    } catch {
      threwCarriageReturnValue = true;
    }
    record('set: a value containing a carriage return is also rejected', threwCarriageReturnValue);

    const logsDirBefore = fs.existsSync(path.join(runTree, 'logs'))
      ? fs.readdirSync(path.join(runTree, 'logs')).sort()
      : [];
    let threwNewlineTitle = false;
    try {
      doLog(runTree, 'L2', 'line one\nline two');
    } catch {
      threwNewlineTitle = true;
    }
    record('log: a title containing a newline is rejected', threwNewlineTitle);
    const logsDirAfter = fs.existsSync(path.join(runTree, 'logs'))
      ? fs.readdirSync(path.join(runTree, 'logs')).sort()
      : [];
    record(
      'log: rejecting a newline title wrote no new log file',
      JSON.stringify(logsDirBefore) === JSON.stringify(logsDirAfter)
    );

    // Finding 4 (landing review, 2026-09-06): a run tree missing INDEX.md
    // must fail a set closed, before writing anything, leaving the lane
    // file byte for byte as it was found.
    const noIndexTmp = fs.mkdtempSync(path.join(os.tmpdir(), 'lane-record-check-noindex-'));
    const noIndexRunTree = path.join(noIndexTmp, 'run-tree');
    fs.cpSync(fixtureDir, noIndexRunTree, { recursive: true });
    fs.rmSync(path.join(noIndexRunTree, 'INDEX.md'));
    const laneFileBefore = fs.readFileSync(path.join(noIndexRunTree, 'lanes', 'L1.md'));
    let threwMissingIndex = false;
    try {
      doSet(noIndexRunTree, 'L1', [['state', 'running']]);
    } catch {
      threwMissingIndex = true;
    }
    record('set: a run tree missing INDEX.md throws', threwMissingIndex);
    const laneFileAfter = fs.readFileSync(path.join(noIndexRunTree, 'lanes', 'L1.md'));
    record(
      'set: the lane file is left byte for byte identical after that failure',
      Buffer.compare(laneFileBefore, laneFileAfter) === 0
    );
    try {
      fs.rmSync(noIndexTmp, { recursive: true, force: true });
    } catch {
      // best effort cleanup only
    }
  } finally {
    try {
      fs.rmSync(tmpDir, { recursive: true, force: true });
    } catch {
      // best effort cleanup only
    }
  }

  const failures = results.filter((r) => !r.pass);
  if (failures.length > 0) {
    throw new Error(`${failures.length} of ${results.length} --check assertion(s) failed`);
  }
  console.log(`lane-record.mjs --check: OK (${results.length} assertions passed)`);
}

// ---------------------------------------------------------------------
// CLI entry point
// ---------------------------------------------------------------------

function usage() {
  console.error('Usage: lane-record.mjs <run-tree> set <lane-id> key=value [key=value ...]');
  console.error('       lane-record.mjs <run-tree> log <lane-id> "<title>" [--body-file <path>]');
  console.error('       lane-record.mjs <run-tree> board [<out.html>]');
  console.error('       lane-record.mjs --check');
}

function main() {
  const args = process.argv.slice(2);

  if (args[0] === '--check') {
    runCheck();
    return;
  }

  if (args.length < 2) {
    usage();
    process.exitCode = 1;
    return;
  }

  const [runTreeDir, command, ...rest] = args;

  if (command === 'set') {
    const laneId = rest[0];
    const pairs = rest.slice(1).map(parseKeyValue);
    const result = doSet(runTreeDir, laneId, pairs);
    console.log(`Updated ${result.laneFile} (${result.updatedKeys.join(', ')}, updated: ${result.updated})`);
    console.log(`Mirrored into ${result.indexFile} (table: ${result.mirroredTable}, comment: ${result.mirroredComment})`);
    return;
  }

  if (command === 'log') {
    const laneId = rest[0];
    const title = rest[1];
    let bodyFile = null;
    for (let i = 2; i < rest.length; i++) {
      if (rest[i] === '--body-file') {
        bodyFile = rest[i + 1];
        i++;
      }
    }
    const outPath = doLog(runTreeDir, laneId, title, bodyFile);
    console.log(outPath);
    return;
  }

  if (command === 'board') {
    const outArg = rest[0] || null;
    const outPath = doBoard(runTreeDir, outArg);
    console.log(outPath);
    return;
  }

  usage();
  process.exitCode = 1;
}

try {
  main();
} catch (err) {
  console.error(`lane-record.mjs: ${(err && err.message) || err}`);
  process.exit(1);
}
