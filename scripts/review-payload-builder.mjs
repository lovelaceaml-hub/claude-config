#!/usr/bin/env node
// review-payload-builder.mjs - assembles a completion review payload:
// a diff against a baseline commit (untracked files included), the plan's
// Decisions locked and Settled interfaces sections, any extra facts files,
// and a manifest with a sha256 per output file. Never edits the repo it
// reads from; never includes a plan's Build log or Decisions log text.
//
// Usage:
//   node review-payload-builder.mjs <repo-root> <baseline-sha> <out-dir>
//       [--plan <plan-path>] [--facts <file>] [--facts <file> ...]
//   node review-payload-builder.mjs --check
//
// Decision 7 (Lane Planner Wave 2): "review-payload-builder only
// assembles" -- it never mutates the repo it reads, and never weakens a
// review or safety rule.
//
// Coordinator ruling (Lane 4 addendum 2, 2026-09-06, plan critique
// rulings), both applied here:
//
// (d) The intent-to-add step never touches the real index. Every git
//     plumbing call in the diff-building sequence (read-tree, status,
//     add -N, diff) runs with GIT_INDEX_FILE pointed at a throwaway index
//     file inside <out-dir>, seeded from HEAD via "git read-tree HEAD"
//     before anything else touches it. The repo's real .git/index is never
//     opened for write by this script, regardless of what it already had
//     staged; --check proves this against a fixture repo with a partially
//     staged index by comparing the real index file byte for byte before
//     and after.
//
// (e) A sanitization pass runs over every text file this script writes
//     (the patch and the plan-context/facts bundle alike -- broader than
//     strictly required, since a secret is exactly as dangerous in either
//     one) and replaces every match of a named pattern set -- sk-... style
//     API keys, ghp_ and github_pat_ tokens, "Bearer <token>", AWS AKIA
//     keys, PEM private key blocks, and a password= or token= value -- with
//     "[redacted]". The manifest records the total redaction count.
//
// Node 24, ES module, no dependencies. This file's own source never
// contains a literal em dash or en dash character.

import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import crypto from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

// ---------------------------------------------------------------------
// git plumbing helper
// ---------------------------------------------------------------------

function runGit(repoRoot, args, extraEnv) {
  const result = spawnSync('git', args, {
    cwd: repoRoot,
    encoding: 'utf8',
    env: extraEnv ? { ...process.env, ...extraEnv } : process.env,
  });
  if (result.error) throw result.error;
  if (result.status !== 0) {
    throw new Error(`git ${args.join(' ')} failed (exit ${result.status}): ${(result.stderr || result.stdout || '').trim()}`);
  }
  return result.stdout;
}

function verifyGitRepo(repoRoot) {
  try {
    runGit(repoRoot, ['rev-parse', '--is-inside-work-tree']);
  } catch (err) {
    throw new Error(`${repoRoot} is not a git working tree: ${err.message}`);
  }
}

function verifyBaselineSha(repoRoot, baselineSha) {
  try {
    runGit(repoRoot, ['rev-parse', '--verify', `${baselineSha}^{commit}`]);
  } catch (err) {
    throw new Error(`baseline sha "${baselineSha}" does not resolve to a commit in ${repoRoot}: ${err.message}`);
  }
}

// ---------------------------------------------------------------------
// (d) diff building via a throwaway index, never the repo's real one
// ---------------------------------------------------------------------

// Parses `git status --porcelain=v1 --untracked-files=all` output and
// returns the list of paths reported as untracked ("?? path"). A quoted
// path (git quotes one containing a space or a special character) has its
// surrounding quotes stripped; this script does not need to unescape
// interior backslash sequences beyond that, since none of this plan's own
// fixtures or real usage names a path needing it.
function parseUntrackedPaths(porcelainOutput) {
  const paths = [];
  for (const line of porcelainOutput.split(/\r?\n/)) {
    if (!line.startsWith('?? ')) continue;
    let p = line.slice(3);
    if (p.length >= 2 && p[0] === '"' && p[p.length - 1] === '"') {
      p = p.slice(1, -1);
    }
    paths.push(p);
  }
  return paths;
}

// Builds the completion diff (baseline commit vs. working tree, untracked
// files included) using a throwaway index seeded from HEAD, per Lane 4
// addendum 2d. Returns the raw (not yet sanitized) patch text. The real
// repo index is never referenced by any command this function runs: every
// git call below carries GIT_INDEX_FILE pointing at throwawayIndexPath.
export function buildDiffWithThrowawayIndex({ repoRoot, baselineSha, throwawayIndexPath }) {
  const env = { GIT_INDEX_FILE: throwawayIndexPath };

  // Seed the throwaway index from HEAD (addendum 2d: "seeded from HEAD"),
  // never from whatever the real index currently has staged.
  runGit(repoRoot, ['read-tree', 'HEAD'], env);

  const untrackedOutput = runGit(repoRoot, ['status', '--porcelain=v1', '--untracked-files=all'], env);
  const untrackedPaths = parseUntrackedPaths(untrackedOutput);
  if (untrackedPaths.length > 0) {
    runGit(repoRoot, ['add', '-N', '--', ...untrackedPaths], env);
  }

  const patch = runGit(repoRoot, ['diff', baselineSha, '--', '.'], env);
  return { patch, untrackedPaths };
}

// ---------------------------------------------------------------------
// Plan section extraction: heading-aware, fence-aware, same technique as
// compile-lane-orders.mjs's own parser (duplicated here rather than
// imported, so this script stays a single self-contained file with no
// dependency on another script's internals or CLI side effects).
// ---------------------------------------------------------------------

const FENCE_LINE_RE = /^\s{0,3}(```+|~~~+)/;
const HEADING_LINE_RE = /^(#{1,6})\s+(.*?)\s*$/;

function parseHeadingsFenceAware(text) {
  const lines = text.split(/\r?\n/);
  const headings = [];
  let inFence = false;
  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];
    if (FENCE_LINE_RE.test(line)) {
      inFence = !inFence;
      continue;
    }
    if (inFence) continue;
    const m = line.match(HEADING_LINE_RE);
    if (m) headings.push({ level: m[1].length, text: m[2], lineIndex: i });
  }
  return { lines, headings };
}

function sectionText(lines, headings, idx) {
  const h = headings[idx];
  let end = lines.length;
  for (let j = idx + 1; j < headings.length; j++) {
    if (headings[j].level <= h.level) {
      end = headings[j].lineIndex;
      break;
    }
  }
  let sliceEnd = end;
  while (sliceEnd > h.lineIndex + 1 && lines[sliceEnd - 1].trim() === '') sliceEnd--;
  return lines.slice(h.lineIndex, sliceEnd).join('\n');
}

function findHeadingIndex(headings, level, exactText) {
  return headings.findIndex((h) => h.level === level && h.text === exactText);
}

// Extracts exactly "## Decisions locked" and "## Settled interfaces" from a
// plan's full text, by heading structure, never by a substring search --
// so a mention of "Build log" or "Decisions log" inside prose or a fence
// can never smuggle that section in, and the section boundary (next
// heading at level <= 2) means "## Build log" or "## Decisions log"
// immediately following either section is never included even when a
// plan orders its sections that way. Returns null for a section the plan
// does not have.
export function extractPlanContext(planText) {
  const { lines, headings } = parseHeadingsFenceAware(planText);
  const decisionsIdx = findHeadingIndex(headings, 2, 'Decisions locked');
  const settledIdx = findHeadingIndex(headings, 2, 'Settled interfaces');
  return {
    decisions: decisionsIdx === -1 ? null : sectionText(lines, headings, decisionsIdx),
    settled: settledIdx === -1 ? null : sectionText(lines, headings, settledIdx),
  };
}

// ---------------------------------------------------------------------
// (e) sanitization: named pattern set -> "[redacted]"
// ---------------------------------------------------------------------

// Wave 2 round 4 completion review finding M5: the old Bearer pattern
// redacted "Bearer <any 8+ token-alphabet chars>", which matched ordinary
// prose too -- "Use a Bearer authorization header when calling the API."
// became "[redacted]" outright. A value after "Bearer " is redacted only
// when it actually has a token's shape: a dot-separated JWT (three
// base64url segments), or a bare run of 20 or more base64url characters
// that contains both a letter and a digit (an ordinary English word never
// does). Trailing "=" padding is allowed on whichever shape matched.
const BEARER_TOKEN_RE =
  /\bBearer\s+(?:[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+|(?=[A-Za-z0-9_-]*[A-Za-z])(?=[A-Za-z0-9_-]*[0-9])[A-Za-z0-9_-]{20,})=*/g;

const SANITIZE_PATTERNS = [
  { name: 'sk- style API key', re: /\bsk-[A-Za-z0-9_-]{10,}\b/g },
  { name: 'ghp_ token', re: /\bghp_[A-Za-z0-9]{20,}\b/g },
  { name: 'github_pat_ token', re: /\bgithub_pat_[A-Za-z0-9_]{20,}\b/g },
  { name: 'Bearer token', re: BEARER_TOKEN_RE },
  { name: 'AWS AKIA key', re: /\bAKIA[0-9A-Z]{16}\b/g },
  { name: 'PEM private key block', re: /-----BEGIN [A-Z0-9 ]*PRIVATE KEY-----[\s\S]*?-----END [A-Z0-9 ]*PRIVATE KEY-----/g },
];

// Wave 2 finding E (2026-09-06 completion review): the password=/token=
// pass used to redact whatever non-space text followed the "=" sign,
// which meant an ordinary source line assigning a variable named
// `token` or `password` from an expression (a real payload line seen in
// production: `const token = lineMatch[1].trim().split(/\s+/)[0] || '';`)
// got mangled into `const token=[redacted] || '';`, an unrelated code
// change smuggled into a diff this script is supposed to only assemble,
// never mutate meaningfully. A value is redacted only when it is a
// quoted string literal (any content: a literal's contents are exactly
// the kind of thing that might be a real secret, so no further check
// runs on what is inside the quotes), or a bare literal that itself
// looks like a secret (16 or more characters of base64/hex-alphabet
// text, or a known secret prefix such as sk-, ghp_, github_pat_, xoxb-,
// or an AWS AKIA key). An identifier or an expression (anything else,
// including one ending in a property access, a call, or a boolean
// fallback like `|| ''`) is never touched.
const QUOTED_STRING_VALUE_RE = /^(["'`])(?:(?!\1).)*\1$/;
const BARE_SECRET_VALUE_RE =
  /^(?:sk-[A-Za-z0-9_-]{10,}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|xoxb-[A-Za-z0-9-]{10,}|AKIA[0-9A-Z]{16}|[A-Za-z0-9+/_-]{16,}=*)$/;

function looksLikeSecretValue(value) {
  return QUOTED_STRING_VALUE_RE.test(value) || BARE_SECRET_VALUE_RE.test(value);
}

// Matches "password" or "token" followed by "=" and either a quoted
// string literal (single, double, or backtick, capturing the whole
// quoted form so looksLikeSecretValue can check its wrapper) or a run
// of non-space characters, so `password = "a value"` and `token=abc123`
// both capture their whole value, not just up to the first internal
// space inside a quoted one.
const PASSWORD_TOKEN_ASSIGNMENT_RE =
  /\b(password|token)\s*=\s*("(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|`(?:[^`\\]|\\.)*`|\S+)/gi;

// Replaces every match of the named pattern set with "[redacted]" and
// returns { text, count }. The password=/token=<value> pass runs last and
// skips a value that is already exactly "[redacted]" (left behind by an
// earlier pattern, e.g. a ghp_ token that happened to follow "token="), so
// one real secret is never counted twice.
export function sanitizeText(text) {
  let out = text;
  let count = 0;
  for (const { re } of SANITIZE_PATTERNS) {
    out = out.replace(re, () => {
      count++;
      return '[redacted]';
    });
  }
  out = out.replace(PASSWORD_TOKEN_ASSIGNMENT_RE, (whole, key, value) => {
    if (value === '[redacted]') return whole;
    if (!looksLikeSecretValue(value)) return whole;
    count++;
    return `${key}=[redacted]`;
  });
  return { text: out, count };
}

// ---------------------------------------------------------------------
// Orchestration
// ---------------------------------------------------------------------

function sha256Hex(content) {
  return crypto.createHash('sha256').update(content).digest('hex');
}

// Builds the full payload into outDir and returns
// { files: [{ path, sha256 }], redactions, warnings }. Never edits
// repoRoot's real index (see buildDiffWithThrowawayIndex); the only
// filesystem writes this function makes are inside outDir (plus a
// throwaway index file inside outDir, removed before returning).
export function buildReviewPayload({ repoRoot, baselineSha, outDir, planPath, factsFiles }) {
  verifyGitRepo(repoRoot);
  verifyBaselineSha(repoRoot, baselineSha);
  fs.mkdirSync(outDir, { recursive: true });

  const warnings = [];
  let totalRedactions = 0;
  const files = [];

  // --- completion-diff.patch --------------------------------------------
  const throwawayIndexPath = path.join(outDir, '.throwaway-index');
  let rawPatch;
  try {
    const result = buildDiffWithThrowawayIndex({ repoRoot, baselineSha, throwawayIndexPath });
    rawPatch = result.patch;
  } finally {
    try {
      fs.rmSync(throwawayIndexPath, { force: true });
    } catch {
      // best effort cleanup only; the throwaway index is scratch, never
      // the repo's real one
    }
  }
  const sanitizedPatch = sanitizeText(rawPatch);
  totalRedactions += sanitizedPatch.count;
  const patchPath = path.join(outDir, 'completion-diff.patch');
  fs.writeFileSync(patchPath, sanitizedPatch.text, 'utf8');
  files.push({ path: patchPath, sha256: sha256Hex(sanitizedPatch.text) });

  // --- plan-context.md: Decisions locked + Settled interfaces, plus any
  // facts files appended -----------------------------------------------
  const contextParts = [];
  if (planPath) {
    if (!fs.existsSync(planPath)) {
      throw new Error(`--plan file not found: ${planPath}`);
    }
    const planText = fs.readFileSync(planPath, 'utf8');
    const { decisions, settled } = extractPlanContext(planText);
    if (decisions) contextParts.push(decisions);
    else warnings.push(`plan ${planPath} has no "## Decisions locked" section`);
    if (settled) contextParts.push(settled);
    else warnings.push(`plan ${planPath} has no "## Settled interfaces" section`);
  }

  for (const factsFile of factsFiles || []) {
    if (!fs.existsSync(factsFile)) {
      throw new Error(`--facts file not found: ${factsFile}`);
    }
    const body = fs.readFileSync(factsFile, 'utf8').trimEnd();
    contextParts.push(`## Facts: ${path.basename(factsFile)}\n\n${body}`);
  }

  if (contextParts.length > 0) {
    const sanitizedContext = sanitizeText(contextParts.join('\n\n'));
    totalRedactions += sanitizedContext.count;
    const contextPath = path.join(outDir, 'plan-context.md');
    fs.writeFileSync(contextPath, sanitizedContext.text.trimEnd() + '\n', 'utf8');
    files.push({ path: contextPath, sha256: sha256Hex(fs.readFileSync(contextPath, 'utf8')) });
  }

  return { files, redactions: totalRedactions, warnings };
}

function printManifest(result) {
  console.log('Manifest:');
  for (const f of result.files) {
    console.log(`${f.sha256}  ${f.path}`);
  }
  console.log(`redactions: ${result.redactions}`);
  for (const w of result.warnings) {
    console.error(`review-payload-builder.mjs: warning: ${w}`);
  }
}

// ---------------------------------------------------------------------
// --check: self-test against a scratch git repo built at runtime (a
// nested .git directory is never checked into fixtures/, since that would
// itself look like a submodule/gitlink to this repo's own git) plus static
// plan/facts fixtures.
// ---------------------------------------------------------------------

function runCheck() {
  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const fixtureDir = path.join(scriptDir, 'fixtures', 'review-payload-builder');

  const results = [];
  const record = (name, pass, detail) => {
    results.push({ name, pass });
    console.log(`[${pass ? 'PASS' : 'FAIL'}] ${name}${detail ? ' - ' + detail : ''}`);
  };

  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'review-payload-check-'));
  try {
    // --- build a scratch git repo, committed baseline, then dirty it ----
    const repoRoot = path.join(tmpDir, 'repo');
    fs.cpSync(path.join(fixtureDir, 'seed-repo'), repoRoot, { recursive: true });
    runGit(repoRoot, ['init', '-q']);
    runGit(repoRoot, ['config', 'user.email', 'test@example.com']);
    runGit(repoRoot, ['config', 'user.name', 'Test']);
    runGit(repoRoot, ['add', '-A']);
    runGit(repoRoot, ['commit', '-q', '-m', 'baseline']);
    const baselineSha = runGit(repoRoot, ['rev-parse', 'HEAD']).trim();

    // Dirty the working tree after the baseline: modify a tracked file,
    // add a new untracked file, and partially stage a second new file
    // directly into the REAL index (this is exactly the scenario addendum
    // 2d calls out: "a fixture repo with a partially staged index").
    fs.appendFileSync(path.join(repoRoot, 'app.js'), '\nexport const added = 1;\n');
    fs.writeFileSync(path.join(repoRoot, 'new-untracked.js'), 'export const brandNew = true;\n');
    fs.writeFileSync(path.join(repoRoot, 'partially-staged.js'), 'export const staged = true;\n');
    runGit(repoRoot, ['add', 'partially-staged.js']);

    const realIndexPath = path.join(repoRoot, '.git', 'index');
    const realIndexBefore = fs.readFileSync(realIndexPath);

    const outDir = path.join(tmpDir, 'out');
    const planPath = path.join(fixtureDir, 'plan-with-secrets-and-logs.md');
    const factsPath = path.join(fixtureDir, 'facts-with-secret.md');
    const result = buildReviewPayload({
      repoRoot,
      baselineSha,
      outDir,
      planPath,
      factsFiles: [factsPath],
    });

    // --- (d): the real index is untouched -------------------------------
    const realIndexAfter = fs.readFileSync(realIndexPath);
    record('the real .git/index is byte-identical after building the payload', Buffer.compare(realIndexBefore, realIndexAfter) === 0);
    record('no throwaway index file is left behind in out-dir', !fs.existsSync(path.join(outDir, '.throwaway-index')));

    // --- completion-diff.patch: modified + untracked + partially staged,
    // all present, and the real-index staging state made no difference --
    const patchPath = path.join(outDir, 'completion-diff.patch');
    record('completion-diff.patch was written', fs.existsSync(patchPath));
    const patchText = fs.readFileSync(patchPath, 'utf8');
    record('the patch includes the modified tracked file', patchText.includes('app.js') && patchText.includes('added'));
    record('the patch includes the untracked new file as an addition', patchText.includes('new-untracked.js') && patchText.includes('brandNew'));
    record(
      'the patch includes the partially-staged file the same way (staging it in the real index changed nothing)',
      patchText.includes('partially-staged.js') && patchText.includes('staged')
    );

    // --- plan context: Decisions locked + Settled interfaces present,
    // Build log and Decisions log text never present -------------------
    const contextPath = path.join(outDir, 'plan-context.md');
    record('plan-context.md was written', fs.existsSync(contextPath));
    const contextText = fs.readFileSync(contextPath, 'utf8');
    record('plan context includes Decisions locked', contextText.includes('## Decisions locked') && contextText.includes('MARKER-DECISION-ONE'));
    record('plan context includes Settled interfaces (with its nested subsection)', contextText.includes('## Settled interfaces') && contextText.includes('MARKER-SETTLED-SUB-A'));
    record('plan context never includes the Build log heading', !contextText.includes('## Build log'));
    record('plan context never includes the Build log body text', !contextText.includes('MARKER-BUILD-LOG-SHOULD-NEVER-APPEAR'));
    record('plan context never includes the Decisions log heading', !contextText.includes('## Decisions log'));
    record('plan context never includes the Decisions log body text', !contextText.includes('MARKER-DECISIONS-LOG-SHOULD-NEVER-APPEAR'));
    record('plan context appends the facts file under its own heading', contextText.includes('## Facts: facts-with-secret.md'));

    // --- (e): every secret pattern is redacted everywhere it could land -
    const rawFacts = fs.readFileSync(factsPath, 'utf8');
    const secretNeedles = ['sk-FAKESECRETVALUE1234567890', 'ghp_FAKEFAKEFAKEFAKEFAKE1234567890AB', 'hunter2value', 'FAKEBEARERTOKENVALUE1234567890ABCDEFGH', 'AKIAABCDEFGHIJKLMNOP', 'MIIFAKEKEYDATAFAKEKEYDATAFAKEKEYDATA'];
    for (const needle of secretNeedles) {
      record(`the fixture facts file actually contains "${needle}" (sanity check)`, rawFacts.includes(needle));
      record(`"${needle}" never appears in plan-context.md`, !contextText.includes(needle));
      record(`"${needle}" never appears in completion-diff.patch`, !patchText.includes(needle));
    }
    record('plan-context.md carries [redacted] in place of the secrets', (contextText.match(/\[redacted\]/g) || []).length >= secretNeedles.length);
    record('the manifest reports a positive redaction count', result.redactions > 0);

    // --- manifest shape --------------------------------------------------
    record('buildReviewPayload returns one manifest entry per output file', result.files.length === 2);
    record('every manifest entry carries a 64 hex char sha256', result.files.every((f) => /^[0-9a-f]{64}$/.test(f.sha256)));
    const actualPatchSha = sha256Hex(fs.readFileSync(patchPath, 'utf8'));
    record('the patch manifest entry matches the file actually on disk', result.files.find((f) => f.path === patchPath).sha256 === actualPatchSha);

    // --- a bad baseline sha throws before writing anything ---------------
    const outDir2 = path.join(tmpDir, 'out-bad-baseline');
    let threwBadBaseline = false;
    try {
      buildReviewPayload({ repoRoot, baselineSha: 'not-a-real-sha', outDir: outDir2, planPath: null, factsFiles: [] });
    } catch {
      threwBadBaseline = true;
    }
    record('an unresolvable baseline sha throws', threwBadBaseline);
    record('a rejected baseline never leaves a completion-diff.patch behind', !fs.existsSync(path.join(outDir2, 'completion-diff.patch')));

    // --- no --plan and no --facts still succeeds, with only the patch ---
    const outDir3 = path.join(tmpDir, 'out-no-plan');
    const noPlanResult = buildReviewPayload({ repoRoot, baselineSha, outDir: outDir3, planPath: null, factsFiles: [] });
    record('with no --plan and no --facts, only completion-diff.patch is written', noPlanResult.files.length === 1 && noPlanResult.files[0].path.endsWith('completion-diff.patch'));

    // --- sanitizeText unit checks -----------------------------------------
    const sanitizedInline = sanitizeText('token=ghp_ABCDEFGHIJ1234567890ABCD and password="plainvalue123"');
    record('sanitizeText redacts a token= value', sanitizedInline.text.includes('token=[redacted]'));
    record('sanitizeText redacts a quoted password= value', sanitizedInline.text.includes('password=[redacted]'));
    record('sanitizeText does not double count a token= value already redacted by the ghp_ pattern', sanitizedInline.count === 2);

    // Finding E (wave 2 M1, 2026-09-06 completion review): a value that
    // is an identifier or an expression, not a quoted literal or a
    // bare secret-looking literal, must never be touched, even though
    // it is assigned to a variable literally named `token` or
    // `password`. This exact line was seen mangled into
    // `const token=[redacted] || '';` in a real completion-diff.patch
    // before this fix.
    const ordinarySourceLine = "const token = lineMatch[1].trim().split(/\\s+/)[0] || '';";
    const sanitizedOrdinaryLine = sanitizeText(ordinarySourceLine);
    record('sanitizeText leaves an ordinary token= expression assignment completely unchanged', sanitizedOrdinaryLine.text === ordinarySourceLine);
    record('sanitizeText counts no redaction in that ordinary line', sanitizedOrdinaryLine.count === 0);

    const ordinaryPasswordLine = "const password = getStoredPassword(userId) || defaultPassword;";
    const sanitizedOrdinaryPasswordLine = sanitizeText(ordinaryPasswordLine);
    record('sanitizeText leaves an ordinary password= expression assignment completely unchanged', sanitizedOrdinaryPasswordLine.text === ordinaryPasswordLine);

    // A real quoted token assignment (a genuine secret value, wrapped in
    // quotes) is still redacted.
    const quotedTokenLine = 'const token = "abcDEF012345six7890nine";';
    const sanitizedQuotedTokenLine = sanitizeText(quotedTokenLine);
    // The replacement always renders "key=[redacted]" with no surrounding
    // spaces, matching the pre-existing (pre-finding-E) normalization
    // this function has always done, unrelated to this finding's fix.
    record('sanitizeText redacts a real quoted token= assignment', sanitizedQuotedTokenLine.text === 'const token=[redacted];');
    record('sanitizeText counts exactly one redaction for the quoted token= assignment', sanitizedQuotedTokenLine.count === 1);

    // A bare, sufficiently long secret-looking literal (no quotes, no
    // known prefix) is still redacted; a short bare word is not.
    const bareLongTokenLine = 'token=AbCdEf0123456789GhIjKl';
    record('sanitizeText redacts a long bare base64/hex-looking token= value', sanitizeText(bareLongTokenLine).text === 'token=[redacted]');
    const bareShortTokenLine = 'token=short1';
    record('sanitizeText leaves a short bare token= value unchanged', sanitizeText(bareShortTokenLine).text === bareShortTokenLine);

    // --- M5 (round 4 completion review): the Bearer pattern requires a
    // real token shape, so ordinary prose survives and a real-looking JWT
    // is still redacted ---------------------------------------------------
    const bearerProseSentence = 'Use a Bearer authorization header when calling the API.';
    const sanitizedBearerProse = sanitizeText(bearerProseSentence);
    record('sanitizeText leaves an ordinary Bearer prose sentence completely unchanged', sanitizedBearerProse.text === bearerProseSentence);
    record('sanitizeText counts no redaction in the Bearer prose sentence', sanitizedBearerProse.count === 0);

    const fakeJwt =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIn0.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';
    const realBearerLine = `Authorization: Bearer ${fakeJwt}`;
    const sanitizedBearerJwt = sanitizeText(realBearerLine);
    record('sanitizeText redacts a real-looking Bearer JWT', sanitizedBearerJwt.text === 'Authorization: [redacted]');
    record('sanitizeText counts exactly one redaction for the Bearer JWT', sanitizedBearerJwt.count === 1);

    const bareLongBearerToken = 'Bearer AbCdEf0123456789GhIjKlMnOpQr';
    const sanitizedBareLongBearer = sanitizeText(bareLongBearerToken);
    record('sanitizeText redacts a real-looking bare Bearer token (20+ chars, letters and digits)', sanitizedBareLongBearer.text === '[redacted]');

    const bearerShortWord = 'Bearer token123';
    const sanitizedBearerShortWord = sanitizeText(bearerShortWord);
    record('sanitizeText leaves a short word after Bearer unchanged (under 20 chars is never a real token)', sanitizedBearerShortWord.text === bearerShortWord);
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
  console.log(`review-payload-builder.mjs --check: OK (${results.length} assertions passed)`);
}

// ---------------------------------------------------------------------
// CLI entry point
// ---------------------------------------------------------------------

function usage() {
  console.error('Usage: review-payload-builder.mjs <repo-root> <baseline-sha> <out-dir>');
  console.error('           [--plan <plan-path>] [--facts <file>] [--facts <file> ...]');
  console.error('       review-payload-builder.mjs --check');
}

function parseArgv(args) {
  const positional = [];
  let planPath = null;
  const factsFiles = [];
  for (let i = 0; i < args.length; i++) {
    if (args[i] === '--plan') {
      planPath = args[++i];
    } else if (args[i] === '--facts') {
      factsFiles.push(args[++i]);
    } else {
      positional.push(args[i]);
    }
  }
  return { positional, planPath, factsFiles };
}

function main() {
  const args = process.argv.slice(2);

  if (args[0] === '--check') {
    runCheck();
    return;
  }

  const { positional, planPath, factsFiles } = parseArgv(args);
  if (positional.length !== 3) {
    usage();
    process.exitCode = 1;
    return;
  }

  const [repoRoot, baselineSha, outDir] = positional;
  const result = buildReviewPayload({
    repoRoot: path.resolve(repoRoot),
    baselineSha,
    outDir: path.resolve(outDir),
    planPath: planPath ? path.resolve(planPath) : null,
    factsFiles: factsFiles.map((f) => path.resolve(f)),
  });
  printManifest(result);
}

const isMainModule = process.argv[1] && import.meta.url === `file://${process.argv[1]}`;
if (isMainModule) {
  try {
    main();
  } catch (err) {
    console.error(`review-payload-builder.mjs: ${(err && err.message) || err}`);
    process.exit(1);
  }
}
