/* main.js — hash router, chrome (nav, theme, status bar, shortcuts) and boot. */

import { store, applyTheme } from './store.js';
import { $$, esc, toast, announce, copyText, asciiBar } from './ui.js';
import { lookupCopy, resetCopyRegistry } from './markdown.js';
import { openPalette, closePalette, searchPage } from './search.js';
import {
  homePage, modulesPage, resultsPage, referencePage, docPage,
  capstonesPage, examsPage, settingsPage,
} from './pages.js';
import { moduleOverviewPage, learnPage, practicePage } from './module.js';
import { capstoneDetailPage, examDetailPage } from './partd.js';
import { getModule, notFoundHtml, pad2 } from './common.js';

const manifest = window.LAB_MANIFEST;

/* ------------------------------------------------------------ route table */

function parseHash() {
  const raw = location.hash.replace(/^#/, '') || '/';
  const qIdx = raw.indexOf('?');
  const pathPart = qIdx >= 0 ? raw.slice(0, qIdx) : raw;
  const queryPart = qIdx >= 0 ? raw.slice(qIdx + 1) : '';
  const parts = pathPart.split('/').filter(Boolean);
  const query = {};
  new URLSearchParams(queryPart).forEach((value, key) => { query[key] = value; });
  return { path: '/' + parts.join('/'), parts, query };
}

async function resolvePage(ctx) {
  const [head, second, third] = ctx.parts;
  if (!head) return homePage(ctx, manifest);
  switch (head) {
    case 'modules':
      if (ctx.parts.length === 1) return modulesPage(ctx, manifest);
      break;
    case 'module':
      if (second && third === undefined) return moduleOverviewPage(ctx, manifest);
      if (second && third === 'learn') return learnPage(ctx, manifest);
      if (second && third === 'practice') {
        // Normalise /practice and unknown tabs to a canonical URL.
        if (ctx.parts.length === 2) return { redirect: `/module/${second}/practice/quiz` };
        if (ctx.parts[3] !== 'quiz' && ctx.parts[3] !== 'exercises') {
          return { redirect: `/module/${second}/practice/quiz` };
        }
        if (ctx.parts[3] === 'exercises' && ctx.parts.length > 5) {
          return { redirect: `/module/${second}/practice/exercises/${ctx.parts[4]}` };
        }
        return practicePage(ctx, manifest);
      }
      break;
    case 'results':
      if (ctx.parts.length === 1) return resultsPage(ctx, manifest);
      break;
    case 'reference':
      if (ctx.parts.length === 1) return referencePage(ctx, manifest);
      break;
    case 'cheatsheet':
      if (ctx.parts.length === 1) return docPage('cheatsheet', manifest);
      break;
    case 'glossary':
      if (ctx.parts.length === 1) return docPage('glossary', manifest);
      break;
    case 'guide':
      if (ctx.parts.length === 1) return docPage('guide', manifest);
      break;
    case 'capstones':
      if (ctx.parts.length === 1) return capstonesPage(ctx, manifest);
      if (ctx.parts.length === 2) return capstoneDetailPage(ctx, manifest);
      break;
    case 'exams':
      if (ctx.parts.length === 1) return examsPage(ctx, manifest);
      if (ctx.parts.length === 2) return examDetailPage(ctx, manifest);
      break;
    case 'settings':
      if (ctx.parts.length === 1) return settingsPage(ctx, manifest);
      break;
    case 'search':
      if (ctx.parts.length === 1) return searchPage(ctx, manifest);
      break;
    default:
      break;
  }
  return { title: 'Not found', mode: 'NORMAL', html: notFoundHtml(ctx.parts.join('/')) };
}

/* Describe the current page when it is a learning destination, so Home can
 * resume the exact lesson / exercise / quiz / capstone / exam later. */
function learningVisit(ctx) {
  const [head, second, third, fourth, fifth] = ctx.parts;
  const route = '#' + ctx.path;
  if (head === 'module' && second) {
    const mod = getModule(manifest, second);
    if (!mod) return null;
    if (third === 'learn' && fourth) {
      const idx = mod.sections.findIndex((s) => s.id === fourth);
      if (idx < 0) return null;
      const sec = mod.sections[idx];
      return { moduleId: mod.id, route, kind: 'lesson', label: `Section ${pad2(idx + 1)} · ${sec.title}` };
    }
    if (third === 'practice' && fourth === 'quiz') {
      return { moduleId: mod.id, route, kind: 'quiz', label: 'Practice quiz' };
    }
    if (third === 'practice' && fourth === 'exercises') {
      if (fifth) {
        const ex = manifest.exercises ? manifest.exercises[`${mod.id}/${fifth}`] : null;
        return {
          moduleId: mod.id, route, kind: 'exercise',
          label: ex ? `Exercise ${pad2(ex.num)} · ${ex.title}` : `Exercise ${fifth}`,
        };
      }
      return { moduleId: mod.id, route, kind: 'exercises', label: 'Exercises' };
    }
    return { moduleId: mod.id, route, kind: 'module', label: 'Module overview' };
  }
  if (head === 'capstones' && second) {
    const c = (manifest.capstones || []).find((x) => x.slug === second);
    if (!c) return null;
    return { route, kind: 'capstone', slug: c.slug, title: `Capstone ${c.id} · ${c.title}`, label: 'Capstone project' };
  }
  if (head === 'exams' && second) {
    const e = (manifest.exams || []).find((x) => x.slug === second);
    if (!e) return null;
    return { route, kind: 'exam', slug: e.slug, title: `Final exam ${e.id} · ${e.title}`, label: 'Final exam' };
  }
  return null;
}

/* ------------------------------------------------------------- status bar */

let currentModuleLabel = '';

function statusLabel(ctx) {
  const [head, second] = ctx.parts;
  if (head === 'module' && second) {
    const mod = getModule(manifest, second);
    if (mod) return `${pad2(mod.num)} · ${mod.title}`;
  }
  if (head === 'modules') return 'modules';
  if (head === 'results') return 'results';
  if (head === 'reference') return 'command reference';
  if (head === 'cheatsheet') return 'cheat sheet';
  if (head === 'glossary') return 'glossary';
  if (head === 'guide') return 'thinking like a shell scripter';
  if (head === 'capstones') {
    const c = second ? (manifest.capstones || []).find((it) => it.slug === second) : null;
    return c ? `capstone ${c.id} · ${c.title}` : 'capstones';
  }
  if (head === 'exams') {
    const e = second ? (manifest.exams || []).find((it) => it.slug === second) : null;
    return e ? `final exam ${e.id} · ${e.title}` : 'final exams';
  }
  if (head === 'settings') return 'settings';
  if (head === 'search') return 'search';
  return manifest.site.shortTitle;
}

function updateStatus(mode, label) {
  const modeEl = document.getElementById('status-mode');
  if (modeEl && mode) modeEl.textContent = mode;
  if (label !== undefined) currentModuleLabel = label;
  const modEl = document.getElementById('status-module');
  if (modEl) modEl.textContent = currentModuleLabel || manifest.site.shortTitle;
  updateProgress();
}

function updateProgress() {
  const progEl = document.getElementById('status-progress');
  if (!progEl || !manifest) return;
  const o = store.overall(manifest);
  progEl.textContent = asciiBar(o.pct, 10);
}

function setActiveNav(path) {
  $$('#mainnav a').forEach((a) => {
    const route = a.dataset.route || '';
    let active = false;
    if (route === '/') active = path === '/';
    else if (route === '/modules') active = path === '/modules' || path.startsWith('/module/');
    else active = path === route || path.startsWith(route + '/');
    if (active) a.setAttribute('aria-current', 'page');
    else a.removeAttribute('aria-current');
  });
}

/* --------------------------------------------------------------- rendering */

const view = document.getElementById('view');
let renderSeq = 0;

function errorPage(err) {
  return {
    title: 'Something went wrong',
    mode: 'ERROR',
    html:
      '<div class="page"><div class="wrap"><div class="empty-state" style="margin-top:2rem">' +
      '<h2>This page failed to render</h2>' +
      `<p class="mono" style="color:var(--red);font-size:.82rem">${esc(err && err.message ? err.message : String(err))}</p>` +
      '<p>Your progress is safe. Try reloading, or go back home.</p>' +
      '<div class="btn-row" style="justify-content:center"><a class="btn btn-primary" href="#/">Go home</a><a class="btn" href="#/modules">Browse modules</a></div>' +
      '</div></div></div>',
  };
}

async function render({ focus = true } = {}) {
  const token = ++renderSeq;
  const ctx = parseHash();
  /* Clear before rendering: page builders register copy sources while producing HTML. */
  resetCopyRegistry();
  let res;
  try {
    res = await resolvePage(ctx);
    // A page handler may return a promise of a redirect object.
    if (res && res.redirect) {
      const target = '#' + res.redirect;
      if (location.hash !== target) {
        history.replaceState(null, '', target);
      }
      const again = parseHash();
      res = await resolvePage(again);
      ctx.parts = again.parts;
      ctx.path = again.path;
      ctx.query = again.query;
    }
  } catch (err) {
    console.error('Unix & Bash Lab: page failed to render', err);
    res = errorPage(err);
  }
  if (token !== renderSeq) return; // a newer navigation won

  // Close a disclosure's pending state cleanly by replacing the view wholesale.
  view.innerHTML = res.html || '';
  document.title = res.title ? `${res.title} · ${manifest.site.title}` : manifest.site.title;
  updateStatus(res.mode || 'NORMAL', statusLabel(ctx));
  setActiveNav(ctx.path === '/' ? '/' : ctx.path);

  if (typeof res.mount === 'function') {
    try {
      await Promise.resolve(res.mount(view));
    } catch (err) {
      console.error('Unix & Bash Lab: mount failed', err);
      toast('Part of this page failed to initialise. Try reloading.', 'error');
    }
  }
  if (token !== renderSeq) return;

  const visit = learningVisit(ctx);
  if (visit) store.recordVisit(visit);

  if (focus) {
    const main = document.getElementById('main');
    if (main) main.focus({ preventScroll: true });
    window.scrollTo({ top: 0, left: 0, behavior: 'auto' });
    announce(`${res.title || 'Page'} loaded.`);
  }
}

/* --------------------------------------------------- delegated copy buttons */

document.addEventListener('click', async (ev) => {
  const btn = ev.target.closest('[data-copy-id]');
  if (!btn) return;
  const text = lookupCopy(btn.dataset.copyId);
  if (!text) return;
  const ok = await copyText(text);
  const original = btn.dataset.label || btn.textContent;
  btn.dataset.label = original;
  if (ok) {
    btn.textContent = 'copied ✓';
    btn.classList.add('copied');
    window.setTimeout(() => {
      if (btn.isConnected) {
        btn.textContent = original;
        btn.classList.remove('copied');
      }
    }, 1400);
  } else {
    toast('Clipboard is unavailable — select the text and copy it manually.', 'warn');
  }
});

/* --------------------------------------------------------------- chrome */

function initChrome() {
  // Conditional nav entries (capstones and exams only appear when published).
  const nav = document.getElementById('mainnav');
  if (nav) {
    if (Array.isArray(manifest.capstones) && manifest.capstones.length) {
      const a = document.createElement('a');
      a.href = '#/capstones';
      a.dataset.route = '/capstones';
      a.textContent = 'Capstones';
      nav.appendChild(a);
    }
    if (Array.isArray(manifest.exams) && manifest.exams.length) {
      const a = document.createElement('a');
      a.href = '#/exams';
      a.dataset.route = '/exams';
      a.textContent = 'Exams';
      nav.appendChild(a);
    }
  }

  applyTheme(store.theme);

  const themeBtn = document.getElementById('theme-btn');
  if (themeBtn) themeBtn.addEventListener('click', () => store.toggleTheme());
  const statusTheme = document.getElementById('status-theme-btn');
  if (statusTheme) statusTheme.addEventListener('click', () => store.toggleTheme());

  const openSearch = () => openPalette(manifest);
  const searchBtn = document.getElementById('search-btn');
  if (searchBtn) searchBtn.addEventListener('click', openSearch);
  const statusSearch = document.getElementById('status-search-btn');
  if (statusSearch) statusSearch.addEventListener('click', openSearch);

  const skip = document.getElementById('skip-link');
  if (skip) {
    skip.addEventListener('click', () => {
      const main = document.getElementById('main');
      if (main) main.focus({ preventScroll: false });
    });
  }

  document.addEventListener('keydown', (ev) => {
    const target = ev.target;
    const tag = target && target.tagName ? target.tagName.toLowerCase() : '';
    const typing = tag === 'input' || tag === 'textarea' || tag === 'select' || (target && target.isContentEditable);

    if ((ev.ctrlKey || ev.metaKey) && !ev.altKey && ev.key.toLowerCase() === 'k') {
      ev.preventDefault();
      openPalette(manifest);
      return;
    }
    if (typing || ev.ctrlKey || ev.metaKey || ev.altKey) return;

    if (ev.key === '/') {
      ev.preventDefault();
      openPalette(manifest);
      return;
    }
    if (ev.key === 't') {
      store.toggleTheme();
      return;
    }
    if (ev.key === 'g' && !gPending) {
      gPending = window.setTimeout(() => { gPending = 0; }, 1200);
      return;
    }
    if (gPending) {
      window.clearTimeout(gPending);
      gPending = 0;
      const dest = { h: '#/', m: '#/modules', r: '#/results', s: '#/settings' }[ev.key];
      if (dest) {
        ev.preventDefault();
        if (location.hash === dest) render();
        else location.hash = dest;
      }
    }
  });

  // Keep the status bar in sync with progress changes (quiz finished, exercise marked...).
  store.addEventListener('change', () => {
    updateProgress();
    applyTheme(store.theme);
  });
}

let gPending = 0;

/* ------------------------------------------------------------------ boot */

function boot() {
  if (!manifest) {
    view.innerHTML =
      '<div class="page"><div class="wrap"><div class="empty-state" style="margin-top:2rem">' +
      '<h2>The lab manifest is missing</h2>' +
      '<p><code>app/manifest.js</code> has not been generated yet. From the lab folder run <code>bash scripts/build-manifest.sh</code>, then reload this page.</p>' +
      '</div></div></div>';
    return;
  }
  initChrome();
  updateProgress();
  updateStatus('NORMAL', manifest.site.shortTitle);
  window.addEventListener('hashchange', () => render());
  render();
}

boot();
