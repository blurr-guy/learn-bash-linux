/* markdown.js — a small, self-written Markdown renderer for the lab.
 *
 * Supported: headings, paragraphs (soft-wrapped lines are joined), lists (nested), tables,
 * blockquotes, horizontal rules, fenced code blocks (highlighted, with copy button),
 * inline code/bold/italic/strikethrough/links, and ::: callout containers.
 * Raw HTML is escaped — lessons cannot inject markup.
 */

import { esc } from './ui.js';
import { highlight, highlightTranscript, langLabel, transcriptCommands } from './highlight.js';

/* Copy text registry: code blocks get an id; the delegated copy handler looks the
 * original text up here (keeps HTML small and avoids attribute-escaping issues). */
let copySeq = 0;
const copyRegistry = new Map();
export function resetCopyRegistry() {
  copyRegistry.clear();
  /* Keep copySeq monotonic so overlapping async renders cannot collide on ids. */
}
export function lookupCopy(id) {
  return copyRegistry.get(id) ?? '';
}
function registerCopy(text) {
  copySeq += 1;
  const id = `copy-${copySeq}`;
  copyRegistry.set(id, text);
  return id;
}

const CALLOUT_TAGS = {
  why: 'WHY THIS MATTERS',
  note: 'NOTE',
  tip: 'TIP',
  warning: 'WARNING',
  mistake: 'COMMON MISTAKE',
  tryit: 'TRY IT',
  exam: 'EXAM TIP',
  gnu: 'GNU vs BSD',
  checkpoint: 'CHECKPOINT',
  story: 'BACKGROUND',
};

const TRANSCRIPT_ONLY = new Set(['transcript', 'terminal', 'session']);

function stripInline(text) {
  return String(text)
    .replace(/`([^`]+)`/g, '$1')
    .replace(/\*\*([^*]+)\*\*/g, '$1')
    .replace(/\*([^*]+)\*/g, '$1')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/~~([^~]+)~~/g, '$1');
}

function slugify(text) {
  const base = stripInline(text)
    .toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, '-')
    .replace(/^-+|-+$/g, '');
  return base || 'section';
}

/* Inline formatting. Code spans are protected with placeholders while the rest is escaped. */
export function inline(text) {
  const codes = [];
  let s = String(text ?? '').replace(/`([^`\n]+)`/g, (_m, code) => {
    codes.push(code);
    return `\u0000${codes.length - 1}\u0000`;
  });
  s = esc(s);
  s = s.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (m, label, url) => {
    const u = url.replace(/&amp;/g, '&');
    if (/^(https?:|mailto:)/i.test(u)) return `<a href="${esc(u)}" target="_blank" rel="noopener noreferrer">${label}</a>`;
    if (u.startsWith('#/')) return `<a href="${esc(u)}">${label}</a>`;
    return label;
  });
  s = s.replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>');
  s = s.replace(/(^|[\s(])\*([^*\n]+)\*(?=[\s).,;:!?]|$)/g, '$1<em>$2</em>');
  s = s.replace(/~~([^~\n]+)~~/g, '<del>$1</del>');
  s = s.replace(/\u0000(\d+)\u0000/g, (_m, n) => `<code>${esc(codes[Number(n)])}</code>`);
  return s;
}

function codeBlock(code, lang) {
  const l = String(lang || 'plain').toLowerCase();
  const isTranscript = TRANSCRIPT_ONLY.has(l);
  const body = isTranscript ? highlightTranscript(code) : highlight(code, l);
  const copySource = isTranscript ? transcriptCommands(code) : code;
  let copyLabel = 'copy';
  if (isTranscript) copyLabel = 'copy commands';
  else if (l === 'bash' || l === 'sh' || l === 'shell') copyLabel = 'copy';
  /* A transcript with no `$ ` command lines (e.g. a bare prompt) has nothing to copy. */
  const hasCopy = copySource.trim().length > 0;
  const copyId = hasCopy ? registerCopy(copySource) : '';
  const copyBtn = hasCopy
    ? `<button type="button" class="copy-btn" data-copy-id="${copyId}" aria-label="${esc(copyLabel)} this block">${esc(copyLabel)}</button>`
    : '';
  return (
    `<div class="codeblock" data-lang="${esc(l)}">` +
    `<div class="codeblock-bar"><span class="codeblock-lang">${esc(langLabel(l))}</span>${copyBtn}</div>` +
    `<pre tabindex="0"><code>${body}</code></pre></div>`
  );
}

function splitRow(line) {
  let row = line.trim();
  if (row.startsWith('|')) row = row.slice(1);
  if (row.endsWith('|') && !row.endsWith('\\|')) row = row.slice(0, -1);
  // Split on unescaped pipes that are outside `code spans`; "\|" becomes a literal pipe.
  const cells = [];
  let cur = '';
  let inCode = false;
  for (let i = 0; i < row.length; i += 1) {
    const ch = row[i];
    if (ch === '\\' && row[i + 1] === '|') {
      cur += '|';
      i += 1;
      continue;
    }
    if (ch === '`') inCode = !inCode;
    if (ch === '|' && !inCode) {
      cells.push(cur.trim());
      cur = '';
      continue;
    }
    cur += ch;
  }
  cells.push(cur.trim());
  return cells;
}

function isTableDelimiter(line) {
  return /^\s*\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)+\|?\s*$/.test(line || '');
}

const LIST_RE = /^(\s*)([-*+]|\d+[.)])\s+(.*)$/;
const FENCE_RE = /^```(.*)$/;
const CONTAINER_RE = /^:::\s*([a-zA-Z][\w-]*)(?:\s+(.*))?$/;
const HEADING_RE = /^(#{1,6})\s+(.*?)\s*#*\s*$/;

function startsBlock(lines, i) {
  const line = lines[i];
  if (line === undefined) return true;
  if (line.trim() === '') return true;
  if (FENCE_RE.test(line)) return true;
  if (CONTAINER_RE.test(line)) return true;
  if (HEADING_RE.test(line)) return true;
  if (/^\s*(-{3,}|\*{3,}|_{3,})\s*$/.test(line)) return true;
  if (/^\s*>/.test(line)) return true;
  if (LIST_RE.test(line)) return true;
  if (line.includes('|') && isTableDelimiter(lines[i + 1])) return true;
  return false;
}

function parseList(lines, start, ctx) {
  const first = lines[start].match(LIST_RE);
  const baseIndent = first[1].length;
  const ordered = /\d/.test(first[2]);
  let i = start;
  let html = ordered ? '<ol>' : '<ul>';
  while (i < lines.length) {
    const m = lines[i].match(LIST_RE);
    if (!m || m[1].length !== baseIndent || /\d/.test(m[2]) !== ordered) break;
    let text = m[3];
    i += 1;
    const nested = [];
    while (i < lines.length) {
      const line = lines[i];
      if (line.trim() === '') {
        const next = lines[i + 1];
        if (next !== undefined && /^\s+/.test(next)) {
          nested.push('');
          i += 1;
          continue;
        }
        break;
      }
      const nm = line.match(LIST_RE);
      const indent = line.match(/^\s*/)[0].length;
      if (nm && nm[1].length === baseIndent) break;
      if (!nm && indent <= baseIndent) break;
      if (indent > baseIndent) {
        nested.push(line.slice(Math.min(indent, baseIndent + 2)));
        i += 1;
        continue;
      }
      // lazy continuation of the item's text
      text += ' ' + line.trim();
      i += 1;
    }
    let nestedHtml = '';
    if (nested.some((l) => l.trim() !== '')) nestedHtml = parseBlocks(nested, ctx);
    html += `<li>${inline(text)}${nestedHtml}</li>`;
  }
  html += ordered ? '</ol>' : '</ul>';
  return { html, next: i };
}

function parseBlocks(lines, ctx) {
  let out = '';
  let i = 0;
  while (i < lines.length) {
    const line = lines[i];

    if (line.trim() === '') {
      i += 1;
      continue;
    }

    // ---- fenced code block ----
    const fence = line.match(FENCE_RE);
    if (fence) {
      const info = fence[1].trim().split(/\s+/)[0] || 'plain';
      const body = [];
      i += 1;
      while (i < lines.length && !/^```\s*$/.test(lines[i])) {
        body.push(lines[i]);
        i += 1;
      }
      if (i < lines.length) i += 1; // closing fence
      out += codeBlock(body.join('\n'), info);
      continue;
    }

    // ---- callout container ----
    const cont = line.match(CONTAINER_RE);
    if (cont) {
      const type = cont[1].toLowerCase();
      const rawTitle = cont[2] ? cont[2].trim() : '';
      // Authored titles are conventionally written as :::tip "Short title"; strip the wrapping quotes.
      const title = rawTitle.replace(/^"([\s\S]*)"$/, '$1').replace(/^'([\s\S]*)'$/, '$1');
      const inner = [];
      i += 1;
      while (i < lines.length && !/^:::\s*$/.test(lines[i])) {
        inner.push(lines[i]);
        i += 1;
      }
      if (i < lines.length) i += 1; // closing :::
      const body = parseBlocks(inner, ctx);
      const tag = CALLOUT_TAGS[type] || type.toUpperCase();
      out +=
        `<aside class="callout callout-${esc(type)}" role="note">` +
        `<div class="callout-head"><span class="callout-tag">${esc(tag)}</span>` +
        (title ? `<span class="callout-title">${inline(title)}</span>` : '') +
        `</div><div class="callout-body">${body}</div></aside>`;
      continue;
    }

    // ---- heading ----
    const head = line.match(HEADING_RE);
    if (head) {
      const level = Math.min(6, Math.max(2, head[1].length));
      const text = head[2];
      const slugBase = slugify(text);
      ctx.slugCounts[slugBase] = (ctx.slugCounts[slugBase] || 0) + 1;
      const id = ctx.slugCounts[slugBase] > 1 ? `${slugBase}-${ctx.slugCounts[slugBase]}` : slugBase;
      ctx.headings.push({ level, text: stripInline(text), id });
      out += `<h${level} id="${esc(id)}">${inline(text)}<span class="anchor" aria-hidden="true">#</span></h${level}>`;
      i += 1;
      continue;
    }

    // ---- horizontal rule ----
    if (/^\s*(-{3,}|\*{3,}|_{3,})\s*$/.test(line)) {
      out += '<hr>';
      i += 1;
      continue;
    }

    // ---- blockquote ----
    if (/^\s*>/.test(line)) {
      const inner = [];
      while (i < lines.length && /^\s*>/.test(lines[i])) {
        inner.push(lines[i].replace(/^\s*>\s?/, ''));
        i += 1;
      }
      out += `<blockquote>${parseBlocks(inner, ctx)}</blockquote>`;
      continue;
    }

    // ---- table ----
    if (line.includes('|') && isTableDelimiter(lines[i + 1])) {
      const header = splitRow(line);
      const aligns = splitRow(lines[i + 1]).map((c) => {
        if (/^:.*:$/.test(c)) return 'center';
        if (/:$/.test(c)) return 'right';
        return 'left';
      });
      i += 2;
      let bodyHtml = '';
      while (i < lines.length && lines[i].includes('|') && lines[i].trim() !== '') {
        const cells = splitRow(lines[i]);
        bodyHtml += '<tr>' + header.map((_h, idx) => `<td style="text-align:${aligns[idx] || 'left'}">${inline(cells[idx] ?? '')}</td>`).join('') + '</tr>';
        i += 1;
      }
      out +=
        '<div class="table-wrap"><table><thead><tr>' +
        header.map((h, idx) => `<th style="text-align:${aligns[idx] || 'left'}">${inline(h)}</th>`).join('') +
        `</tr></thead><tbody>${bodyHtml}</tbody></table></div>`;
      continue;
    }

    // ---- list ----
    if (LIST_RE.test(line)) {
      const res = parseList(lines, i, ctx);
      out += res.html;
      i = res.next;
      continue;
    }

    // ---- paragraph ----
    const para = [];
    while (i < lines.length && lines[i].trim() !== '' && !(para.length > 0 && startsBlock(lines, i))) {
      para.push(lines[i].trim());
      i += 1;
    }
    // Source lines are soft-wrapped prose: join them with a space so inline
    // formatting (bold, code, links) may span line breaks like standard Markdown.
    out += `<p>${inline(para.join(' '))}</p>`;
  }
  return out;
}

export function renderMarkdown(src, _opts = {}) {
  const lines = String(src ?? '')
    .replace(/\r\n?/g, '\n')
    .replace(/<!--[\s\S]*?-->/g, '')
    .split('\n');
  const ctx = { headings: [], slugCounts: {} };
  const html = parseBlocks(lines, ctx);
  return { html, headings: ctx.headings };
}

/* Strip Markdown to plain text (for search snippets, meta descriptions). */
export function stripMarkdown(src) {
  return String(src ?? '')
    .replace(/```[\s\S]*?```/g, ' ')
    .replace(/<!--[\s\S]*?-->/g, ' ')
    .replace(/^:::\s*.*$/gm, ' ')
    .replace(/!\[([^\]]*)\]\([^)]*\)/g, '$1')
    .replace(/\[([^\]]+)\]\([^)]*\)/g, '$1')
    .replace(/[`*_>#|]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}
