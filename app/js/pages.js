/* pages.js — home, module list, results, reference, docs, capstones, exams, settings. */

import { esc, icon, toast, asciiBar, fmtDate } from './ui.js';
import { renderMarkdown, inline } from './markdown.js';
import { highlight } from './highlight.js';
import { store } from './store.js';
import { searchPage } from './search.js';
import { getModule, getPart, crumbs, notFoundHtml, pad2 } from './common.js';

/* Support link shown in Settings — point this at your repository or sponsors page. */
const SUPPORT_URL = 'https://github.com/';

/* ----------------------------------------------------------- shared bits */

function partTitle(manifest, id) {
  const p = getPart(manifest, id);
  return p ? p.title : id;
}

/* ------------------------------------------------------- Part D summaries */

function capstoneProgress(c) {
  const st = store.capstoneState(c.slug);
  const total = (c.checklist || []).length;
  const done = new Set(st.done || []);
  const count = (c.checklist || []).filter((_item, i) => done.has(i)).length;
  const pct = total ? Math.round((count / total) * 100) : 0;
  return { count, total, pct, complete: total > 0 && count === total, completedAt: st.completedAt };
}

function examTotals(e) {
  let auto = 0;
  let written = 0;
  let count = 0;
  for (const s of e.sections || []) {
    for (const q of s.questions || []) {
      count += 1;
      const m = Number(q.marks) > 0 ? Number(q.marks) : 1;
      if (q.type === 'written') written += m;
      else auto += m;
    }
  }
  return { auto, written, total: auto + written, count };
}

function examProgress(e) {
  const st = store.examState(e.slug);
  const totals = examTotals(e);
  const total = st.total || totals.auto;
  const best = st.attempts ? st.best : 0;
  const pct = st.attempts && total ? Math.round((best / total) * 100) : 0;
  const passPercent = Number(e.passPercent) || 60;
  return {
    attempts: st.attempts || 0,
    best,
    total,
    pct,
    passPercent,
    passed: st.attempts > 0 && pct >= passPercent,
    lastAt: st.lastAt || null,
    totals,
  };
}

function capstoneCard(c, compact = false) {
  const p = capstoneProgress(c);
  const chip = p.complete
    ? '<span class="chip chip-green">complete ✓</span>'
    : p.count > 0
      ? `<span class="chip chip-amber">${p.pct}%</span>`
      : '<span class="chip">not started</span>';
  return (
    `<a class="cap-card${p.complete ? ' is-done' : ''}" href="#/capstones/${esc(c.slug)}" style="text-decoration:none;color:inherit">` +
    `<span class="cap-id">CAPSTONE ${esc(c.id || '')}${c.level ? ' · ' + esc(c.level) : ''}${c.minutes ? ' · ~' + esc(c.minutes) + ' min' : ''}</span>` +
    `<h2>${esc(c.title || c.slug)}</h2>` +
    (compact ? '' : `<p>${esc(c.summary || '')}</p>`) +
    '<div class="cap-card-meta">' +
    `<span class="chip">${(c.modules || []).length} modules</span>` +
    `<span class="chip">${(c.checklist || []).length} checklist steps</span>` +
    chip +
    '</div>' +
    '<div class="cap-card-foot">' +
    `<span>${p.count}/${p.total} steps done</span>` +
    `<span class="bar" role="progressbar" aria-label="Checklist progress for ${esc(c.title || c.slug)}" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${p.pct}"><span style="width:${p.pct}%"></span></span>` +
    `<span>${p.pct}%</span>` +
    '</div></a>'
  );
}

function examCard(e, compact = false) {
  const p = examProgress(e);
  const chip = p.passed
    ? '<span class="chip chip-green">passed ✓</span>'
    : p.attempts > 0
      ? '<span class="chip chip-amber">retake</span>'
      : '<span class="chip">not attempted</span>';
  return (
    `<a class="cap-card${p.passed ? ' is-done' : ''}" href="#/exams/${esc(e.slug)}" style="text-decoration:none;color:inherit">` +
    `<span class="cap-id">FINAL EXAM ${esc(e.id || '')}${e.minutes ? ' · ~' + esc(e.minutes) + ' min' : ''}</span>` +
    `<h2>${esc(e.title || e.slug)}</h2>` +
    (compact ? '' : `<p>${esc(e.summary || '')}</p>`) +
    '<div class="cap-card-meta">' +
    `<span class="chip">${p.totals.count} questions</span>` +
    `<span class="chip">${p.totals.auto} auto marks</span>` +
    `<span class="chip">${p.totals.written} written marks</span>` +
    chip +
    '</div>' +
    '<div class="cap-card-foot">' +
    (p.attempts
      ? `<span>best ${p.best}/${p.total} · ${p.attempts} attempt${p.attempts === 1 ? '' : 's'}</span>`
      : `<span>pass ${p.passPercent}% · no attempts yet</span>`) +
    `<span class="bar" role="progressbar" aria-label="Best score for ${esc(e.title || e.slug)}" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${p.pct}"><span style="width:${p.pct}%"></span></span>` +
    `<span>${p.pct}%</span>` +
    '</div></a>'
  );
}

function moduleCard(m) {
  const p = store.moduleProgress(m);
  const stateChips = [];
  if (p.learned) stateChips.push('<span class="chip chip-green">read ✓</span>');
  if (p.quizTaken) stateChips.push(`<span class="chip chip-blue">quiz ${p.quizBest}/${p.quizTotal}</span>`);
  if (p.exPassed > 0) stateChips.push(`<span class="chip chip-amber">ex ${p.exPassed}/${p.exTotal}</span>`);
  return (
    `<a class="mod-card" href="#/module/${esc(m.id)}" data-part="${esc(m.part)}" data-search="${esc((m.id + ' ' + m.title + ' ' + m.tagline).toLowerCase())}">` +
    `<div class="mod-card-top"><span class="dots" aria-hidden="true"><i></i><i></i><i></i></span><span class="path">~/lab/${esc(m.part)}/${esc(m.id)}</span><span class="num">${pad2(m.num)}</span></div>` +
    `<div class="mod-card-body"><h3>${esc(m.title)}</h3><p class="mod-tagline">${esc(m.tagline)}</p>` +
    `<div class="mod-card-meta"><span class="chip">${esc(m.level)}</span><span class="chip">~${esc(m.minutes)} min</span>${stateChips.join('')}</div></div>` +
    `<div class="mod-card-foot"><span>${p.pct}%</span><span class="bar bar-thin" role="progressbar" aria-label="Progress for ${esc(m.title)}" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${p.pct}"><span style="width:${p.pct}%"></span></span>${p.complete ? '<span style="color:var(--accent)">✓</span>' : ''}</div></a>`
  );
}

function partGroups(manifest, onlyParts = ['A', 'B', 'C']) {
  return onlyParts
    .map((pid) => {
      const part = getPart(manifest, pid);
      const mods = manifest.modules.filter((m) => m.part === pid);
      if (!part || !mods.length) return '';
      return (
        `<section class="part-block" data-part-group="${esc(pid)}" aria-labelledby="part-${esc(pid)}-title">` +
        `<div class="part-head"><span class="part-letter">PART ${esc(part.id)}</span><h2 id="part-${esc(pid)}-title">${esc(part.title)}</h2><span class="part-range">${esc(part.range)} · ${mods.length} module${mods.length === 1 ? '' : 's'}</span><p>${esc(part.tagline)}</p></div>` +
        `<div class="mod-grid">${mods.map(moduleCard).join('')}</div></section>`
      );
    })
    .join('');
}

/* ------------------------------------------------------------------ home */

/* Build the "Continue learning" target from the last visited learning page.
 * Old saved state only has { moduleId, at }, so fall back to the module overview. */
function resumeInfo(manifest) {
  const last = store.state.last;
  if (!last || typeof last !== 'object') return null;
  const at = last.at || null;
  if (last.moduleId) {
    const mod = getModule(manifest, last.moduleId);
    if (mod) {
      const p = store.moduleProgress(mod);
      const kind = last.kind || 'module';
      return {
        kind,
        route: typeof last.route === 'string' ? last.route : `#/module/${mod.id}`,
        kicker: 'Last stopped here',
        title: `${pad2(mod.num)} · ${mod.title}`,
        detail: last.label || 'Module overview',
        meta: `${p.sectionsRead}/${p.sectionsTotal} sections read · ${p.exPassed}/${p.exTotal} exercises passed`,
        pct: p.pct,
        at,
        cta: 'Continue learning',
      };
    }
  }
  if (last.kind === 'capstone' && last.slug) {
    const c = (manifest.capstones || []).find((x) => x.slug === last.slug);
    if (c) {
      const cp = capstoneProgress(c);
      return {
        kind: 'capstone',
        route: last.route || `#/capstones/${c.slug}`,
        kicker: 'Last stopped here',
        title: `Capstone ${c.id} · ${c.title}`,
        detail: last.label || 'Capstone project',
        meta: `${cp.count}/${cp.total} checklist steps done`,
        pct: cp.pct,
        at,
        cta: 'Continue project',
      };
    }
  }
  if (last.kind === 'exam' && last.slug) {
    const e = (manifest.exams || []).find((x) => x.slug === last.slug);
    if (e) {
      const ep = examProgress(e);
      return {
        kind: 'exam',
        route: last.route || `#/exams/${e.slug}`,
        kicker: 'Last stopped here',
        title: `Final exam ${e.id} · ${e.title}`,
        detail: last.label || 'Final exam',
        meta: ep.attempts
          ? `Best ${ep.best}/${ep.total} · ${ep.attempts} attempt${ep.attempts === 1 ? '' : 's'}`
          : `Pass mark ${ep.passPercent}% · not attempted yet`,
        pct: ep.pct,
        at,
        cta: 'Continue exam',
      };
    }
  }
  if (typeof last.route === 'string' && last.route.startsWith('#/')) {
    return {
      kind: last.kind || 'visit',
      route: last.route,
      kicker: 'Last stopped here',
      title: last.title || 'Continue where you left off',
      detail: last.label || '',
      meta: '',
      pct: null,
      at,
      cta: 'Continue learning',
    };
  }
  return null;
}

function startHere(manifest) {
  const mod = manifest.modules[0];
  if (!mod) return null;
  const p = store.moduleProgress(mod);
  return {
    kind: 'start',
    route: `#/module/${mod.id}`,
    kicker: 'Start here',
    title: `${pad2(mod.num)} · ${mod.title}`,
    detail: mod.tagline || '',
    meta: `${p.sectionsTotal} sections · ${p.exTotal} exercises · ${mod.quiz.count} quiz questions`,
    pct: p.pct,
    at: null,
    cta: 'Start learning',
  };
}

function continueSection(resume) {
  if (!resume) return '';
  const hasPct = typeof resume.pct === 'number';
  const progressLabel = resume.kind === 'capstone' ? 'Project progress' : resume.kind === 'exam' ? 'Best score' : 'Module progress';
  return (
    '<section class="section-gap continue-section" aria-labelledby="continue-title">' +
    '<div class="section-head"><div><span class="section-kicker">Pick up where you left off</span><h2 id="continue-title">Continue learning</h2></div>' +
    '<a class="btn btn-sm btn-ghost" href="#/modules">Browse all modules ' + icon('arrowRight') + '</a></div>' +
    '<div class="resume-card">' +
    '<div class="resume-body">' +
    `<span class="resume-kicker">${esc(resume.kicker)}</span>` +
    `<h3>${esc(resume.title)}</h3>` +
    (resume.detail ? `<p class="resume-detail">${esc(resume.detail)}</p>` : '') +
    (resume.at ? `<div class="resume-tags"><span class="chip">last active ${esc(fmtDate(resume.at))}</span></div>` : '') +
    '</div>' +
    '<div class="resume-side">' +
    (hasPct
      ? '<div class="resume-progress">' +
        `<div class="resume-progress-top"><span>${esc(progressLabel)}</span><span class="mono">${resume.pct}%</span></div>` +
        `<div class="bar" role="progressbar" aria-label="${esc(progressLabel)}" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${resume.pct}"><span style="width:${resume.pct}%"></span></div>` +
        (resume.meta ? `<span class="resume-progress-meta">${esc(resume.meta)}</span>` : '') +
        '</div>'
      : (resume.meta ? `<span class="resume-progress-meta">${esc(resume.meta)}</span>` : '')) +
    `<a class="btn btn-primary btn-lg" href="${esc(resume.route)}">${esc(resume.cta)} ${icon('arrowRight')}</a>` +
    '</div>' +
    '</div></section>'
  );
}

export function homePage(_ctx, manifest) {
  const o = store.overall(manifest);
  const st = manifest.stats;
  const resume = resumeInfo(manifest) || startHere(manifest);
  const ctaLabel = !resume ? 'Browse modules' : resume.kind === 'start' ? 'Start learning' : `Continue: ${resume.title}`;
  const ctaHref = resume ? resume.route : '#/modules';

  const showcaseMods = manifest.modules.slice(0, 4).map((m) => m.id);
  const firstEx = manifest.exerciseOrder[0] || null;

  const tools = manifest.extras
    .map((ex) => (
      `<a class="card card-pad" href="#${esc(ex.route)}" style="text-decoration:none;color:inherit">` +
      `<h3 class="card-title" style="color:var(--accent)">${esc(ex.title)} ${icon('arrowRight')}</h3>` +
      `<p class="dim" style="margin:0;font-size:.9rem">${esc(ex.summary)}</p></a>`
    ))
    .join('');

  const html =
    '<div class="page"><div class="wrap">' +
    '<section class="hero">' +
    '<div><div class="hero-eyebrow">Unix &amp; Bash Lab · offline edition</div>' +
    `<h1>Learn the shell by <span class="hl">living in it.</span></h1>` +
    '<p class="lede">From your first <code class="mono">pwd</code> to safe scripts that crunch logs, JSON and networks — read a short lesson, prove it in a quiz, then make a real Bash checker print <strong>PASS</strong>. Everything runs offline, right in your browser.</p>' +
    `<div class="hero-cta"><a class="btn btn-primary btn-lg" href="${esc(ctaHref)}">${esc(ctaLabel)} ${icon('arrowRight')}</a><a class="btn btn-lg" href="#/modules">Browse modules</a></div>` +
    `<div class="hero-facts"><span>${st.modules} module${st.modules === 1 ? '' : 's'}</span><span>${st.exercises} exercises</span><span>${st.quizQuestions} quiz questions</span><span>${st.referenceCommands} commands indexed</span><span>no accounts, no internet</span></div></div>` +
    '<div class="term hero-term" aria-hidden="true"><div class="term-bar"><span class="term-dots"><i></i><i></i><i></i></span><span class="term-title">student@unix-lab: ~/lab</span></div>' +
    '<div class="term-body">' +
    '<span class="u">student@unix-lab</span>:<span class="p">~/lab</span>$ <span class="cmd">./start.sh</span><br><span class="ok">Serving http://127.0.0.1:8000/app/ — open in your browser.</span><br>' +
    '<span class="u">student@unix-lab</span>:<span class="p">~/lab</span>$ <span class="cmd">ls modules/</span><br>' +
    `<span class="out">${esc(showcaseMods.join('  '))}${manifest.modules.length > showcaseMods.length ? '  …' : ''}</span><br>` +
    '<span class="u">student@unix-lab</span>:<span class="p">~/lab</span>$ <span class="cmd">man ./lab</span><br>' +
    '<span class="out">Read a lesson. Take the quiz. Write the script. Run the checker.</span><br>' +
    (firstEx
      ? `<span class="u">student@unix-lab</span>:<span class="p">~/lab</span>$ <span class="cmd">./check ${esc(firstEx)}</span><br><span class="ok">PASS  ${esc(firstEx)}  (checks passed)</span><br>`
      : '') +
    '<span class="u">student@unix-lab</span>:<span class="p">~/lab</span>$ <span class="cursor"></span>' +
    '</div></div>' +
    '</section>' +

    continueSection(resume) +

    '<section class="section-gap" aria-labelledby="dash-title">' +
    '<div class="section-head"><div><span class="section-kicker">Your dashboard</span><h2 id="dash-title">Progress at a glance</h2></div><a class="btn btn-sm btn-ghost" href="#/results">Full results ' + icon('arrowRight') + '</a></div>' +
    '<div class="dash-grid">' +
    `<div class="stat is-accent"><span class="stat-label">Overall</span><span class="stat-value">${o.pct}<small>%</small></span><span class="stat-sub mono" aria-hidden="true">${esc(asciiBar(o.pct, 10))}</span></div>` +
    `<div class="stat"><span class="stat-label">Modules complete</span><span class="stat-value">${o.completed}<small>/ ${o.totalModules}</small></span><span class="stat-sub">${o.learned} lesson${o.learned === 1 ? '' : 's'} marked read</span></div>` +
    `<div class="stat"><span class="stat-label">Quizzes taken</span><span class="stat-value">${o.quizzesTaken}<small>/ ${o.totalModules}</small></span><span class="stat-sub">best score is kept per module</span></div>` +
    `<div class="stat"><span class="stat-label">Exercises passed</span><span class="stat-value">${o.exercisesPassed}<small>/ ${o.totalExercises}</small></span><span class="stat-sub">graded by Bash checkers</span></div>` +
    '</div>' +
    '</section>' +

    '<section class="section-gap" aria-labelledby="how-title">' +
    '<div class="section-head"><div><span class="section-kicker">The loop</span><h2 id="how-title">How the lab works</h2></div></div>' +
    '<div class="steps">' +
    '<div class="step"><span class="step-num">STEP 01 · READ</span><h3>Why first, then how</h3><p>Read a section at your own pace. Every lesson starts with the problem before the syntax, shows runnable examples with their expected output, and ends with the mistakes everyone makes and a cheat sheet. Opening a section marks it as read, and every code block has a copy button.</p></div>' +
    '<div class="step"><span class="step-num">STEP 02 · PRACTISE</span><h3>Quiz, then exercises</h3><p>Take the module quiz with instant explanations, then open the exercises from Easy to Challenge. Each exercise gives you three progressive hints and a reference solution behind a toggle — but you can try as many times as you like before looking.</p></div>' +
    '<div class="step"><span class="step-num">STEP 03 · CHECK</span><h3>Make the checker say PASS</h3><p>Write your script in the editor on the exercise page and press <strong>Run checker</strong>. A real Bash checker runs it in a fresh scratch directory against pristine fixtures, shows every check that passed or failed, and marks the exercise as passed only when all checks succeed. Prefer a terminal? <code>./check &lt;module&gt;/&lt;exercise&gt;</code> does the same.</p></div>' +
    '</div></section>' +

    (manifest.modules.length ? '' : '<section class="section-gap"><div class="empty-state"><h2>No modules published yet</h2><p>Run <code>bash scripts/build-manifest.sh</code> after adding lessons under <code>content/</code>.</p></div></section>') +

    '<section class="section-gap" aria-labelledby="tools-title">' +
    '<div class="section-head"><div><span class="section-kicker">Always available</span><h2 id="tools-title">Reference &amp; guides</h2></div></div>' +
    `<div class="mod-grid">${tools}</div>` +
    '</section>' +
    '</div></div>';

  return { title: 'Home', mode: 'NORMAL', html };
}

/* --------------------------------------------------------------- modules */

export function modulesPage(_ctx, manifest) {
  const parts = ['A', 'B', 'C'].filter((pid) => manifest.modules.some((m) => m.part === pid));
  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Modules' }]) +
    '<div class="page-head"><h1>Modules</h1><p class="lede">' + manifest.modules.length + (manifest.modules.length === 1 ? ' module' : ' modules') + ' in three parts. Part A builds Unix fluency, Part B turns it into robust Bash scripts, Part C covers the C toolchain. Each module is a lesson, a quiz and a set of checked exercises.</p></div>' +
    '<div class="filter-bar"><div class="search-wrap"><label class="sr-only" for="module-filter">Filter modules</label><input class="input" id="module-filter" type="search" placeholder="Filter by title, id or keyword…" autocomplete="off"></div>' +
    '<div class="filter-chips" role="group" aria-label="Filter by part">' +
    `<button type="button" class="filter-chip" data-part-filter="all" aria-pressed="true">All (${manifest.modules.length})</button>` +
    parts.map((pid) => `<button type="button" class="filter-chip" data-part-filter="${esc(pid)}" aria-pressed="false">Part ${esc(pid)} (${manifest.modules.filter((m) => m.part === pid).length})</button>`).join('') +
    '</div></div>' +
    '<p class="ref-count" id="module-filter-count" aria-live="polite"></p>' +
    partGroups(manifest) +
    '<div class="empty-state hidden" id="module-filter-empty"><h2>No modules match that filter</h2><p>Try a different word or switch back to “All”.</p></div>' +
    '</div></div>';

  const mount = (root) => {
    const input = root.querySelector('#module-filter');
    const chips = Array.from(root.querySelectorAll('[data-part-filter]'));
    const count = root.querySelector('#module-filter-count');
    const empty = root.querySelector('#module-filter-empty');
    let part = 'all';
    const apply = () => {
      const q = input.value.trim().toLowerCase();
      const tokens = q.split(/\s+/).filter(Boolean);
      let shown = 0;
      root.querySelectorAll('.mod-card').forEach((card) => {
        const okPart = part === 'all' || card.dataset.part === part;
        const okText = tokens.every((t) => card.dataset.search.includes(t));
        const show = okPart && okText;
        card.classList.toggle('hidden', !show);
        if (show) shown += 1;
      });
      root.querySelectorAll('[data-part-group]').forEach((group) => {
        const any = Array.from(group.querySelectorAll('.mod-card')).some((c) => !c.classList.contains('hidden'));
        group.classList.toggle('hidden', !any);
      });
      count.textContent = `${shown} module${shown === 1 ? '' : 's'} shown${q ? ` for “${input.value.trim()}”` : ''}`;
      empty.classList.toggle('hidden', shown > 0);
    };
    input.addEventListener('input', apply);
    chips.forEach((chip) => {
      chip.addEventListener('click', () => {
        part = chip.dataset.partFilter;
        chips.forEach((c) => c.setAttribute('aria-pressed', String(c === chip)));
        apply();
      });
    });
    apply();
  };

  return { title: 'Modules', mode: 'MODULES', html, mount };
}

/* --------------------------------------------------------------- results */

export function resultsPage(_ctx, manifest) {
  const o = store.overall(manifest);
  const rows = manifest.modules.map((m) => {
    const p = store.moduleProgress(m);
    return (
      '<tr>' +
      `<td><div class="r-mod"><a href="#/module/${esc(m.id)}">${pad2(m.num)} · ${esc(m.title)}</a><span>${esc(m.id)}</span></div></td>` +
      `<td class="mono">${p.learned ? '<span style="color:var(--accent)">✓ read</span>' : `${p.sectionsRead}/${p.sectionsTotal}`}</td>` +
      `<td class="mono">${p.quizTaken ? `${p.quizBest}/${p.quizTotal}` : '<span class="muted">—</span>'}</td>` +
      `<td class="mono">${p.exPassed}/${p.exTotal}</td>` +
      `<td class="r-bar-cell"><div class="r-bar-wrap"><span class="bar"><span style="width:${p.pct}%"></span></span><span class="r-pct">${p.pct}%</span></div></td>` +
      `<td>${p.complete ? '<span class="chip chip-green">complete ✓</span>' : `<a class="btn btn-sm" href="#/module/${esc(m.id)}">Open</a>`}</td>` +
      '</tr>'
    );
  }).join('');

  const capRows = manifest.capstones.map((c) => {
    const p = capstoneProgress(c);
    return (
      `<a class="partd-row${p.complete ? ' is-done' : ''}" href="#/capstones/${esc(c.slug)}">` +
      `<span class="partd-name">Capstone ${esc(c.id || '')} · ${esc(c.title || c.slug)}</span>` +
      `<span class="bar" role="progressbar" aria-label="Checklist progress for ${esc(c.title || c.slug)}" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${p.pct}"><span style="width:${p.pct}%"></span></span>` +
      `<span class="partd-num">${p.count}/${p.total} steps</span>` +
      (p.complete ? '<span class="chip chip-green">complete ✓</span>' : `<span class="chip">${p.pct}%</span>`) +
      '</a>'
    );
  }).join('');
  const examRows = manifest.exams.map((e) => {
    const p = examProgress(e);
    const chip = p.passed
      ? '<span class="chip chip-green">passed ✓</span>'
      : p.attempts > 0
        ? '<span class="chip chip-amber">retake</span>'
        : '<span class="chip">not attempted</span>';
    return (
      `<a class="partd-row${p.passed ? ' is-done' : ''}" href="#/exams/${esc(e.slug)}">` +
      `<span class="partd-name">Exam ${esc(e.id || '')} · ${esc(e.title || e.slug)}</span>` +
      `<span class="bar" role="progressbar" aria-label="Best score for ${esc(e.title || e.slug)}" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${p.pct}"><span style="width:${p.pct}%"></span></span>` +
      `<span class="partd-num">${p.attempts ? `best ${p.best}/${p.total} · ${p.attempts} attempt${p.attempts === 1 ? '' : 's'}` : '—'}</span>` +
      chip +
      '</a>'
    );
  }).join('');
  const partDBlock = manifest.capstones.length || manifest.exams.length
    ? '<section class="partd-summary" aria-labelledby="partd-summary-title">' +
      '<div class="section-head"><div><span class="section-kicker">Part D</span><h2 id="partd-summary-title">Capstones &amp; final exams</h2></div></div>' +
      '<div class="partd-cols">' +
      `<div><h3 class="card-title" style="font-size:.92rem;margin-bottom:.45rem">Capstone checklists</h3><div class="partd-list">${capRows || '<p class="muted">No capstones published yet.</p>'}</div></div>` +
      `<div><h3 class="card-title" style="font-size:.92rem;margin-bottom:.45rem">Final exam best scores</h3><div class="partd-list">${examRows || '<p class="muted">No final exams published yet.</p>'}</div></div>` +
      '</div></section>'
    : '';

  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Results' }]) +
    '<div class="page-head"><h1>Results</h1><p class="lede">Everything is stored in this browser only (localStorage). Export a JSON backup before switching machines or clearing site data; import it to continue where you left off.</p></div>' +
    (!store.storageAvailable ? '<div class="callout callout-warning" role="note"><div class="callout-head"><span class="callout-tag">WARNING</span></div><div class="callout-body"><p>This browser is blocking localStorage, so progress will not survive a page reload. Check privacy settings or try a normal (non-private) window.</p></div></div>' : '') +
    '<div class="results-grid">' +
    `<div class="stat is-accent"><span class="stat-label">Overall</span><span class="stat-value">${o.pct}<small>%</small></span><span class="stat-sub mono">${esc(asciiBar(o.pct, 10))}</span></div>` +
    `<div class="stat"><span class="stat-label">Modules complete</span><span class="stat-value">${o.completed}<small>/ ${o.totalModules}</small></span><span class="stat-sub">read + quiz + all exercises</span></div>` +
    `<div class="stat"><span class="stat-label">Exercises passed</span><span class="stat-value">${o.exercisesPassed}<small>/ ${o.totalExercises}</small></span><span class="stat-sub">across every module</span></div>` +
    `<div class="stat"><span class="stat-label">Quizzes taken</span><span class="stat-value">${o.quizzesTaken}<small>/ ${o.totalModules}</small></span><span class="stat-sub">best scores kept</span></div>` +
    '</div>' +
    '<div class="btn-row" style="margin-bottom:.7rem">' +
    `<button type="button" class="btn" data-act="sync">${icon('sync')} Sync terminal results</button>` +
    `<button type="button" class="btn" data-act="export">${icon('download')} Export progress</button>` +
    `<button type="button" class="btn" data-act="import">${icon('upload')} Import progress</button>` +
    `<input type="file" id="import-file" accept="application/json,.json" class="hidden">` +
    `<button type="button" class="btn btn-danger" data-act="reset">${icon('reset')} Reset all progress</button>` +
    '</div>' +
    '<div class="table-wrap" style="margin-top:1rem"><table class="data results-table"><thead><tr><th>Module</th><th>Lesson</th><th>Quiz</th><th>Exercises</th><th>Progress</th><th></th></tr></thead><tbody>' +
    (rows || '<tr><td colspan="6" class="muted">No modules published yet.</td></tr>') +
    '</tbody></table></div>' +
    partDBlock +
    '<p class="muted mono" style="font-size:.76rem;margin-top:.8rem">Last activity: ' + esc(store.state.last ? fmtDate(store.state.last.at) : 'none yet') + '</p>' +
    '</div></div>';

  const mount = (root) => {
    root.querySelector('[data-act="sync"]').addEventListener('click', async (ev) => {
      ev.currentTarget.disabled = true;
      await store.syncTerminal({ silent: false });
    });
    root.querySelector('[data-act="export"]').addEventListener('click', () => {
      const blob = new Blob([store.exportJSON()], { type: 'application/json' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = 'unix-bash-lab-progress.json';
      document.body.appendChild(a);
      a.click();
      a.remove();
      window.setTimeout(() => URL.revokeObjectURL(url), 1000);
      toast('Progress exported as unix-bash-lab-progress.json');
    });
    const fileInput = root.querySelector('#import-file');
    root.querySelector('[data-act="import"]').addEventListener('click', () => fileInput.click());
    fileInput.addEventListener('change', async () => {
      const file = fileInput.files && fileInput.files[0];
      if (!file) return;
      try {
        const text = await file.text();
        const res = store.importJSON(text);
        if (!res.ok) {
          toast(res.error, 'error');
          fileInput.value = '';
          return;
        }
        toast('Progress imported.');
        window.setTimeout(() => location.reload(), 350);
      } catch {
        toast('Could not read that file.', 'error');
      }
    });
    root.querySelector('[data-act="reset"]').addEventListener('click', () => {
      const ok = window.confirm('Reset ALL progress (lessons read, quiz scores and marked exercises)? This cannot be undone unless you exported a backup first.');
      if (!ok) return;
      store.reset();
      toast('Progress reset.');
      window.setTimeout(() => { location.hash = '#/'; location.reload(); }, 300);
    });
  };

  return { title: 'Results', mode: 'RESULTS', html, mount };
}

/* ------------------------------------------------------------- reference */

export async function referencePage(ctx) {
  let data;
  try {
    const res = await fetch('../reference/commands.json', { cache: 'no-store' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    data = await res.json();
  } catch (err) {
    return { title: 'Command Reference', mode: 'REFERENCE', html: `<div class="page"><div class="wrap"><div class="empty-state"><h2>Reference could not be loaded</h2><p>${esc(err.message)}</p></div></div></div>` };
  }
  const commands = (data.commands || []).slice().sort((a, b) => a.name.localeCompare(b.name));
  const cats = data.categories || [];
  const target = (ctx.query.cmd || '').toLowerCase();

  const cards = commands.map((c) => {
    const isTarget = target && c.name.toLowerCase() === target;
    return (
      `<article class="ref-card${isTarget ? ' is-target' : ''}" data-cat="${esc(c.category)}" data-search="${esc((c.name + ' ' + c.summary + ' ' + c.synopsis + ' ' + c.example + ' ' + c.category).toLowerCase())}" id="cmd-${esc(c.name.replace(/[^a-z0-9]+/gi, '-'))}">` +
      `<div class="ref-card-head"><code>${esc(c.name)}</code><span class="chip">${esc(c.category)}</span></div>` +
      `<div class="ref-synopsis">${esc(c.synopsis)}</div>` +
      `<p>${inline(c.summary)}</p>` +
      `<div class="ref-ex"><code>${esc(c.example)}</code><button type="button" class="copy-btn" data-copy-cmd="${esc(c.example)}">copy</button></div>` +
      `<div class="ref-card-foot"><a href="#/module/${esc(c.module)}">→ Module ${esc(c.module.slice(0, 2))}</a></div>` +
      '</article>'
    );
  }).join('');

  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Command Reference' }]) +
    '<div class="page-head"><h1>Command Reference</h1><p class="lede">Every command taught in the lab, with its synopsis, a one-line description, an example and a link to the module that teaches it. Filter by category or type to narrow the list.</p></div>' +
    `<div class="ref-toolbar"><div class="search-wrap"><label class="sr-only" for="ref-filter">Filter commands</label><input class="input" id="ref-filter" type="search" value="${esc(ctx.query.cmd || '')}" placeholder="Filter commands, e.g. sort, chmod, pipe…" autocomplete="off"></div>` +
    `<div class="filter-chips" role="group" aria-label="Filter by category"><button type="button" class="filter-chip" data-cat-filter="all" aria-pressed="true">All (${commands.length})</button>` +
    cats.map((c) => `<button type="button" class="filter-chip" data-cat-filter="${esc(c)}" aria-pressed="false">${esc(c)}</button>`).join('') +
    '</div></div>' +
    '<p class="ref-count" id="ref-count" aria-live="polite"></p>' +
    `<div class="ref-grid" id="ref-grid">${cards}</div>` +
    '<div class="empty-state hidden" id="ref-empty"><h2>No commands match</h2><p>Try a shorter word, or clear the category filter.</p></div>' +
    '</div></div>';

  const mount = (root) => {
    const input = root.querySelector('#ref-filter');
    const chips = Array.from(root.querySelectorAll('[data-cat-filter]'));
    const count = root.querySelector('#ref-count');
    const empty = root.querySelector('#ref-empty');
    let cat = 'all';
    const apply = () => {
      const q = input.value.trim().toLowerCase();
      const tokens = q.split(/\s+/).filter(Boolean);
      let shown = 0;
      root.querySelectorAll('.ref-card').forEach((card) => {
        const show = (cat === 'all' || card.dataset.cat === cat) && tokens.every((t) => card.dataset.search.includes(t));
        card.classList.toggle('hidden', !show);
        if (show) shown += 1;
      });
      count.textContent = `${shown} command${shown === 1 ? '' : 's'} shown`;
      empty.classList.toggle('hidden', shown > 0);
    };
    input.addEventListener('input', apply);
    chips.forEach((chip) => {
      chip.addEventListener('click', () => {
        cat = chip.dataset.catFilter;
        chips.forEach((c) => c.setAttribute('aria-pressed', String(c === chip)));
        apply();
      });
    });
    root.querySelectorAll('[data-copy-cmd]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        const { copyText } = await import('./ui.js');
        const ok = await copyText(btn.dataset.copyCmd);
        toast(ok ? `Copied: ${btn.dataset.copyCmd}` : 'Clipboard unavailable — select the command and copy it manually.', ok ? 'info' : 'warn');
      });
    });
    apply();
    if (target) {
      const el = root.querySelector('.ref-card.is-target');
      if (el) window.setTimeout(() => el.scrollIntoView({ block: 'center' }), 60);
    }
  };

  return { title: 'Command Reference', mode: 'REFERENCE', html, mount };
}

/* ------------------------------------------------------------ doc pages */

export async function docPage(extraId, manifest) {
  const extra = manifest.extras.find((e) => e.id === extraId);
  if (!extra) return { title: 'Not found', mode: 'NORMAL', html: notFoundHtml(extraId) };
  let md;
  try {
    const res = await fetch(`../${extra.file}`, { cache: 'no-store' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    md = await res.text();
  } catch (err) {
    return { title: extra.title, mode: 'DOC', html: `<div class="page"><div class="wrap"><div class="empty-state"><h2>Page could not be loaded</h2><p>${esc(err.message)}</p></div></div></div>` };
  }
  const { html: body, headings } = renderMarkdown(md);
  const toc = headings.filter((h) => h.level === 2 || h.level === 3);
  const isCheat = extra.id === 'cheatsheet';

  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: extra.title }]) +
    '<div class="doc-layout">' +
    '<article class="doc-article">' +
    `<header class="doc-head"><h1>${esc(extra.title)}</h1><p>${esc(extra.summary)}</p></header>` +
    (isCheat ? `<div class="btn-row" style="margin-bottom:1rem"><button type="button" class="btn btn-sm" data-print>Print this cheat sheet</button></div>` : '') +
    `<div class="prose" id="doc-body">${body}</div>` +
    '</article>' +
    `<aside class="lesson-toc" aria-label="On this page">${toc.length ? `<div class="side-title">On this page</div><ul>${toc.map((h) => `<li><a href="#${esc(h.id)}" data-toc="${esc(h.id)}" class="${h.level === 3 ? 'is-sub' : ''}">${esc(h.text)}</a></li>`).join('')}</ul>` : ''}</aside>` +
    '</div></div></div>';

  const mount = (root) => {
    root.querySelectorAll('[data-toc]').forEach((a) => {
      a.addEventListener('click', (ev) => {
        ev.preventDefault();
        const target = document.getElementById(a.dataset.toc);
        if (target) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
      });
    });
    const printBtn = root.querySelector('[data-print]');
    if (printBtn) printBtn.addEventListener('click', () => window.print());
  };
  return { title: extra.title, mode: 'DOC', html, mount };
}

/* ------------------------------------------------- capstones and exams */

export function capstonesPage(_ctx, manifest) {
  const items = manifest.capstones;
  if (!items.length) {
    return {
      title: 'Capstones', mode: 'CAPSTONES',
      html: '<div class="page"><div class="wrap">' + crumbs([{ label: 'Home', href: '#/' }, { label: 'Capstones' }]) +
        '<div class="page-head"><h1>Capstones</h1><p class="lede">Open-ended projects with rubrics, built after all modules are published.</p></div>' +
        '<div class="empty-state"><div class="mono" style="color:var(--accent);font-size:.8rem;margin-bottom:.4rem">[ capstones: not published yet ]</div><h2>Nothing to show here yet</h2><p>The seven capstone briefs, starter folders and rubrics arrive with the final batch of the build. In the meantime, keep working through the modules.</p><a class="btn btn-primary" href="#/modules">Browse modules</a></div>' +
        '</div></div>',
    };
  }
  const cards = items.map((c) => capstoneCard(c)).join('');
  const done = items.filter((c) => capstoneProgress(c).complete).length;
  return {
    title: 'Capstones', mode: 'CAPSTONES',
    html: '<div class="page"><div class="wrap">' + crumbs([{ label: 'Home', href: '#/' }, { label: 'Capstones' }]) +
      '<div class="page-head"><h1>Capstones</h1><p class="lede">Seven projects that prove you can build it without a worksheet. Each has a full brief, a starter folder, a weighted rubric and a self-check list saved in this browser.</p></div>' +
      `<p class="ref-count">${items.length} capstone${items.length === 1 ? '' : 's'} · ${done} complete${done === 1 ? '' : 'd'} · tick checklist steps on each brief to track progress.</p>` +
      `<div class="cap-grid">${cards}</div></div></div>`,
  };
}

export function examsPage(_ctx, manifest) {
  const items = manifest.exams;
  if (!items.length) {
    return {
      title: 'Final Exams', mode: 'EXAMS',
      html: '<div class="page"><div class="wrap">' + crumbs([{ label: 'Home', href: '#/' }, { label: 'Final exams' }]) +
        '<div class="page-head"><h1>Final exams</h1><p class="lede">Exam A covers Unix Foundations, Exam B covers Bash Scripting, Exam C covers the C Environment.</p></div>' +
        '<div class="empty-state"><div class="mono" style="color:var(--accent);font-size:.8rem;margin-bottom:.4rem">[ exams: not published yet ]</div><h2>Nothing to show here yet</h2><p>The three final exams are published with the final batch of the build. In the meantime, keep working through the modules.</p><a class="btn btn-primary" href="#/modules">Browse modules</a></div>' +
        '</div></div>',
    };
  }
  const cards = items.map((e) => examCard(e)).join('');
  return {
    title: 'Final Exams', mode: 'EXAMS',
    html: '<div class="page"><div class="wrap">' + crumbs([{ label: 'Home', href: '#/' }, { label: 'Final exams' }]) +
      '<div class="page-head"><h1>Final exams</h1><p class="lede">Three final exams that check what you can build. Objective sections are graded instantly; written answers are self-marked from model answers and marking points. Your best auto-graded score is stored in this browser.</p></div>' +
      `<div class="cap-grid">${cards}</div></div></div>`,
  };
}

/* -------------------------------------------------------------- settings */

export function settingsPage(_ctx, manifest) {
  const theme = store.theme;
  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Settings' }]) +
    '<div class="page-head"><h1>Settings</h1><p class="lede">Appearance, progress backups, keyboard shortcuts, support and a few facts about this lab.</p></div>' +
    '<div class="settings-grid">' +
    '<section class="card settings-card"><h2>Appearance</h2><p>Dark is a warm bash terminal; light is a warm sand palette. The choice is saved in this browser.</p>' +
    '<div class="radio-row" role="radiogroup" aria-label="Colour theme">' +
    `<label class="radio-pill"><input type="radio" name="theme" value="dark"${theme === 'dark' ? ' checked' : ''}> dark · terminal</label>` +
    `<label class="radio-pill"><input type="radio" name="theme" value="light"${theme === 'light' ? ' checked' : ''}> light · sand</label>` +
    '</div></section>' +

    '<section class="card settings-card"><h2>Progress</h2><p>Your progress lives in this browser\'s localStorage. Export it to a JSON file for a backup, or import it on another machine.</p>' +
    '<div class="btn-row"><button type="button" class="btn btn-sm" data-act="export">' + icon('download') + ' Export</button>' +
    '<button type="button" class="btn btn-sm" data-act="import">' + icon('upload') + ' Import</button>' +
    '<button type="button" class="btn btn-sm btn-danger" data-act="reset">' + icon('reset') + ' Reset</button>' +
    '<input type="file" id="settings-import-file" accept="application/json,.json" class="hidden"></div></section>' +

    '<section class="card settings-card"><h2>Exercise results</h2><p>Exercises are graded right in the page — open one and press <strong>Run checker</strong>. If you prefer the terminal, <code class="mono">./check</code> still writes PASS results to <code class="mono">workspace/.lab-results.json</code>; sync that file here.</p>' +
    '<div class="btn-row"><button type="button" class="btn btn-sm" data-act="sync">' + icon('sync') + ' Sync terminal results</button></div></section>' +

    '<section class="card settings-card settings-support"><h2>Support this project</h2><p>Unix &amp; Bash Lab is free, offline and ad-free. If it helps you learn, please support us on GitHub — star the project, share it with a friend, or open an issue with ideas and fixes.</p>' +
    '<div class="btn-row"><a class="btn btn-primary btn-sm" href="' + SUPPORT_URL + '" target="_blank" rel="noopener noreferrer">' + icon('external') + ' Support us on GitHub</a></div></section>' +

    '<section class="card settings-card"><h2>Keyboard shortcuts</h2>' +
    '<table class="kbd-table"><tbody>' +
    '<tr><td>Open quick search</td><td><kbd>Ctrl</kbd>+<kbd>K</kbd> or <kbd>/</kbd></td></tr>' +
    '<tr><td>Toggle theme</td><td><kbd>t</kbd></td></tr>' +
    '<tr><td>Go home</td><td><kbd>g</kbd> then <kbd>h</kbd></td></tr>' +
    '<tr><td>Go to modules</td><td><kbd>g</kbd> then <kbd>m</kbd></td></tr>' +
    '<tr><td>Go to results</td><td><kbd>g</kbd> then <kbd>r</kbd></td></tr>' +
    '<tr><td>Go to settings</td><td><kbd>g</kbd> then <kbd>s</kbd></td></tr>' +
    '<tr><td>Skip to content</td><td><kbd>Tab</kbd> from the top</td></tr>' +
    '</tbody></table></section>' +

    '<section class="card settings-card"><h2>About this lab</h2>' +
    `<p class="mono" style="font-size:.8rem">${esc(manifest.site.title)} v${esc(manifest.site.version)} · offline · no telemetry · no CDN</p>` +
    `<p>${manifest.stats.modules} module${manifest.stats.modules === 1 ? '' : 's'} · ${manifest.stats.sections} lesson sections · ${manifest.stats.quizQuestions} quiz questions · ${manifest.stats.exercises} exercises · ${manifest.stats.referenceCommands} reference commands.</p>` +
    '<p>An offline, self-contained lab covering Unix, Bash scripting and the C environment. Source Markdown lives in <code class="mono">content/</code>; run <code class="mono">./tests/run-all.sh</code> to verify the lab itself.</p></section>' +
    '</div></div></div>';

  const mount = (root) => {
    root.querySelectorAll('input[name="theme"]').forEach((radio) => {
      radio.addEventListener('change', () => {
        if (radio.checked) store.setTheme(radio.value);
      });
    });
    root.querySelector('[data-act="export"]').addEventListener('click', () => {
      const blob = new Blob([store.exportJSON()], { type: 'application/json' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      a.download = 'unix-bash-lab-progress.json';
      document.body.appendChild(a);
      a.click();
      a.remove();
      window.setTimeout(() => URL.revokeObjectURL(url), 1000);
      toast('Progress exported.');
    });
    const fileInput = root.querySelector('#settings-import-file');
    root.querySelector('[data-act="import"]').addEventListener('click', () => fileInput.click());
    fileInput.addEventListener('change', async () => {
      const file = fileInput.files && fileInput.files[0];
      if (!file) return;
      try {
        const res = store.importJSON(await file.text());
        if (!res.ok) { toast(res.error, 'error'); fileInput.value = ''; return; }
        toast('Progress imported.');
        window.setTimeout(() => location.reload(), 350);
      } catch {
        toast('Could not read that file.', 'error');
      }
    });
    root.querySelector('[data-act="reset"]').addEventListener('click', () => {
      if (!window.confirm('Reset ALL progress? Export a backup first if you are unsure.')) return;
      store.reset();
      toast('Progress reset.');
      window.setTimeout(() => { location.hash = '#/'; location.reload(); }, 300);
    });
    root.querySelector('[data-act="sync"]').addEventListener('click', async (ev) => {
      ev.currentTarget.disabled = true;
      await store.syncTerminal({ silent: false });
      ev.currentTarget.disabled = false;
    });
  };

  return { title: 'Settings', mode: 'SETTINGS', html, mount };
}

export { searchPage, highlight, partTitle };
