/* partd.js — Part D: capstone detail pages (brief + rubric + persistent checklist)
 * and final exam detail pages (sections, objective auto-grading, written model answers). */

import { esc, icon, toast, copyText } from './ui.js';
import { renderMarkdown, inline } from './markdown.js';
import { highlight } from './highlight.js';
import { store } from './store.js';
import { crumbs, getModule, pad2 } from './common.js';

const LETTERS = 'ABCDEFGH';

/* ====================================================================== capstones */

function moduleLinks(manifest, ids) {
  const mods = (ids || []).map((id) => getModule(manifest, id)).filter(Boolean);
  if (!mods.length) return '<p class="muted">No linked modules.</p>';
  return (
    '<ul class="cap-module-list">' +
    mods.map((m) => (
      `<li><a class="cap-module" href="#/module/${esc(m.id)}"><span class="mono cap-module-num">${pad2(m.num)}</span><span>${esc(m.title)}</span><span class="muted mono">${esc(m.part)}</span></a></li>`
    )).join('') +
    '</ul>'
  );
}

function checklistHtml(c, state) {
  const done = new Set(state.done || []);
  const total = (c.checklist || []).length;
  const count = (c.checklist || []).filter((_it, i) => done.has(i)).length;
  const pct = total ? Math.round((count / total) * 100) : 0;
  const items = (c.checklist || []).map((item, i) => (
    `<li><label class="check-item${done.has(i) ? ' is-done' : ''}">` +
    `<input type="checkbox" data-cap-step="${i}"${done.has(i) ? ' checked' : ''}>` +
    `<span class="check-box" aria-hidden="true"></span>` +
    `<span class="check-text">${inline(item)}</span></label></li>`
  )).join('');
  return (
    `<div class="cap-check" data-cap-check>${items}</div>` +
    `<div class="cap-progress" aria-live="polite">` +
    `<span class="cap-progress-label" data-cap-count>${count} / ${total} steps done</span>` +
    `<span class="bar" role="progressbar" aria-label="Capstone checklist progress" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${pct}"><span data-cap-bar style="width:${pct}%"></span></span>` +
    `<span class="chip${count === total && total > 0 ? ' chip-green' : ''}" data-cap-complete>${count === total && total > 0 ? 'complete ✓' : `${pct}%`}</span>` +
    '</div>'
  );
}

function capstoneSidebar(c, manifest) {
  const files = (c.starter || []).map((f) => `<li><code>${esc(f)}</code></li>`).join('');
  const copyCmd = `mkdir -p workspace/capstones/${c.slug} && cp -R ${c.dir}/starter/. workspace/capstones/${c.slug}/`;
  const deliverables = (c.deliverables || []).map((d) => `<li>${inline(d)}</li>`).join('');
  return (
    '<aside class="cap-side">' +
    '<section class="card card-pad cap-side-card"><h2>Starter folder</h2>' +
    `<ul class="cap-files">${files || '<li class="muted">No starter files.</li>'}</ul>` +
    `<div class="cap-cmd"><code>${esc(copyCmd)}</code><button type="button" class="copy-btn" data-copy-cmd="${esc(copyCmd)}">copy</button></div>` +
    `<p class="muted" style="font-size:.82rem;margin:.55rem 0 0">Copy it into your sandbox, then work only inside <code class="mono">workspace/capstones/${esc(c.slug)}/</code>.</p></section>` +
    '<section class="card card-pad cap-side-card"><h2>Deliverables</h2>' +
    `<ul class="cap-deliverables">${deliverables || '<li class="muted">See the brief.</li>'}</ul></section>` +
    '<section class="card card-pad cap-side-card"><h2>Modules used</h2>' +
    moduleLinks(manifest, c.modules) +
    '</section>' +
    '</aside>'
  );
}

function rubricHtml(c) {
  const rows = (c.rubric || []).map((r) => (
    '<tr>' +
    `<th scope="row">${inline(r.criterion)}</th>` +
    `<td class="mono rubric-weight">${esc(r.weight)}</td>` +
    `<td class="rubric-detail">${inline(r.detail)}</td>` +
    `<td class="rubric-bar-cell"><span class="bar"><span style="width:${Math.min(100, Math.max(0, Number(r.weight) || 0))}%"></span></span></td>` +
    '</tr>'
  )).join('');
  const total = (c.rubric || []).reduce((sum, r) => sum + (Number(r.weight) || 0), 0);
  return (
    '<div class="table-wrap"><table class="data rubric-table"><thead><tr><th scope="col">Criterion</th><th scope="col">Weight</th><th scope="col">What full marks look like</th><th scope="col" aria-label="Relative weight"></th></tr></thead>' +
    `<tbody>${rows}</tbody><tfoot><tr><th scope="row">Total</th><td class="mono rubric-weight">${total}</td><td colspan="2" class="muted">Weights add up to 100</td></tr></tfoot></table></div>`
  );
}

export async function capstoneDetailPage(ctx, manifest) {
  const slug = ctx.parts[1];
  const items = manifest.capstones || [];
  const c = items.find((it) => it.slug === slug);
  if (!c) {
    return {
      title: 'Capstone not found', mode: 'CAPSTONES',
      html: '<div class="page"><div class="wrap">' + crumbs([{ label: 'Home', href: '#/' }, { label: 'Capstones', href: '#/capstones' }, { label: 'Not found' }]) +
        '<div class="empty-state"><div class="mono" style="color:var(--red);font-size:.8rem;letter-spacing:.08em;margin-bottom:.4rem">bash: capstones/' + esc(slug) + ': No such file or directory</div>' +
        '<h2>That capstone does not exist</h2><p>The brief may have moved. Pick one of the seven projects instead.</p>' +
        '<div class="btn-row" style="justify-content:center"><a class="btn btn-primary" href="#/capstones">Browse capstones</a><a class="btn" href="#/modules">Browse modules</a></div></div></div></div>',
    };
  }

  let md = '';
  try {
    const res = await fetch(`../${c.dir}/${c.brief || 'brief.md'}`, { cache: 'no-store' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    md = await res.text();
  } catch (err) {
    return {
      title: `Capstone ${c.id} — ${c.title}`, mode: 'CAPSTONES',
      html: '<div class="page"><div class="wrap">' + crumbs([{ label: 'Home', href: '#/' }, { label: 'Capstones', href: '#/capstones' }, { label: `Capstone ${c.id}` }]) +
        `<div class="empty-state"><h2>Brief could not be loaded</h2><p>${esc(err.message)}. Make sure the lab is served from its repository root with <code>./start.sh</code>.</p></div></div></div>`,
    };
  }

  const { html: briefHtml } = renderMarkdown(md);
  const idx = items.findIndex((it) => it.slug === slug);
  const prev = idx > 0 ? items[idx - 1] : null;
  const next = idx >= 0 && idx < items.length - 1 ? items[idx + 1] : null;
  const state = store.capstoneState(slug);

  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Capstones', href: '#/capstones' }, { label: `Capstone ${c.id}` }]) +
    '<header class="cap-head">' +
    `<div class="cap-eyebrow"><span class="part-letter">CAPSTONE ${esc(c.id)}</span><span class="chip">${esc(c.level || 'Project')}</span><span class="chip">~${esc(c.minutes || 120)} min</span></div>` +
    `<h1>${esc(c.title)}</h1>` +
    `<p class="lede">${esc(c.summary || '')}</p>` +
    (c.scenario ? `<p class="cap-scenario">${inline(c.scenario)}</p>` : '') +
    '</header>' +
    '<div class="cap-layout">' +
    '<div class="cap-main">' +
    '<section class="card card-pad cap-brief" aria-labelledby="cap-brief-title"><div class="cap-card-head"><h2 id="cap-brief-title">Project brief</h2><span class="muted mono">' + esc(c.dir) + '/brief.md</span></div>' +
    `<div class="prose">${briefHtml}</div></section>` +
    '<section class="card card-pad cap-rubric" aria-labelledby="cap-rubric-title"><div class="cap-card-head"><h2 id="cap-rubric-title">Rubric</h2><span class="muted" style="font-size:.86rem">100 points</span></div>' +
    '<p class="dim" style="margin-top:0">Grade your own project against these criteria before you call it finished. Each row says what full marks look like.</p>' +
    rubricHtml(c) + '</section>' +
    '<nav class="prevnext" aria-label="Capstone navigation">' +
    (prev ? `<a class="prevnext-link" href="#/capstones/${esc(prev.slug)}"><span class="prevnext-dir">← Previous capstone</span><span class="prevnext-title">${esc(prev.title)}</span></a>` : '<span></span>') +
    (next ? `<a class="prevnext-link is-next" href="#/capstones/${esc(next.slug)}"><span class="prevnext-dir">Next capstone →</span><span class="prevnext-title">${esc(next.title)}</span></a>` : '<a class="prevnext-link is-next" href="#/exams"><span class="prevnext-dir">Part D →</span><span class="prevnext-title">Final exams</span></a>') +
    '</nav>' +
    '</div>' +
    '<div class="cap-aside">' +
    '<section class="card card-pad cap-side-card cap-checklist-card" aria-labelledby="cap-check-title"><div class="cap-card-head"><h2 id="cap-check-title">Self-check</h2><span class="muted mono" style="font-size:.74rem">saved in this browser</span></div>' +
    '<p class="dim" style="margin-top:0">Tick each item when your project really does it. Progress is stored with the rest of your lab progress.</p>' +
    `<div data-cap-wrap>${checklistHtml(c, state)}</div>` +
    '</section>' +
    capstoneSidebar(c, manifest) +
    '</div>' +
    '</div>' +
    '</div></div>';

  const mount = (root) => {
    const wrap = root.querySelector('[data-cap-wrap]');
    const total = (c.checklist || []).length;
    const renderCheck = () => {
      const st = store.capstoneState(slug);
      wrap.innerHTML = checklistHtml(c, st);
      bindCheck();
    };
    const bindCheck = () => {
      wrap.querySelectorAll('[data-cap-step]').forEach((box) => {
        box.addEventListener('change', () => {
          const idx2 = Number(box.dataset.capStep);
          const st = store.toggleCapstoneStep(slug, idx2, total);
          const label = box.closest('.check-item');
          if (label) label.classList.toggle('is-done', box.checked);
          const doneCount = st.done.length;
          const pct = total ? Math.round((doneCount / total) * 100) : 0;
          const countEl = wrap.querySelector('[data-cap-count]');
          const bar = wrap.querySelector('[data-cap-bar]');
          const barWrap = wrap.querySelector('[role="progressbar"]');
          const comp = wrap.querySelector('[data-cap-complete]');
          if (countEl) countEl.textContent = `${doneCount} / ${total} steps done`;
          if (bar) bar.style.width = `${pct}%`;
          if (barWrap) barWrap.setAttribute('aria-valuenow', String(pct));
          if (comp) {
            const all = total > 0 && doneCount === total;
            comp.textContent = all ? 'complete ✓' : `${pct}%`;
            comp.classList.toggle('chip-green', all);
          }
          const checklistCard = root.querySelector('.cap-checklist-card');
          if (checklistCard) checklistCard.classList.toggle('is-complete', total > 0 && doneCount === total);
          if (!box.checked) toast('Step unmarked.');
          else if (doneCount === total) toast('Capstone checklist complete — nice work!', 'info');
        });
      });
    };
    bindCheck();

    root.querySelectorAll('[data-copy-cmd]').forEach((btn) => {
      btn.addEventListener('click', async () => {
        const ok = await copyText(btn.dataset.copyCmd);
        toast(ok ? 'Starter copy command copied.' : 'Clipboard unavailable — select the command and copy it manually.', ok ? 'info' : 'warn');
      });
    });
  };

  return { title: `Capstone ${c.id} — ${c.title}`, mode: 'CAPSTONE', html, mount };
}

/* ====================================================================== exams */

function marksOf(q) {
  const n = Number(q.marks);
  return Number.isFinite(n) && n > 0 ? n : 1;
}

function examTotals(exam) {
  let auto = 0;
  let written = 0;
  let count = 0;
  for (const s of exam.sections || []) {
    for (const q of s.questions || []) {
      count += 1;
      if (q.type === 'written') written += marksOf(q);
      else auto += marksOf(q);
    }
  }
  return { auto, written, total: auto + written, count };
}

function normalizeText(value, caseSensitive) {
  let s = String(value ?? '')
    .replace(/\r/g, '')
    .split('\n')
    .map((line) => line.replace(/[ \t]+$/g, ''))
    .join('\n')
    .trim()
    .replace(/[ \t]+/g, ' ');
  if (!caseSensitive) s = s.toLowerCase();
  return s;
}

function checkObjective(q, value) {
  switch (q.type) {
    case 'mcq':
      return value !== null && value !== undefined && Number(value) === q.answer;
    case 'truefalse':
      return typeof value === 'boolean' && value === Boolean(q.answer);
    case 'multi': {
      const picked = (value || []).map(Number).sort((a, b) => a - b);
      const want = (q.answer || []).slice().sort((a, b) => a - b);
      return picked.length === want.length && picked.every((v, i) => v === want[i]);
    }
    case 'fill':
    case 'output': {
      if (value === null || value === undefined || String(value).trim() === '') return false;
      const cs = Boolean(q.caseSensitive);
      const got = normalizeText(value, cs);
      if ((q.accept || []).some((a) => normalizeText(a, cs) === got)) return true;
      if (Array.isArray(q.acceptRegex)) {
        return q.acceptRegex.some((re) => {
          try { return new RegExp(re, cs ? '' : 'i').test(String(value).trim()); } catch { return false; }
        });
      }
      return false;
    }
    default:
      return false;
  }
}

function correctText(q) {
  switch (q.type) {
    case 'mcq': return inline(q.options?.[q.answer] ?? '');
    case 'truefalse': return q.answer ? 'True' : 'False';
    case 'multi': return (q.answer || []).slice().sort((a, b) => a - b).map((i) => inline(q.options?.[i] ?? '')).join(' · ');
    case 'fill':
    case 'output': {
      const list = q.accept || [];
      if (!list.length) return '';
      const shown = list.slice(0, 4).map((a) => `<code>${esc(a)}</code>`).join(' or ');
      return shown + (list.length > 4 ? ' (and other accepted forms)' : '');
    }
    default: return '';
  }
}

function codeBlock(q) {
  if (!q.code) return '';
  const lang = q.codeLang || 'bash';
  return `<div class="codeblock"><div class="codeblock-bar"><span class="codeblock-lang">${esc(lang)}</span></div><pre tabindex="0"><code>${highlight(q.code, lang)}</code></pre></div>`;
}

function qLabel(q, n) {
  return `<span class="exam-q-num">Q${n}</span> <span class="exam-q-text">${inline(q.prompt)}</span> <span class="exam-q-marks">${marksOf(q)} mark${marksOf(q) === 1 ? '' : 's'}</span>`;
}

function objectiveHtml(q, n, name, inputId) {
  const base = `<fieldset class="exam-q" data-qid="${esc(q.id)}"><legend class="exam-q-legend">${qLabel(q, n)}</legend>${codeBlock(q)}`;
  if (q.type === 'mcq' || q.type === 'truefalse') {
    const opts = q.type === 'truefalse' ? ['True', 'False'] : (q.options || []);
    const letterKeys = q.type === 'truefalse' ? ['T', 'F'] : opts.map((_o, i) => LETTERS[i] || String(i + 1));
    return base +
      '<div class="quiz-options exam-options">' +
      opts.map((opt, i) => (
        `<label class="quiz-option"><input type="radio" name="${esc(name)}" value="${q.type === 'truefalse' ? (i === 0 ? 'true' : 'false') : i}">` +
        `<span class="opt-key">${esc(letterKeys[i])}</span><span class="opt-text">${inline(opt)}</span></label>`
      )).join('') +
      '</div><div class="exam-feedback" hidden></div></fieldset>';
  }
  if (q.type === 'multi') {
    return base +
      '<p class="exam-hint">Select all that apply.</p>' +
      '<div class="quiz-options exam-options">' +
      (q.options || []).map((opt, i) => (
        `<label class="quiz-option"><input type="checkbox" name="${esc(name)}" value="${i}">` +
        `<span class="opt-key">${esc(LETTERS[i] || String(i + 1))}</span><span class="opt-text">${inline(opt)}</span></label>`
      )).join('') +
      '</div><div class="exam-feedback" hidden></div></fieldset>';
  }
  const mono = q.type === 'output';
  return base +
    `<div class="exam-input-wrap"><label class="field-label" for="${esc(inputId)}">Your answer</label>` +
    `<input class="input${mono ? ' mono' : ''}" id="${esc(inputId)}" data-exam-input type="text" autocomplete="off" autocapitalize="off" spellcheck="false" placeholder="${esc(q.placeholder || 'Type your answer')}"></div>` +
    '<div class="exam-feedback" hidden></div></fieldset>';
}

function writtenHtml(q, n, inputId) {
  const model = renderMarkdown(q.modelAnswer || '').html;
  const points = (q.markingPoints || []).map((p) => `<li>${inline(p)}</li>`).join('');
  return (
    `<article class="exam-q exam-written" data-qid="${esc(q.id)}">` +
    `<div class="exam-q-legend">${qLabel(q, n)}</div>${codeBlock(q)}` +
    `<label class="field-label" for="${esc(inputId)}">Your answer <span class="muted">(optional draft — you self-mark this part against the model answer)</span></label>` +
    `<textarea class="input exam-textarea" id="${esc(inputId)}" rows="4" spellcheck="false" placeholder="Draft your answer here, then compare after you submit."></textarea>` +
    '<div class="exam-model" hidden>' +
    `<div class="exam-model-head"><h4>Model answer</h4><span class="chip chip-violet">${marksOf(q)} marks · self-marked</span></div>` +
    `<div class="prose">${model}</div>` +
    (points ? `<h5>Marking points</h5><ul class="exam-marking-points">${points}</ul>` : '') +
    '</div></article>'
  );
}

function examFormHtml(exam) {
  let qn = 0;
  return (exam.sections || []).map((s) => {
    const written = s.kind === 'written' || (s.questions || []).every((q) => q.type === 'written');
    const secMarks = (s.questions || []).reduce((sum, q) => sum + marksOf(q), 0);
    const qs = (s.questions || []).map((q) => {
      qn += 1;
      const name = `q_${exam.id}_${q.id}`;
      const inputId = `in_${exam.id}_${q.id}`;
      return q.type === 'written' ? writtenHtml(q, qn, inputId) : objectiveHtml(q, qn, name, inputId);
    }).join('');
    return (
      `<section class="exam-section" data-section="${esc(s.id)}" aria-labelledby="exam-sec-${esc(exam.slug)}-${esc(s.id)}">` +
      '<div class="exam-section-head">' +
      `<h2 id="exam-sec-${esc(exam.slug)}-${esc(s.id)}">${esc(s.title || s.id)}</h2>` +
      `<span class="chip${written ? ' chip-violet' : ' chip-blue'}">${secMarks} marks</span>` +
      '</div>' +
      (s.instructions ? `<p class="exam-sec-instructions">${inline(s.instructions)}</p>` : '') +
      `<div class="exam-questions">${qs}</div></section>`
    );
  }).join('');
}

/* CSS.escape may not exist in very old browsers; provide a tiny fallback for the ids we use. */
function safeId(value) {
  return String(value).replace(/[^A-Za-z0-9_-]/g, '\\$&');
}

function isBlank(q, val) {
  if (q.type === 'mcq' || q.type === 'truefalse') return val === null || val === undefined;
  if (q.type === 'multi') return !val || val.length === 0;
  return val === null || val === undefined || String(val).trim() === '';
}

function readValueSafe(form, q) {
  const name = `q_${q._examId}_${q.id}`;
  const nodes = form.querySelectorAll(`input[name="${safeId(name)}"]`);
  if (q.type === 'mcq') {
    let checked = null;
    nodes.forEach((el) => { if (el.checked) checked = Number(el.value); });
    return checked;
  }
  if (q.type === 'truefalse') {
    let checked = null;
    nodes.forEach((el) => { if (el.checked) checked = el.value === 'true'; });
    return checked;
  }
  if (q.type === 'multi') {
    const vals = [];
    nodes.forEach((el) => { if (el.checked) vals.push(Number(el.value)); });
    return vals;
  }
  const input = form.querySelector(`#in_${safeId(q._examId)}_${safeId(q.id)}`);
  return input ? input.value.trim() : '';
}

export async function examDetailPage(ctx, manifest) {
  const slug = ctx.parts[1];
  const items = manifest.exams || [];
  const exam = items.find((it) => it.slug === slug);
  if (!exam) {
    return {
      title: 'Exam not found', mode: 'EXAMS',
      html: '<div class="page"><div class="wrap">' + crumbs([{ label: 'Home', href: '#/' }, { label: 'Final exams', href: '#/exams' }, { label: 'Not found' }]) +
        '<div class="empty-state"><div class="mono" style="color:var(--red);font-size:.8rem;letter-spacing:.08em;margin-bottom:.4rem">bash: assessments/' + esc(slug) + ': No such file or directory</div>' +
        '<h2>That exam does not exist</h2><p>Choose Final Exam A, B or C instead.</p>' +
        '<div class="btn-row" style="justify-content:center"><a class="btn btn-primary" href="#/exams">Browse exams</a><a class="btn" href="#/modules">Browse modules</a></div></div></div></div>',
    };
  }

  const totals = examTotals(exam);
  const passPercent = Number(exam.passPercent) || 60;
  const passMark = Math.ceil((totals.auto * passPercent) / 100);
  const state = store.examState(slug);
  const { html: instructionsHtml } = renderMarkdown(exam.instructions || '');
  const idx = items.findIndex((it) => it.slug === slug);
  const prev = idx > 0 ? items[idx - 1] : null;
  const next = idx >= 0 && idx < items.length - 1 ? items[idx + 1] : null;
  const coverage = (exam.coverage || []).map((id) => getModule(manifest, id)).filter(Boolean);

  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Final exams', href: '#/exams' }, { label: `Final Exam ${exam.id}` }]) +
    '<header class="cap-head exam-head">' +
    `<div class="cap-eyebrow"><span class="part-letter">FINAL EXAM ${esc(exam.id)}</span><span class="chip">~${esc(exam.minutes || 60)} min</span><span class="chip">${totals.auto} auto-graded marks</span><span class="chip">${totals.written} written marks</span><span class="chip chip-amber">pass ${passPercent}%</span></div>` +
    `<h1>${esc(exam.title)}</h1>` +
    `<p class="lede">${esc(exam.summary || '')}</p>` +
    '</header>' +
    '<div class="exam-brief card card-pad">' +
    '<div class="exam-brief-main">' +
    '<h2>Instructions</h2>' +
    `<div class="prose exam-instructions">${instructionsHtml}</div>` +
    '</div>' +
    '<div class="exam-brief-side">' +
    '<div class="exam-facts">' +
    `<div><span class="exam-fact-label">Questions</span><span class="exam-fact-value">${totals.count}</span></div>` +
    `<div><span class="exam-fact-label">Auto-graded</span><span class="exam-fact-value">${totals.auto} marks</span></div>` +
    `<div><span class="exam-fact-label">Written</span><span class="exam-fact-value">${totals.written} marks</span></div>` +
    `<div><span class="exam-fact-label">Pass mark</span><span class="exam-fact-value">${passPercent}% (${passMark}/${totals.auto})</span></div>` +
    `<div><span class="exam-fact-label">Your best</span><span class="exam-fact-value" id="exam-best">${state.attempts ? `${state.best}/${state.total || totals.auto}` : '—'}</span></div>` +
    '</div>' +
    (coverage.length ? `<p class="exam-cover"><strong>Covers:</strong> ${coverage.map((m) => `<a href="#/module/${esc(m.id)}">${pad2(m.num)} ${esc(m.title)}</a>`).join(' · ')}</p>` : '') +
    '</div>' +
    '</div>' +
    '<div class="exam-result" id="exam-result" tabindex="-1" aria-live="polite"></div>' +
    `<form id="exam-form" class="exam-form" novalidate>` +
    examFormHtml(exam) +
    '<div class="exam-submit-bar"><p class="muted" style="margin:0;font-size:.86rem">Objective answers are graded as soon as you submit. Written answers are self-marked from the model answers revealed below. Your best auto-graded score is saved in this browser.</p>' +
    '<button type="submit" class="btn btn-primary btn-lg">Submit exam ' + icon('arrowRight') + '</button></div>' +
    '</form>' +
    '<nav class="prevnext" aria-label="Exam navigation">' +
    (prev ? `<a class="prevnext-link" href="#/exams/${esc(prev.slug)}"><span class="prevnext-dir">← Previous exam</span><span class="prevnext-title">${esc(prev.title)}</span></a>` : '<a class="prevnext-link" href="#/capstones"><span class="prevnext-dir">← Part D</span><span class="prevnext-title">Capstones</span></a>') +
    (next ? `<a class="prevnext-link is-next" href="#/exams/${esc(next.slug)}"><span class="prevnext-dir">Next exam →</span><span class="prevnext-title">${esc(next.title)}</span></a>` : '<a class="prevnext-link is-next" href="#/results"><span class="prevnext-dir">Part D →</span><span class="prevnext-title">Your results</span></a>') +
    '</nav>' +
    '</div></div>';

  const mount = (root) => {
    const form = root.querySelector('#exam-form');
    const result = root.querySelector('#exam-result');
    const bestEl = root.querySelector('#exam-best');

    /* Tag questions for value lookup. */
    const allQuestions = [];
    (exam.sections || []).forEach((s) => {
      (s.questions || []).forEach((q) => {
        q._examId = exam.id;
        allQuestions.push({ s, q });
      });
    });

    form.addEventListener('submit', (ev) => {
      ev.preventDefault();
      const graded = [];
      let earned = 0;
      let autoTotal = 0;
      let blank = 0;
      allQuestions.forEach(({ s, q }) => {
        if (q.type === 'written') return;
        const marks = marksOf(q);
        autoTotal += marks;
        const val = readValueSafe(form, q);
        if (isBlank(q, val)) blank += 1;
        const correct = checkObjective(q, val);
        if (correct) earned += marks;
        graded.push({ q, correct, marks });
      });
      if (blank > 0) {
        const ok = window.confirm(`You have left ${blank} objective question${blank === 1 ? '' : 's'} blank. Submit anyway and count them as unanswered?`);
        if (!ok) return;
      }

      /* Feedback for objective questions. */
      graded.forEach(({ q, correct, marks }) => {
        const wrap = form.querySelector(`.exam-q[data-qid="${safeId(q.id)}"]`);
        if (!wrap) return;
        wrap.classList.add(correct ? 'is-correct' : 'is-wrong');
        const fb = wrap.querySelector('.exam-feedback');
        if (fb) {
          const verdict = correct ? `✓ Correct (+${marks})` : `✗ Not quite (0/${marks})`;
          const answer = correct ? '' : `<p><strong>Correct answer:</strong> ${correctText(q)}</p>`;
          fb.innerHTML =
            `<div class="quiz-feedback ${correct ? 'is-correct' : 'is-wrong'}" role="status">` +
            `<span class="verdict">${verdict}</span><p>${inline(q.explanation || '')}</p>${answer}` +
            '</div>';
          fb.hidden = false;
        }
      });

      /* Reveal model answers and marking points for written questions. */
      let writtenTotal = 0;
      (exam.sections || []).forEach((s) => {
        (s.questions || []).forEach((q) => {
          if (q.type !== 'written') return;
          writtenTotal += marksOf(q);
          const wrap = form.querySelector(`.exam-q[data-qid="${safeId(q.id)}"]`);
          if (!wrap) return;
          wrap.classList.add('is-revealed');
          const model = wrap.querySelector('.exam-model');
          if (model) model.hidden = false;
        });
      });

      /* Lock the form after submission. */
      form.querySelectorAll('input, textarea').forEach((el) => { el.disabled = true; });
      const submitBtn = form.querySelector('button[type="submit"]');
      if (submitBtn) { submitBtn.disabled = true; submitBtn.textContent = 'Submitted'; }

      const pct = autoTotal ? Math.round((earned / autoTotal) * 100) : 0;
      const passed = pct >= passPercent;
      const prevState = store.examState(slug);
      const prevBest = { best: prevState.best || 0, total: prevState.total || autoTotal, attempts: prevState.attempts || 0 };
      const entry = store.recordExam(slug, earned, autoTotal);
      if (bestEl) bestEl.textContent = `${entry.best}/${entry.total || autoTotal}`;

      result.innerHTML =
        '<div class="exam-result-card card card-pad' + (passed ? ' is-pass' : ' is-fail') + '">' +
        '<div class="exam-result-head">' +
        `<div><span class="exam-result-kicker">${passed ? 'PASS' : 'NOT YET'}</span><h2>Auto-graded result: ${earned} / ${autoTotal} marks (${pct}%)</h2></div>` +
        '<div class="exam-score-ring" aria-hidden="true"><span>' + pct + '<small>%</small></span></div>' +
        '</div>' +
        '<p class="dim" style="margin:.2rem 0 .6rem">' +
        (passed ? `You reached the ${passPercent}% pass mark on the objective sections.` : `The pass mark is ${passPercent}% (${passMark}/${autoTotal} marks). Read the explanations below, revisit the linked modules and retake the exam.`) +
        ` Written answers are worth ${writtenTotal} marks in total — compare yours with the model answers and marking points revealed under each written question.</p>` +
        '<div class="exam-result-stats">' +
        `<div><span class="stat-label">This attempt</span><span class="stat-value">${earned}<small>/ ${autoTotal}</small></span></div>` +
        `<div><span class="stat-label">Best kept</span><span class="stat-value">${entry.best}<small>/ ${entry.total || autoTotal}</small></span></div>` +
        `<div><span class="stat-label">Attempts</span><span class="stat-value">${entry.attempts}</span></div>` +
        `<div><span class="stat-label">Previous best</span><span class="stat-value">${prevBest.attempts ? `${prevBest.best}<small>/ ${prevBest.total}</small>` : '<small>first attempt</small>'}</span></div>` +
        '</div>' +
        '<div class="btn-row" style="margin-top:.7rem"><button type="button" class="btn btn-primary" data-exam-retry>Retake exam</button><a class="btn" href="#/modules">Review modules</a></div>' +
        '</div>';
      result.classList.add('has-result');
      result.focus({ preventScroll: false });
      result.scrollIntoView({ block: 'start', behavior: 'auto' });

      const retry = result.querySelector('[data-exam-retry]');
      if (retry) {
        retry.addEventListener('click', () => {
          const submitBar = form.querySelector('.exam-submit-bar');
          form.innerHTML = examFormHtml(exam);
          if (submitBar) form.appendChild(submitBar);
          form.querySelectorAll('input, textarea').forEach((el) => { el.disabled = false; });
          const submit = form.querySelector('button[type="submit"]');
          if (submit) { submit.disabled = false; submit.innerHTML = 'Submit exam ' + icon('arrowRight'); }
          result.innerHTML = '';
          result.classList.remove('has-result');
          toast('Exam cleared. Good luck on the retake.');
          const first = form.querySelector('input, textarea');
          if (first) first.focus();
          form.scrollIntoView({ block: 'start', behavior: 'auto' });
        });
      }
    });
  };

  return { title: exam.title, mode: 'EXAM', html, mount };
}
