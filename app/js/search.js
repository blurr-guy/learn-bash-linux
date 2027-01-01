/* search.js — client-side search over the generated index (window.LAB_SEARCH_INDEX)
 * and the Ctrl/Cmd+K command palette. */

import { esc, icon } from './ui.js';

const KIND_LABEL = {
  lesson: 'lesson', quiz: 'quiz', command: 'command', page: 'page', capstone: 'capstone', exam: 'exam',
};

export function indexEntries() {
  return Array.isArray(window.LAB_SEARCH_INDEX) ? window.LAB_SEARCH_INDEX : [];
}

function tokenize(query) {
  return String(query || '').toLowerCase().split(/\s+/).map((t) => t.trim()).filter(Boolean);
}

export function highlightTerms(text, tokens) {
  let html = esc(text);
  for (const tok of tokens) {
    if (!tok) continue;
    const re = new RegExp(tok.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'gi');
    html = html.replace(re, (m) => `\u0001${m}\u0002`);
  }
  return html.replace(/\u0001/g, '<mark class="hit">').replace(/\u0002/g, '</mark>');
}

function makeSnippet(text, tokens, query) {
  const lower = text.toLowerCase();
  let pos = lower.indexOf(String(query || '').toLowerCase());
  if (pos < 0) {
    pos = -1;
    for (const t of tokens) {
      const p = lower.indexOf(t);
      if (p >= 0 && (pos < 0 || p < pos)) pos = p;
    }
  }
  if (pos < 0) pos = 0;
  const start = Math.max(0, pos - 70);
  const end = Math.min(text.length, pos + 190);
  return (start > 0 ? '… ' : '') + text.slice(start, end).trim() + (end < text.length ? ' …' : '');
}

export function runSearch(query, limit = 40) {
  const tokens = tokenize(query);
  if (!tokens.length) return [];
  const phrase = tokens.join(' ');
  const results = [];
  for (const entry of indexEntries()) {
    const title = String(entry.title || '');
    const heads = Array.isArray(entry.headings) ? entry.headings.join(' ') : '';
    const text = String(entry.text || '');
    const titleL = title.toLowerCase();
    const headsL = heads.toLowerCase();
    const textL = text.toLowerCase();
    const hay = `${titleL}\n${String(entry.sub || '').toLowerCase()}\n${headsL}\n${textL}`;
    if (!tokens.every((t) => hay.includes(t))) continue;
    let score = 0;
    for (const t of tokens) {
      if (titleL.includes(t)) score += 10;
      if (headsL.includes(t)) score += 5;
      score += Math.min(6, (textL.split(t).length - 1));
    }
    if (titleL.includes(phrase)) score += 12;
    if (String(entry.k) === 'command' && titleL.startsWith(tokens[0])) score += 8;
    results.push({ entry, score, snippet: makeSnippet(text || entry.sub || '', tokens, phrase) });
  }
  results.sort((a, b) => b.score - a.score || a.entry.title.localeCompare(b.entry.title));
  return results.slice(0, limit);
}

export function resultItemHtml(res, tokens) {
  const e = res.entry;
  return (
    '<li class="search-result">' +
    `<div class="sr-sub">${esc(KIND_LABEL[e.k] || e.k)} · ${esc(e.sub || '')}</div>` +
    `<a class="sr-title" href="${esc(e.href)}">${highlightTerms(e.title, tokens)}</a>` +
    `<p class="sr-snippet">${highlightTerms(res.snippet, tokens)}</p>` +
    '</li>'
  );
}

/* ------------------------------------------------------------- search page */

export function searchPage(ctx) {
  const q = ctx.query.q || '';
  const html =
    '<div class="page"><div class="wrap">' +
    '<div class="page-head"><h1>Search the lab</h1><p class="lede">One index across every lesson section, quiz question, command reference entry and guide page. Press <kbd>/</kbd> or <kbd>Ctrl</kbd>+<kbd>K</kbd> anywhere to open the quick palette.</p></div>' +
    '<form class="search-box" role="search" data-search-form>' +
    `<label class="sr-only" for="search-input">Search lessons, commands and guides</label>` +
    `<input class="input" id="search-input" name="q" type="search" value="${esc(q)}" placeholder="e.g. redirection, sort -k, trap, chmod 754" autocomplete="off" spellcheck="false">` +
    `<button class="btn btn-primary" type="submit">${icon('search')} Search</button>` +
    '</form>' +
    '<div class="search-meta" id="search-meta" aria-live="polite"></div>' +
    '<ul class="search-results" id="search-results"></ul>' +
    '<p class="search-tips">Tips: multiple words are combined (all must match) · command names rank first · results link straight to the section or exercise.</p>' +
    '</div></div>';

  const mount = (root) => {
    const form = root.querySelector('[data-search-form]');
    const input = root.querySelector('#search-input');
    const meta = root.querySelector('#search-meta');
    const list = root.querySelector('#search-results');

    const render = () => {
      const query = input.value.trim();
      const tokens = tokenize(query);
      if (!tokens.length) {
        meta.textContent = 'Type a word or command to search. Try “redirection”, “sort”, “while read” or “permission”.';
        list.innerHTML = '';
        return;
      }
      const res = runSearch(query, 40);
      meta.textContent = res.length ? `${res.length} result${res.length === 1 ? '' : 's'} for “${query}”` : `No results for “${query}”. Try a shorter or different word.`;
      list.innerHTML = res.map((r) => resultItemHtml(r, tokens)).join('');
      list.querySelectorAll('a.sr-title').forEach((a) => {
        a.addEventListener('click', () => {
          // keep the hash route in sync with ?q= so "back" returns to this search
          try {
            const url = new URL(location.href);
            url.hash = `#/search?q=${encodeURIComponent(query)}`;
            history.replaceState(null, '', url);
          } catch { /* ignore */ }
        });
      });
    };

    let timer = 0;
    input.addEventListener('input', () => {
      window.clearTimeout(timer);
      timer = window.setTimeout(render, 110);
    });
    form.addEventListener('submit', (ev) => {
      ev.preventDefault();
      render();
      input.focus();
    });
    render();
    if (new URLSearchParams((location.hash.split('?')[1] || '')).has('focus')) input.focus();
  };

  return { title: q ? `Search: ${q}` : 'Search', mode: 'SEARCH', html, mount };
}

/* ----------------------------------------------------------- quick palette */

let paletteState = null;

function paletteItems(query, manifest) {
  const items = [];
  const q = query.trim().toLowerCase();
  const pages = [
    { label: 'Home', sub: 'dashboard', href: '#/' },
    { label: 'All modules', sub: 'curriculum', href: '#/modules' },
    { label: 'Results & progress', sub: 'your scores', href: '#/results' },
    { label: 'Command reference', sub: 'every command', href: '#/reference' },
    { label: 'Cheat sheet', sub: 'printable revision', href: '#/cheatsheet' },
    { label: 'Glossary', sub: 'definitions', href: '#/glossary' },
    { label: 'Think like a shell scripter', sub: 'guide', href: '#/guide' },
    { label: 'Settings', sub: 'theme, export, reset', href: '#/settings' },
  ];
  if (manifest.capstones.length) pages.push({ label: 'Capstones', sub: 'projects', href: '#/capstones' });
  if (manifest.exams.length) pages.push({ label: 'Final exams', sub: 'A · B · C', href: '#/exams' });
  const pushStatic = (list, kind) => {
    for (const it of list) {
      const hay = `${it.label} ${it.sub || ''}`.toLowerCase();
      if (!q || q.split(/\s+/).every((t) => hay.includes(t))) items.push({ kind, label: it.label, sub: it.sub || '', href: it.href });
    }
  };
  if (!q) {
    // no query: pages first, then all modules and some extras
    pushStatic(pages.slice(0, 4), 'page');
    for (const m of manifest.modules) {
      items.push({ kind: 'module', label: `${String(m.num).padStart(2, '0')} · ${m.title}`, sub: m.part === 'A' ? 'foundations' : m.part === 'B' ? 'bash' : 'c', href: `#/module/${m.id}` });
    }
    return items.slice(0, 14);
  }
  pushStatic(pages, 'page');
  pushStatic(manifest.modules.map((m) => ({ label: `${String(m.num).padStart(2, '0')} · ${m.title}`, sub: m.tagline, href: `#/module/${m.id}` })), 'module');
  for (const exId of manifest.exerciseOrder) {
    const e = manifest.exercises[exId];
    const hay = `${e.id} ${e.title}`.toLowerCase();
    if (q.split(/\s+/).every((t) => hay.includes(t))) {
      items.push({ kind: 'exercise', label: e.title, sub: `${e.id} · ${e.difficulty}`, href: `#/module/${e.module}/practice/exercises/${e.slug}` });
    }
  }
  const results = runSearch(query, 10);
  for (const r of results) {
    const e = r.entry;
    items.push({ kind: KIND_LABEL[e.k] || 'result', label: e.title, sub: e.sub || '', href: e.href });
  }
  // de-duplicate by href + label
  const seen = new Set();
  return items.filter((it) => {
    const k = it.href + '|' + it.label;
    if (seen.has(k)) return false;
    seen.add(k);
    return true;
  }).slice(0, 22);
}

function paletteRender() {
  const st = paletteState;
  if (!st) return;
  const items = paletteItems(st.input.value, st.manifest);
  st.items = items;
  st.selected = Math.min(Math.max(0, st.selected), Math.max(0, items.length - 1));
  if (!items.length) {
    st.list.innerHTML = '<li class="palette-empty">No matches. Try fewer words or open the full search page.</li>';
    return;
  }
  st.list.innerHTML = items.map((it, i) => (
    `<li role="option" aria-selected="${i === st.selected}" data-idx="${i}">` +
    `<a href="${esc(it.href)}"${i === st.selected ? ' data-active="true"' : ''}><span class="pk">${esc(it.kind)}</span><span class="pt">${esc(it.label)}</span><span class="ps">${esc(it.sub)}</span></a></li>`
  )).join('');
  const sel = st.list.querySelector(`[data-idx="${st.selected}"]`);
  if (sel) sel.scrollIntoView({ block: 'nearest' });
  st.input.setAttribute('aria-activedescendant', `palette-opt-${st.selected}`);
}

function paletteKey(ev) {
  const st = paletteState;
  if (!st) return;
  if (ev.key === 'ArrowDown') {
    ev.preventDefault();
    st.selected = Math.min(st.items.length - 1, st.selected + 1);
    paletteRender();
  } else if (ev.key === 'ArrowUp') {
    ev.preventDefault();
    st.selected = Math.max(0, st.selected - 1);
    paletteRender();
  } else if (ev.key === 'Enter') {
    ev.preventDefault();
    const it = st.items[st.selected];
    if (it) {
      closePalette();
      location.hash = it.href;
    }
  } else if (ev.key === 'Escape') {
    ev.preventDefault();
    closePalette();
  } else if (ev.key === 'Tab') {
    ev.preventDefault();
    st.input.focus();
  }
}

export function closePalette() {
  if (!paletteState) return;
  const st = paletteState;
  paletteState = null;
  st.backdrop.remove();
  if (st.prevFocus && typeof st.prevFocus.focus === 'function') st.prevFocus.focus({ preventScroll: true });
}

export function openPalette(manifest, prefill = '') {
  if (paletteState) {
    paletteState.input.focus();
    return;
  }
  const root = document.getElementById('palette-root');
  if (!root) return;
  const backdrop = document.createElement('div');
  backdrop.className = 'palette-backdrop';
  backdrop.innerHTML =
    '<div class="palette" role="dialog" aria-modal="true" aria-label="Quick search and navigation">' +
    '<div class="palette-input-row">' + icon('search') +
    '<input id="palette-input" type="text" role="combobox" aria-expanded="true" aria-controls="palette-list" aria-autocomplete="list" placeholder="Jump to a module, lesson, command or page…" autocomplete="off" spellcheck="false">' +
    '<span class="esc">esc</span></div>' +
    '<ul class="palette-results" id="palette-list" role="listbox" aria-label="Results"></ul>' +
    '<div class="palette-foot"><span>↑↓ move</span><span>↵ open</span><span>esc close</span><span class="mono">type freely — results update live</span></div>' +
    '</div>';
  root.appendChild(backdrop);
  const input = backdrop.querySelector('#palette-input');
  const list = backdrop.querySelector('#palette-list');
  paletteState = {
    manifest, backdrop, input, list, items: [], selected: 0, prevFocus: document.activeElement,
  };
  input.value = prefill;
  input.addEventListener('input', () => {
    paletteState.selected = 0;
    paletteRender();
  });
  input.addEventListener('keydown', paletteKey);
  backdrop.addEventListener('mousedown', (ev) => {
    if (ev.target === backdrop) closePalette();
  });
  list.addEventListener('mousemove', (ev) => {
    const li = ev.target.closest('li[data-idx]');
    if (!li) return;
    const idx = Number(li.dataset.idx);
    if (idx !== paletteState.selected) {
      paletteState.selected = idx;
      paletteRender();
    }
  });
  list.addEventListener('click', (ev) => {
    if (ev.target.closest('a')) window.setTimeout(closePalette, 0);
  });
  paletteRender();
  input.focus();
  input.select();
}
