#!/usr/bin/env node
// lane-board.mjs - render a self-contained HTML lane board fragment from a
// plan's record tree (docs/runs/<plan-id>/).
//
// Usage:
//   node lane-board.mjs <run-tree-dir> <out.html>
//   node lane-board.mjs --check
//
// Node 24, ES module, no dependencies. Reads INDEX.md (title, plan path,
// runner, baselines table, the machine-readable lane comment blocks), each
// lanes/*.md file's front matter (front matter wins over the INDEX comment
// block when both exist), decisions/*.md, and logs/*.md, then writes one
// HTML fragment with no <!doctype>, <html>, <head>, or <body> tags (the
// Artifact host wraps the fragment). All text pulled from the record tree
// is treated as untrusted data and HTML-escaped before it is written out.

import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

// ---------------------------------------------------------------------
// Small helpers
// ---------------------------------------------------------------------

function esc(value) {
  return String(value == null ? '' : value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

function assert(cond, message) {
  if (!cond) {
    throw new Error('Assertion failed: ' + message);
  }
}

function laneNumber(id) {
  const m = String(id || '').match(/(\d+)/);
  return m ? parseInt(m[1], 10) : Number.MAX_SAFE_INTEGER;
}

const KNOWN_STATES = ['planned', 'running', 'landed', 'reviewed', 'merged', 'deployed', 'blocked'];

function stateClass(state) {
  const s = String(state || '').trim().toLowerCase();
  return KNOWN_STATES.includes(s) ? s : 'unknown';
}

function parseDependsOn(value) {
  if (!value) return [];
  const v = String(value).trim();
  if (v === '' || v.toLowerCase() === 'none' || v.toLowerCase() === 'pending') return [];
  // depends_on may be space separated, comma separated, or both.
  return v.split(/[\s,]+/).filter(Boolean);
}

// Strips one layer of matching double quotes from a front matter value.
// Front matter values may be unquoted or double quoted; single characters
// or unmatched quotes are left as-is.
function stripQuotes(value) {
  if (value.length >= 2 && value[0] === '"' && value[value.length - 1] === '"') {
    return value.slice(1, -1);
  }
  return value;
}

function titleFromFilename(filename) {
  return filename.replace(/\.md$/i, '').replace(/[-_]+/g, ' ').trim();
}

// ---------------------------------------------------------------------
// Front matter parsing (lanes/*.md)
// ---------------------------------------------------------------------

function parseFrontMatter(content) {
  const lines = content.split(/\r?\n/);
  if ((lines[0] || '').trim() !== '---') {
    // No opening delimiter at all: this is not an attempt at front matter,
    // just a file with none. Not malformed.
    return { attrs: {}, body: content, malformed: false };
  }
  let end = -1;
  for (let i = 1; i < lines.length; i++) {
    if (lines[i].trim() === '---') {
      end = i;
      break;
    }
  }
  if (end === -1) {
    // Opened a front matter block but never closed it. Malformed: never
    // throw, hand the caller an empty attrs object and a flag instead.
    return { attrs: {}, body: content, malformed: true };
  }
  const attrs = {};
  for (const line of lines.slice(1, end)) {
    const m = line.match(/^([A-Za-z0-9_]+):\s*(.*)$/);
    if (m) {
      // Unknown keys are simply carried into attrs and ignored by every
      // reader that does not look them up by name.
      attrs[m[1]] = stripQuotes(m[2].trim());
    }
  }
  const body = lines.slice(end + 1).join('\n');
  return { attrs, body, malformed: false };
}

// ---------------------------------------------------------------------
// INDEX.md parsing
// ---------------------------------------------------------------------

// Splits a markdown table under a "## Heading" into rows of raw cell
// strings, skipping the header row and the separator row underneath it.
function parseSimpleTable(content, sectionHeadingRegex) {
  const match = content.match(sectionHeadingRegex);
  if (!match) return [];
  const rest = content.slice(match.index + match[0].length);
  const nextHeadingIdx = rest.search(/^##\s+/m);
  const section = nextHeadingIdx === -1 ? rest : rest.slice(0, nextHeadingIdx);
  const tableLines = section.split(/\r?\n/).filter((l) => l.trim().startsWith('|'));
  const rows = [];
  tableLines.forEach((line, i) => {
    if (i < 2) return; // header row, then the --- separator row
    const cells = line.split('|').slice(1, -1).map((c) => c.trim());
    rows.push(cells);
  });
  return rows;
}

function parseIndexFile(content) {
  const titleMatch = content.match(/^#\s*Run:\s*(.+)$/m);
  const planPathMatch = content.match(/^Plan file:\s*(.+)$/m);
  const runnerMatch = content.match(/^Runner:\s*(.+)$/m);
  const coordinatorMatch = content.match(/^Coordinator:\s*(.+)$/m);

  const laneRows = parseSimpleTable(content, /^##\s+Lanes\s*$/m)
    .map((cells) => ({
      lane: cells[0],
      title: cells[1],
      state: cells[2],
      model: cells[3],
      worktree: cells[4],
      review: cells[5],
      depends_on: cells[6],
    }))
    .filter((r) => /^[A-Za-z0-9]+$/.test(r.lane || ''));

  const baselineRows = parseSimpleTable(content, /^##\s+Baselines\s*$/m).map((cells) => ({
    repo: cells[0],
    path: cells[1],
    branch: cells[2],
    head: cells[3],
  }));

  const commentRows = [];
  // The fields are fixed order (lane, state, model, worktree, review,
  // updated) but a value such as a worktree path or a "fable then
  // opus-5 at L6" review string may itself contain spaces. Capture each
  // value lazily up to the next known key label instead of stopping at
  // the first run of whitespace, so multi-word values survive.
  const commentRegex =
    /<!--\s*lane:\s*(.+?)\s+state:\s*(.+?)\s+model:\s*(.+?)\s+worktree:\s*(.+?)\s+review:\s*(.+?)\s+updated:\s*(.+?)\s*-->/g;
  let cm;
  while ((cm = commentRegex.exec(content)) !== null) {
    commentRows.push({
      lane: cm[1],
      state: cm[2],
      model: cm[3],
      worktree: cm[4],
      review: cm[5],
      updated: cm[6],
    });
  }

  return {
    title: titleMatch ? titleMatch[1].trim() : null,
    planPath: planPathMatch ? planPathMatch[1].trim() : null,
    runner: runnerMatch ? runnerMatch[1].trim() : null,
    coordinator: coordinatorMatch ? coordinatorMatch[1].trim() : null,
    laneRows,
    baselineRows,
    commentRows,
  };
}

// ---------------------------------------------------------------------
// Merge lane data: INDEX table row, then INDEX comment block, then the
// lane file's own front matter (which wins whenever it exists).
// ---------------------------------------------------------------------

function buildLaneMap(runTreeDir, indexInfo) {
  const laneMap = new Map();

  for (const row of indexInfo.laneRows) {
    const id = row.lane;
    laneMap.set(id, {
      id,
      title: row.title || null,
      state: row.state || null,
      model: row.model || null,
      worktree: row.worktree || null,
      review: row.review || null,
      depends_on: parseDependsOn(row.depends_on),
      updated: null,
    });
  }

  for (const row of indexInfo.commentRows) {
    const id = row.lane;
    const existing = laneMap.get(id) || { id, title: null, depends_on: [] };
    existing.state = row.state || existing.state;
    existing.model = row.model || existing.model;
    existing.worktree = row.worktree || existing.worktree;
    existing.review = row.review || existing.review;
    existing.updated = row.updated || existing.updated;
    laneMap.set(id, existing);
  }

  const lanesDir = path.join(runTreeDir, 'lanes');
  if (fs.existsSync(lanesDir)) {
    const files = fs
      .readdirSync(lanesDir)
      .filter((f) => f.toLowerCase().endsWith('.md'))
      .sort();
    for (const file of files) {
      // Never let one bad lane file take down the whole board: any error
      // reading or parsing it renders that lane as state unknown with a
      // visible note instead of throwing.
      let fallbackId = file.replace(/\.md$/i, '');
      try {
        const fileContent = fs.readFileSync(path.join(lanesDir, file), 'utf8');
        const { attrs, malformed } = parseFrontMatter(fileContent);
        const id = (attrs.lane || fallbackId).trim();
        const existing = laneMap.get(id) || { id, depends_on: [] };
        if (malformed) {
          existing.state = 'unknown';
          existing.note = `${file}: front matter could not be parsed (missing closing --- delimiter); showing defaults.`;
        } else {
          if (attrs.title !== undefined) existing.title = attrs.title;
          if (attrs.state !== undefined) existing.state = attrs.state;
          if (attrs.model !== undefined) existing.model = attrs.model;
          if (attrs.worktree !== undefined) existing.worktree = attrs.worktree;
          if (attrs.review !== undefined) existing.review = attrs.review;
          if (attrs.updated !== undefined) existing.updated = attrs.updated;
          if (attrs.depends_on !== undefined) existing.depends_on = parseDependsOn(attrs.depends_on);
        }
        laneMap.set(id, existing);
      } catch (err) {
        const existing = laneMap.get(fallbackId) || { id: fallbackId, depends_on: [] };
        existing.state = 'unknown';
        existing.note = `${file}: could not be read or parsed (${err && err.message ? err.message : err}); showing defaults.`;
        laneMap.set(fallbackId, existing);
      }
    }
  }

  for (const lane of laneMap.values()) {
    lane.title = lane.title || lane.id;
    lane.state = (lane.state || 'pending').toLowerCase();
    lane.model = lane.model || 'pending';
    lane.worktree = lane.worktree || 'pending';
    lane.review = lane.review || 'pending';
    lane.updated = lane.updated || 'pending';
    lane.depends_on = lane.depends_on || [];
  }

  return laneMap;
}

function pickIntegrationLane(lanes) {
  if (lanes.length === 0) return null;
  const candidates = lanes.filter((l) => l.depends_on.length > 1);
  if (candidates.length === 0) {
    // No lane declares two or more dependencies (every freshly seeded
    // tree looks like this): there is no integration lane yet. Render
    // every lane as an ordinary column and draw no bottom bar, rather
    // than guessing that the highest-numbered lane is the integration
    // lane.
    return null;
  }
  if (candidates.length === 1) return candidates[0];
  return candidates.reduce((a, b) => (laneNumber(b.id) > laneNumber(a.id) ? b : a));
}

// ---------------------------------------------------------------------
// decisions/*.md and logs/*.md: first heading (or filename) plus the
// first paragraph.
// ---------------------------------------------------------------------

function extractTitleAndParagraph(content, fallbackTitle) {
  const lines = content.split(/\r?\n/);
  let idx = 0;
  let title = null;

  while (idx < lines.length && lines[idx].trim() === '') idx++;
  const headingMatch = idx < lines.length ? lines[idx].match(/^#{1,6}\s+(.*)$/) : null;
  if (headingMatch) {
    title = headingMatch[1].trim();
    idx++;
  }
  if (!title) title = fallbackTitle;

  let para = '';
  for (; idx < lines.length; idx++) {
    const line = lines[idx].trim();
    if (line === '') {
      if (para) break;
      continue;
    }
    if (/^#{1,6}\s+/.test(line)) {
      if (para) break;
      continue;
    }
    if (/^[-*]\s+/.test(line) && !para) {
      // First real content is a list item (common in decision logs): use
      // that single item as the paragraph rather than pulling in the rest
      // of the list.
      para = line.replace(/^[-*]\s+/, '');
      idx++;
      break;
    }
    para += (para ? ' ' : '') + line;
  }

  return { title, paragraph: para };
}

function listMarkdownEntries(dir) {
  if (!fs.existsSync(dir)) return [];
  return fs
    .readdirSync(dir)
    .filter((f) => f.toLowerCase().endsWith('.md'))
    .sort()
    .map((file) => {
      const content = fs.readFileSync(path.join(dir, file), 'utf8');
      const { title, paragraph } = extractTitleAndParagraph(content, titleFromFilename(file));
      return { file, title, paragraph };
    });
}

// ---------------------------------------------------------------------
// HTML rendering
// ---------------------------------------------------------------------

function buildHtml({ indexInfo, lanes, decisions, logs }) {
  const pageTitle = indexInfo.title || 'Lane Board';
  const integrationLane = pickIntegrationLane(lanes);
  const topLanes = integrationLane ? lanes.filter((l) => l.id !== integrationLane.id) : lanes;

  const laneCard = (lane, extraClass) => `
    <div class="lane-col ${extraClass || ''}" data-lane="${esc(lane.id)}">
      <div class="lane-card state-${stateClass(lane.state)}">
        <div class="lane-head">
          <span class="lane-id">${esc(lane.id)}</span>
          <span class="lane-state">${esc(lane.state)}</span>
        </div>
        <h3 class="lane-title">${esc(lane.title)}</h3>
        <dl class="lane-meta">
          <dt>Model</dt><dd>${esc(lane.model)}</dd>
          <dt>Worktree</dt><dd class="mono">${esc(lane.worktree)}</dd>
          <dt>Review</dt><dd>${esc(lane.review)}</dd>
          <dt>Depends on</dt><dd>${lane.depends_on.length ? lane.depends_on.map((d) => esc(d)).join(', ') : 'none'}</dd>
          <dt>Updated</dt><dd>${esc(lane.updated)}</dd>
        </dl>
        ${lane.note ? `<p class="lane-note">${esc(lane.note)}</p>` : ''}
      </div>
    </div>`;

  const laneColumnsHtml = topLanes.map((l) => laneCard(l)).join('\n');

  // Arrows: for every top lane the integration lane depends on, draw a
  // vertical arrow straight down at that lane's column center into the
  // integration bar.
  let arrowsSvg = '';
  if (integrationLane && topLanes.length > 0) {
    const n = topLanes.length;
    const paths = [];
    topLanes.forEach((lane, i) => {
      if (integrationLane.depends_on.includes(lane.id)) {
        const cx = ((i + 0.5) / n) * 100;
        // Coordinates are percentages resolved directly against the
        // rendered SVG viewport (no viewBox on this element), so there is
        // no non-uniform coordinate-system scale to distort the stroke or
        // the arrowhead the way a square viewBox stretched with
        // preserveAspectRatio="none" over a wide, short box would.
        // vector-effect keeps the stroke a constant on-screen width even
        // if a future change reintroduces a transform.
        paths.push(
          `<line x1="${cx}%" y1="4%" x2="${cx}%" y2="96%" vector-effect="non-scaling-stroke" class="dep-arrow" marker-end="url(#arrowhead)" />`
        );
      }
    });
    if (paths.length > 0) {
      arrowsSvg = `
    <div class="arrows-gap">
      <svg class="arrows-svg" aria-hidden="true">
        <defs>
          <marker id="arrowhead" viewBox="0 0 10 10" refX="5" refY="8" markerWidth="6" markerHeight="6" markerUnits="userSpaceOnUse" orient="auto">
            <path d="M0,0 L10,0 L5,10 z" class="dep-arrowhead" />
          </marker>
        </defs>
        ${paths.join('\n        ')}
      </svg>
    </div>`;
    }
  }

  const integrationHtml = integrationLane
    ? `
    <div class="integration-lane state-${stateClass(integrationLane.state)}" data-lane="${esc(integrationLane.id)}">
      <div class="lane-head">
        <span class="lane-id">${esc(integrationLane.id)}</span>
        <span class="lane-state">${esc(integrationLane.state)}</span>
      </div>
      <h3 class="lane-title">${esc(integrationLane.title)} (integration)</h3>
      <dl class="lane-meta lane-meta-row">
        <dt>Model</dt><dd>${esc(integrationLane.model)}</dd>
        <dt>Review</dt><dd>${esc(integrationLane.review)}</dd>
        <dt>Depends on</dt><dd>${integrationLane.depends_on.length ? integrationLane.depends_on.map((d) => esc(d)).join(', ') : 'none'}</dd>
        <dt>Updated</dt><dd>${esc(integrationLane.updated)}</dd>
      </dl>
      ${integrationLane.note ? `<p class="lane-note">${esc(integrationLane.note)}</p>` : ''}
    </div>`
    : '';

  const baselinesHtml =
    indexInfo.baselineRows && indexInfo.baselineRows.length
      ? `
      <table class="baselines-table">
        <thead><tr><th>Repo</th><th>Path</th><th>Branch</th><th>Baseline HEAD</th></tr></thead>
        <tbody>
          ${indexInfo.baselineRows
            .map(
              (b) =>
                `<tr><td>${esc(b.repo)}</td><td class="mono">${esc(b.path)}</td><td>${esc(b.branch)}</td><td class="mono">${esc(b.head)}</td></tr>`
            )
            .join('\n          ')}
        </tbody>
      </table>`
      : '';

  const decisionsHtml = decisions.length
    ? decisions
        .map(
          (d) => `
        <div class="decision-card">
          <h4>${esc(d.title)}</h4>
          <p>${esc(d.paragraph)}</p>
          <span class="file-tag mono">${esc(d.file)}</span>
        </div>`
        )
        .join('\n')
    : '<p class="empty-note">No decisions recorded yet.</p>';

  const logsHtml = logs.length
    ? logs
        .map(
          (l) => `
        <li class="log-entry">
          <span class="file-tag mono">${esc(l.file)}</span>
          <strong>${esc(l.title)}</strong>
          <p>${esc(l.paragraph)}</p>
        </li>`
        )
        .join('\n')
    : '<li class="empty-note">No events logged yet.</li>';

  return `<title>${esc(pageTitle)} lane board</title>
<style>
  :root {
    --bg: #f7f7f8;
    --panel-bg: #ffffff;
    --border: #d8d8dd;
    --text: #1b1b1f;
    --text-muted: #5b5b63;
    --accent: #3355dd;
    --arrow-color: #6b6b76;
    --state-planned: #8a8a94;
    --state-running: #2a7de1;
    --state-landed: #2f9e5a;
    --state-reviewed: #b8860b;
    --state-merged: #7a4fd1;
    --state-deployed: #178a7a;
    --state-blocked: #cc3333;
    --state-unknown: #9a9aa2;
  }
  @media (prefers-color-scheme: dark) {
    :root:not([data-theme="light"]) {
      --bg: #17171b;
      --panel-bg: #202024;
      --border: #3a3a41;
      --text: #ececef;
      --text-muted: #a7a7b1;
      --accent: #7d9bff;
      --arrow-color: #9a9aa5;
      --state-planned: #9d9da8;
      --state-running: #5aa4f2;
      --state-landed: #4fc27f;
      --state-reviewed: #e0b23c;
      --state-merged: #a785ea;
      --state-deployed: #3fc3b0;
      --state-blocked: #f26161;
      --state-unknown: #b3b3bd;
    }
  }
  :root[data-theme="dark"] {
    --bg: #17171b;
    --panel-bg: #202024;
    --border: #3a3a41;
    --text: #ececef;
    --text-muted: #a7a7b1;
    --accent: #7d9bff;
    --arrow-color: #9a9aa5;
    --state-planned: #9d9da8;
    --state-running: #5aa4f2;
    --state-landed: #4fc27f;
    --state-reviewed: #e0b23c;
    --state-merged: #a785ea;
    --state-deployed: #3fc3b0;
    --state-blocked: #f26161;
    --state-unknown: #b3b3bd;
  }

  body { background: var(--bg); }

  .board {
    background: var(--bg);
    color: var(--text);
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
    padding: 16px;
    box-sizing: border-box;
    max-width: 100%;
  }
  .board * { box-sizing: border-box; }

  .coordinator-box {
    background: var(--panel-bg);
    border: 1px solid var(--border);
    border-radius: 10px;
    padding: 16px 20px;
    margin-bottom: 20px;
  }
  .coordinator-box h1 {
    margin: 0 0 8px 0;
    font-size: 1.25rem;
  }
  .coordinator-box dl {
    display: grid;
    grid-template-columns: max-content 1fr;
    gap: 4px 12px;
    margin: 0 0 10px 0;
    font-size: 0.85rem;
  }
  .coordinator-box dt { color: var(--text-muted); }
  .coordinator-box dd { margin: 0; word-break: break-word; }

  .baselines-table {
    width: 100%;
    border-collapse: collapse;
    font-size: 0.78rem;
    display: block;
    overflow-x: auto;
  }
  .baselines-table th, .baselines-table td {
    border-bottom: 1px solid var(--border);
    padding: 4px 8px;
    text-align: left;
    white-space: nowrap;
  }

  .lanes-wrap { margin-bottom: 24px; }

  /* The lane columns, the arrows gap, and the integration bar share one
     horizontally scrolling container so narrow viewports scroll this
     region instead of squeezing every lane column unreadably thin. The
     page body itself never scrolls horizontally. */
  .lanes-scroll {
    overflow-x: auto;
    overflow-y: hidden;
  }
  .lanes-inner { width: 100%; }

  .lanes-row {
    display: grid;
    gap: 14px;
    align-items: stretch;
  }

  .lane-col { min-width: 0; }

  .lane-card, .integration-lane {
    background: var(--panel-bg);
    border: 1px solid var(--border);
    border-left: 5px solid var(--state-unknown);
    border-radius: 8px;
    padding: 12px 14px;
    height: 100%;
  }

  .lane-card.state-planned, .integration-lane.state-planned { border-left-color: var(--state-planned); }
  .lane-card.state-running, .integration-lane.state-running { border-left-color: var(--state-running); }
  .lane-card.state-landed, .integration-lane.state-landed { border-left-color: var(--state-landed); }
  .lane-card.state-reviewed, .integration-lane.state-reviewed { border-left-color: var(--state-reviewed); }
  .lane-card.state-merged, .integration-lane.state-merged { border-left-color: var(--state-merged); }
  .lane-card.state-deployed, .integration-lane.state-deployed { border-left-color: var(--state-deployed); }
  .lane-card.state-blocked, .integration-lane.state-blocked { border-left-color: var(--state-blocked); }
  .lane-card.state-unknown, .integration-lane.state-unknown { border-left-color: var(--state-unknown); }

  .lane-head {
    display: flex;
    justify-content: space-between;
    align-items: center;
    font-size: 0.72rem;
    color: var(--text-muted);
    text-transform: uppercase;
    letter-spacing: 0.04em;
    margin-bottom: 6px;
  }
  .lane-id { font-weight: 700; color: var(--text); }

  .lane-title {
    margin: 0 0 8px 0;
    font-size: 0.95rem;
    word-break: break-word;
  }

  .lane-meta {
    display: grid;
    grid-template-columns: max-content 1fr;
    gap: 3px 10px;
    margin: 0;
    font-size: 0.76rem;
  }
  .lane-meta dt { color: var(--text-muted); }
  .lane-meta dd { margin: 0; word-break: break-word; }
  .lane-meta-row { grid-template-columns: repeat(4, max-content 1fr); }
  @media (max-width: 720px) {
    .lane-meta-row { grid-template-columns: max-content 1fr; }
  }

  .mono { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 0.72rem; }

  .arrows-gap { width: 100%; height: 46px; }
  .arrows-svg { width: 100%; height: 100%; display: block; }
  .dep-arrow { stroke: var(--arrow-color); stroke-width: 1.4; }
  .dep-arrowhead { fill: var(--arrow-color); }

  .integration-lane { border-left-width: 6px; }
  .integration-lane .lane-title { font-size: 1rem; }

  .panels {
    display: grid;
    grid-template-columns: 1fr;
    gap: 20px;
  }
  @media (min-width: 720px) {
    .panels { grid-template-columns: 1fr 1fr; }
  }

  .decisions-panel, .event-log {
    background: var(--panel-bg);
    border: 1px solid var(--border);
    border-radius: 10px;
    padding: 14px 16px;
    overflow-x: auto;
  }
  .decisions-panel h2, .event-log h2 {
    margin: 0 0 10px 0;
    font-size: 1rem;
  }

  .decision-card {
    border-top: 1px solid var(--border);
    padding: 8px 0;
  }
  .decision-card:first-of-type { border-top: none; padding-top: 0; }
  .decision-card h4 { margin: 0 0 4px 0; font-size: 0.85rem; }
  .decision-card p { margin: 0 0 4px 0; font-size: 0.8rem; color: var(--text-muted); }

  .event-log { list-style: none; }
  .event-log ul, .event-log li { margin: 0; padding: 0; }
  .log-entry {
    list-style: none;
    border-top: 1px solid var(--border);
    padding: 8px 0;
  }
  .log-entry:first-child { border-top: none; padding-top: 0; }
  .log-entry strong { display: block; font-size: 0.85rem; margin: 2px 0 4px 0; }
  .log-entry p { margin: 0; font-size: 0.8rem; color: var(--text-muted); }

  .file-tag {
    display: inline-block;
    background: var(--bg);
    border: 1px solid var(--border);
    border-radius: 4px;
    padding: 1px 6px;
    font-size: 0.68rem;
    color: var(--text-muted);
  }

  .empty-note { color: var(--text-muted); font-size: 0.82rem; margin: 0; }

  .lane-note {
    margin: 8px 0 0 0;
    font-size: 0.72rem;
    color: var(--state-blocked);
    border-top: 1px dashed var(--border);
    padding-top: 6px;
  }
</style>
<div class="board">
  <div class="coordinator-box">
    <h1>${esc(pageTitle)}</h1>
    <dl>
      <dt>Plan</dt><dd class="mono">${esc(indexInfo.planPath || 'pending')}</dd>
      <dt>Runner</dt><dd>${esc(indexInfo.runner || 'pending')}</dd>
      <dt>Coordinator</dt><dd>${esc(indexInfo.coordinator || 'pending')}</dd>
    </dl>
    ${baselinesHtml}
  </div>

  <div class="lanes-wrap">
    <div class="lanes-scroll">
      <div class="lanes-inner" style="min-width: ${Math.max(topLanes.length, 1) * 200}px;">
        <div class="lanes-row" style="grid-template-columns: repeat(${Math.max(topLanes.length, 1)}, 1fr);">
${laneColumnsHtml}
        </div>
        ${arrowsSvg}
        ${integrationHtml}
      </div>
    </div>
  </div>

  <div class="panels">
    <section class="decisions-panel">
      <h2>Decisions</h2>
      ${decisionsHtml}
    </section>
    <section class="event-log">
      <h2>Event log</h2>
      <ul>
        ${logsHtml}
      </ul>
    </section>
  </div>
</div>
`;
}

// ---------------------------------------------------------------------
// Top-level: render a run tree to HTML.
// ---------------------------------------------------------------------

function renderBoard(runTreeDir) {
  const indexPath = path.join(runTreeDir, 'INDEX.md');
  if (!fs.existsSync(indexPath)) {
    throw new Error(`INDEX.md not found in ${runTreeDir}`);
  }
  const indexContent = fs.readFileSync(indexPath, 'utf8');
  const indexInfo = parseIndexFile(indexContent);
  const laneMap = buildLaneMap(runTreeDir, indexInfo);
  const lanes = Array.from(laneMap.values()).sort((a, b) => laneNumber(a.id) - laneNumber(b.id));
  const decisions = listMarkdownEntries(path.join(runTreeDir, 'decisions'));
  const logs = listMarkdownEntries(path.join(runTreeDir, 'logs'));
  return buildHtml({ indexInfo, lanes, decisions, logs });
}

// ---------------------------------------------------------------------
// --check: render the bundled fixture and assert basic structural rules.
// ---------------------------------------------------------------------

// Required state vocabulary the fixture must exercise (a subset of
// KNOWN_STATES; excludes "deployed" since the fixture does not need every
// state, only enough to prove the color mapping and text rendering work).
const CHECK_REQUIRED_STATES = ['planned', 'running', 'landed', 'reviewed', 'merged', 'blocked'];

function runCheck(args) {
  if (args.length !== 1) {
    throw new Error('--check takes no other arguments');
  }

  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const fixtureDir = path.join(scriptDir, 'fixtures', 'lane-board-sample');
  const fixtureLanesDir = path.join(fixtureDir, 'lanes');
  const fixtureLaneFileCount = fs
    .readdirSync(fixtureLanesDir)
    .filter((f) => f.toLowerCase().endsWith('.md')).length;

  const html = renderBoard(fixtureDir);

  const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'lane-board-check-'));
  const outPath = path.join(tmpDir, 'board.html');
  fs.writeFileSync(outPath, html, 'utf8');

  const results = [];
  const record = (name, pass, detail) => {
    results.push({ name, pass, detail });
    const tag = pass ? 'PASS' : 'FAIL';
    console.log(`[${tag}] ${name}${detail ? ' - ' + detail : ''}`);
  };

  record('rendered output is non-empty', html.length > 0, `${html.length} bytes`);

  const forbiddenPatterns = [
    ['<!doctype', /<!doctype/i],
    ['<html', /<html[\s>]/i],
    ['<head', /<head[\s>]/i],
    ['<body', /<body[\s>]/i],
  ];
  for (const [label, re] of forbiddenPatterns) {
    record(`output does not contain ${label}`, !re.test(html));
  }

  const laneBlockCount = (html.match(/data-lane="/g) || []).length;
  record(
    'one rendered lane block per fixture lane file',
    laneBlockCount === fixtureLaneFileCount,
    `${laneBlockCount} block(s) rendered for ${fixtureLaneFileCount} fixture lane file(s)`
  );

  // F5: every fixture lane file must also have a matching INDEX.md
  // comment block. The comment fields are fixed order but a value (for
  // example a worktree path) can contain spaces, so this only holds if
  // the comment parser captures multi-word values instead of stopping at
  // the first run of whitespace.
  const fixtureIndexContent = fs.readFileSync(path.join(fixtureDir, 'INDEX.md'), 'utf8');
  const fixtureIndexInfo = parseIndexFile(fixtureIndexContent);
  const fixtureLaneIds = fs
    .readdirSync(fixtureLanesDir)
    .filter((f) => f.toLowerCase().endsWith('.md'))
    .map((f) => f.replace(/\.md$/i, ''));
  const commentLaneIds = fixtureIndexInfo.commentRows.map((r) => r.lane);
  const commentIdsMatch =
    commentLaneIds.length === fixtureLaneIds.length &&
    fixtureLaneIds.every((id) => commentLaneIds.includes(id));
  record(
    'every fixture lane file has a matching INDEX.md comment block',
    commentIdsMatch,
    `${commentLaneIds.length} comment block(s) parsed for ${fixtureLaneIds.length} lane file(s)`
  );

  for (const state of CHECK_REQUIRED_STATES) {
    record(`fixture exercises state "${state}"`, html.includes(`state-${state}`));
  }

  const arrowCount = (html.match(/class="dep-arrow"/g) || []).length;
  record('at least one dependency arrow rendered', arrowCount >= 1, `${arrowCount} arrow(s)`);

  record('output contains a <style> block', /<style>/i.test(html));
  record('output contains a <title> tag', /<title>/i.test(html));

  // F6: a fixture lane title carries a hostile string
  // (<script>alert(1)</script> plus an ampersand); the renderer must
  // escape it rather than emit the raw tag.
  record(
    'hostile title script tag is HTML-escaped',
    html.includes('&lt;script&gt;alert(1)&lt;/script&gt;')
  );
  record('hostile title ampersand is HTML-escaped', html.includes('&amp;'));
  record('raw <script> tag does not appear in output', !html.includes('<script>'));

  try {
    fs.rmSync(tmpDir, { recursive: true, force: true });
  } catch {
    // best effort cleanup only
  }

  const failures = results.filter((r) => !r.pass);
  if (failures.length > 0) {
    throw new Error(`${failures.length} of ${results.length} --check assertion(s) failed`);
  }

  console.log(`lane-board.mjs --check: OK (${results.length} assertions passed, rendered ${html.length} bytes)`);
}

// ---------------------------------------------------------------------
// CLI entry point
// ---------------------------------------------------------------------

function main() {
  const args = process.argv.slice(2);

  if (args[0] === '--check') {
    runCheck(args);
    return;
  }

  if (args.length !== 2) {
    console.error('Usage: lane-board.mjs <run-tree-dir> <out.html>');
    console.error('       lane-board.mjs --check');
    process.exitCode = 1;
    return;
  }

  const [runTreeDir, outPath] = args;
  const html = renderBoard(runTreeDir);
  fs.writeFileSync(outPath, html, 'utf8');
  console.log(`Lane board written to ${outPath}`);
}

try {
  main();
} catch (err) {
  console.error(String((err && err.stack) || err));
  process.exit(1);
}
