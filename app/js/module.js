/* module.js — module overview, lesson reader, and practice page. */

import { esc, icon, toast, asciiBar } from './ui.js';
import { renderMarkdown, inline } from './markdown.js';
import { store } from './store.js';
import { mountQuiz } from './quiz.js';
import { mountExerciseBrowser, exerciseListFor, diffChip } from './practice.js';
import { getModule, getPart, nextModule, prevModule, crumbs, notFoundHtml, pad2 } from './common.js';

function quizLink(mod, prog) {
  return `#/module/${mod.id}/practice/quiz`;
}
function exLink(mod, prog, slug) {
  return `#/module/${mod.id}/practice/exercises${slug ? '/' + slug : ''}`;
}

/* ------------------------------------------------------------ overview */

export function moduleOverviewPage(ctx, manifest) {
  const mod = getModule(manifest, ctx.parts[1]);
  if (!mod) return { title: 'Not found', mode: 'NORMAL', html: notFoundHtml(`module/${ctx.parts.slice(1).join('/')}`) };
  const part = getPart(manifest, mod.part);
  const prog = store.moduleProgress(mod);
  const nextSec = mod.sections.find((s) => !store.isSectionRead(mod.id, s.id)) || mod.sections[0];
  const nM = nextModule(manifest, mod.id);
  const pM = prevModule(manifest, mod.id);
  const exs = exerciseListFor(mod, manifest);
  const partIndex = manifest.modules.filter((m) => m.part === mod.part).findIndex((m) => m.id === mod.id) + 1;
  const partTotal = manifest.modules.filter((m) => m.part === mod.part).length;

  const learnLabel = prog.learned ? 'Review the lesson' : prog.sectionsRead > 0 ? `Continue · section ${nextSec.num}` : 'Start learning';

  const outline = mod.sections.map((s) => {
    const read = store.isSectionRead(mod.id, s.id);
    return (
      `<li><a href="#/module/${esc(mod.id)}/learn/${esc(s.id)}">` +
      `<span class="tick${read ? ' read' : ''}" aria-hidden="true">${read ? '[✓]' : '[ ]'}</span>` +
      `<span class="ol-title">${esc(s.title)}</span>` +
      `<span class="ol-meta">${esc(s.id.slice(0, 2))}${read ? ' · read' : ''}</span></a></li>`
    );
  }).join('');

  const exRows = exs.map((e) => {
    const passed = store.exercisePassed(mod.id, e.slug);
    return (
      `<li><a href="${esc(exLink(mod, prog, e.slug))}" style="text-decoration:none;color:inherit">` +
      `<span class="tick${passed ? ' read' : ''}" aria-hidden="true">${passed ? '[✓]' : '[ ]'}</span>` +
      `<span class="ol-title">${esc(e.title)}</span>` +
      `<span class="ol-meta">${esc(e.difficulty)}</span></a></li>`
    );
  }).join('');

  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Modules', href: '#/modules' }, { label: `${pad2(mod.num)} · ${mod.title}` }]) +
    '<div class="overview-grid">' +
    '<div class="overview-main">' +
    '<div class="term"><div class="term-bar"><span class="term-dots" aria-hidden="true"><i></i><i></i><i></i></span><span class="term-title">module ' + pad2(mod.num) + ' · ' + esc(mod.id) + ' · ~/lab/' + esc(mod.part) + '</span></div>' +
    `<div class="term-body"><span class="prompt">student@unix-lab:~/lab$</span> man ${esc(mod.id)}<br><span style="color:var(--text)">${esc(mod.title)}</span> — ${esc(mod.tagline)}</div></div>` +

    '<div class="section-head"><div><span class="section-kicker">Part ' + esc(mod.part) + ' · ' + esc(part.title) + ' · module ' + partIndex + ' of ' + partTotal + '</span><h2>What you will be able to do</h2></div></div>' +
    `<ul class="objectives">${mod.objectives.map((o) => `<li>${inline(o)}</li>`).join('')}</ul>` +

    '<div class="section-head"><div><span class="section-kicker">Step 1</span><h2>Learn — ' + mod.sections.length + ' sections</h2></div><span class="muted mono" style="font-size:.78rem">' + prog.sectionsRead + '/' + prog.sectionsTotal + ' read</span></div>' +
    `<ol class="outline">${outline}</ol>` +

    '<div class="section-head"><div><span class="section-kicker">Step 2 & 3</span><h2>Practice — quiz &amp; exercises</h2></div></div>' +
    '<div class="card card-pad" style="margin-bottom:1rem;display:flex;flex-wrap:wrap;gap:.9rem 1.4rem;align-items:center;justify-content:space-between">' +
    `<div><strong class="mono" style="font-size:.86rem">Quiz</strong><p class="dim" style="margin:.15rem 0 0;font-size:.9rem">${mod.quiz.count} questions with instant explanations · ${prog.quizTaken ? `best <strong>${prog.quizBest}/${prog.quizTotal}</strong> in ${prog.quizAttempts} attempt${prog.quizAttempts === 1 ? '' : 's'}` : 'not attempted yet'}</p></div>` +
    `<a class="btn btn-sm" href="${esc(quizLink(mod, prog))}">${prog.quizTaken ? 'Retake quiz' : 'Take the quiz'} ${icon('arrowRight')}</a></div>` +
    '<div class="card card-pad" style="margin-bottom:1rem">' +
    `<div style="display:flex;flex-wrap:wrap;gap:.5rem 1.4rem;align-items:center;justify-content:space-between;margin-bottom:.5rem"><div><strong class="mono" style="font-size:.86rem">Exercises</strong><p class="dim" style="margin:.15rem 0 0;font-size:.9rem">${prog.exPassed}/${prog.exTotal} passed · graded by real Bash checkers</p></div><a class="btn btn-sm" href="${esc(exLink(mod, prog))}">${prog.exPassed > 0 ? 'Open exercises' : 'Start exercises'} ${icon('arrowRight')}</a></div>` +
    `<ol class="outline" style="margin-bottom:0">${exRows}</ol></div>` +
    '</div>' +

    '<aside class="overview-side">' +
    '<div class="side-card"><h2>Your next step</h2>' +
    `<a class="btn btn-primary" href="#/module/${esc(mod.id)}/learn/${esc(nextSec.id)}">${esc(learnLabel)} ${icon('arrowRight')}</a>` +
    `<a class="btn" href="${esc(quizLink(mod, prog))}">Practice quiz</a>` +
    `<a class="btn" href="${esc(exLink(mod, prog))}">Practice exercises</a>` +
    '</div>' +
    '<div class="side-card"><h2>Progress</h2>' +
    `<div class="mono" style="color:var(--accent);font-size:.86rem;margin-bottom:.45rem">${esc(asciiBar(prog.pct, 12))}</div>` +
    `<div class="bar" role="progressbar" aria-label="Module progress" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${prog.pct}"><span style="width:${prog.pct}%"></span></div>` +
    `<p class="muted" style="font-size:.8rem;margin:.55rem 0 0">${prog.complete ? 'Module complete ✓' : 'Complete = lesson read + quiz attempted + all exercises passed.'}</p></div>` +
    '<div class="side-card"><h2>Details</h2><dl>' +
    `<div class="meta-row"><dt>Level</dt><dd>${esc(mod.level)}</dd></div>` +
    `<div class="meta-row"><dt>Time</dt><dd>~${esc(mod.minutes)} min</dd></div>` +
    `<div class="meta-row"><dt>Prereqs</dt><dd>${mod.prerequisites.length ? mod.prerequisites.map((p) => `<a href="#/module/${esc(p)}">${esc(p.slice(0, 2))}</a>`).join(', ') : 'none'}</dd></div>` +
    '</dl>' +
    (pM || nM ? '<div class="btn-row" style="margin-top:.7rem">' + (pM ? `<a class="btn btn-sm btn-ghost" href="#/module/${esc(pM.id)}">${icon('arrowLeft')} ${pad2(pM.num)}</a>` : '') + (nM ? `<a class="btn btn-sm btn-ghost" href="#/module/${esc(nM.id)}">${pad2(nM.num)} ${icon('arrowRight')}</a>` : '') + '</div>' : '') +
    '</div>' +
    '</aside>' +
    '</div></div></div>';

  return { title: `${pad2(mod.num)} · ${mod.title}`, mode: 'MODULE', html, mount: () => { store.touchLast(mod.id); } };
}

/* --------------------------------------------------------------- learn */

export async function learnPage(ctx, manifest) {
  const mod = getModule(manifest, ctx.parts[1]);
  if (!mod) return { title: 'Not found', mode: 'NORMAL', html: notFoundHtml(`module/${ctx.parts.slice(1).join('/')}`) };
  let sectionId = ctx.parts[3];
  if (!sectionId) return { redirect: `/module/${mod.id}/learn/${mod.sections[0].id}` };
  const secIndex = mod.sections.findIndex((s) => s.id === sectionId);
  if (secIndex < 0) return { title: 'Not found', mode: 'LEARN', html: notFoundHtml(`module/${mod.id}/learn/${sectionId}`) };
  const sec = mod.sections[secIndex];
  const prevSec = mod.sections[secIndex - 1] || null;
  const nextSec = mod.sections[secIndex + 1] || null;

  let md;
  try {
    const res = await fetch(`../${sec.file}`, { cache: 'no-store' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    md = await res.text();
  } catch (err) {
    return { title: 'Lesson unavailable', mode: 'LEARN', html: `<div class="page"><div class="wrap"><div class="empty-state"><h2>Lesson could not be loaded</h2><p>${esc(err.message)} — ${esc(sec.file)}</p></div></div></div>` };
  }

  store.markSectionRead(mod.id, sec.id);
  const prog = store.moduleProgress(mod);
  const { html: bodyHtml, headings } = renderMarkdown(md);
  const toc = headings.filter((h) => h.level === 2 || h.level === 3);
  const learned = prog.learned;
  const part = getPart(manifest, mod.part);

  const sideList = (mobile = false) => mod.sections.map((s) => {
    const read = store.isSectionRead(mod.id, s.id);
    const cur = s.id === sec.id;
    return (
      `<li><a href="#/module/${esc(mod.id)}/learn/${esc(s.id)}"${cur ? ' aria-current="page"' : ''}>` +
      `<span class="s-num">${esc(s.id.slice(0, 2))}</span><span>${esc(s.title)}</span>` +
      `<span class="s-tick" aria-hidden="true">${read ? '✓' : ''}</span></a></li>`
    );
  }).join('');

  const tocHtml = toc.length
    ? `<div class="side-title">On this page</div><ul>${toc.map((h) => `<li><a href="#${esc(h.id)}" data-toc="${esc(h.id)}" class="${h.level === 3 ? 'is-sub' : ''}">${esc(h.text)}</a></li>`).join('')}</ul>`
    : '';

  const nextLabel = nextSec ? `Next section: ${esc(nextSec.title)}` : 'Take the quiz';
  const nextHref = nextSec ? `#/module/${esc(mod.id)}/learn/${esc(nextSec.id)}` : quizLink(mod, prog);

  const html =
    '<div class="page"><div class="wrap lesson-shell">' +
    `<div class="lesson-top"><span class="lt-title"><a href="#/module/${esc(mod.id)}">${pad2(mod.num)} · ${esc(mod.title)}</a></span>` +
    `<span class="lt-right"><span>Part ${esc(mod.part)} · ${esc(part.title)}</span><span>Section ${secIndex + 1} of ${mod.sections.length}</span><span style="color:var(--accent)">${esc(asciiBar(prog.pct, 8))}</span></span></div>` +

    '<div class="lesson-mobile-nav"><details class="disclosure"><summary>Sections of this module (' + prog.sectionsRead + '/' + prog.sectionsTotal + ' read)</summary><div class="disclosure-body"><ol class="side-list">' + sideList(true) + '</ol></div></details></div>' +

    '<div class="lesson-layout">' +
    '<aside class="lesson-side" aria-label="Module sections">' +
    `<a class="back-link" href="#/module/${esc(mod.id)}">${icon('arrowLeft')} Module overview</a>` +
    `<div class="side-title">Sections</div><ol class="side-list">${sideList()}</ol>` +
    `<div class="side-progress">${prog.sectionsRead}/${prog.sectionsTotal} sections read<div class="bar bar-thin" role="progressbar" aria-label="Sections read" aria-valuemin="0" aria-valuemax="${prog.sectionsTotal}" aria-valuenow="${prog.sectionsRead}"><span style="width:${Math.round((prog.sectionsRead / prog.sectionsTotal) * 100)}%"></span></div></div>` +
    '</aside>' +

    '<article class="lesson-article">' +
    '<header class="lesson-article-head">' +
    `<div class="la-kicker">${esc(part.title)} · Section ${pad2(secIndex + 1)}</div>` +
    `<h1>${esc(sec.title)}</h1>` +
    `<div class="la-meta">Module ${pad2(mod.num)} · ${esc(mod.id)} · ~${esc(mod.minutes)} min for the whole module</div>` +
    '</header>' +
    `<div class="prose" id="lesson-body">${bodyHtml}</div>` +

    '<div class="lesson-cta">' +
    `<div class="cta-text"><strong>${learned ? 'Lesson marked as read ✓' : 'Done with this section?'}</strong><span>${learned ? 'Practice is unlocked — the quiz and exercises are waiting.' : 'Mark the lesson as read, then test yourself with the quiz and exercises. Practice is always open, even if you skip this.'}</span></div>` +
    '<div class="cta-actions">' +
    (prevSec ? `<a class="btn btn-sm" href="#/module/${esc(mod.id)}/learn/${esc(prevSec.id)}">${icon('arrowLeft')} Previous</a>` : '') +
    `<button type="button" class="btn btn-learned${learned ? ' is-done' : ''}" data-learned>${learned ? 'Go to practice' : "I've read this, take me to practice"} ${icon('arrowRight')}</button>` +
    '</div></div>' +
    '<div class="lesson-nav">' +
    (prevSec ? `<a class="btn btn-sm btn-ghost" href="#/module/${esc(mod.id)}/learn/${esc(prevSec.id)}">${icon('arrowLeft')} ${esc(prevSec.title)}</a>` : '<span></span>') +
    `<a class="btn btn-sm" href="${nextHref}">${nextLabel} ${icon('arrowRight')}</a>` +
    '</div>' +
    '</article>' +

    `<aside class="lesson-toc" aria-label="On this page">${tocHtml}</aside>` +
    '</div></div></div>';

  const mount = (root) => {
    const learnedBtn = root.querySelector('[data-learned]');
    if (learnedBtn) {
      learnedBtn.addEventListener('click', () => {
        const changed = store.markLearned(mod.id);
        if (changed) toast('Lesson marked as read. Practice unlocked.');
        location.hash = quizLink(mod, prog);
      });
    }
    // TOC: smooth scroll without touching the hash route
    root.querySelectorAll('[data-toc]').forEach((a) => {
      a.addEventListener('click', (ev) => {
        ev.preventDefault();
        const target = document.getElementById(a.dataset.toc);
        if (target) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
        root.querySelectorAll('[data-toc]').forEach((x) => x.classList.remove('is-active'));
        a.classList.add('is-active');
      });
    });
    // Scroll-spy for the TOC
    const links = Array.from(root.querySelectorAll('[data-toc]'));
    if (links.length && 'IntersectionObserver' in window) {
      const byId = new Map(links.map((l) => [l.dataset.toc, l]));
      const visible = new Map();
      const obs = new IntersectionObserver((entries) => {
        entries.forEach((e) => {
          if (e.isIntersecting) visible.set(e.target.id, e.boundingClientRect.top);
          else visible.delete(e.target.id);
        });
        let best = null;
        let bestTop = Infinity;
        visible.forEach((top, id) => {
          if (top < bestTop) { bestTop = top; best = id; }
        });
        if (!best) return;
        links.forEach((l) => l.classList.toggle('is-active', l.dataset.toc === best));
      }, { rootMargin: '-70px 0px -55% 0px', threshold: 0 });
      links.forEach((l) => {
        const h = byId.get(l.dataset.toc) && document.getElementById(l.dataset.toc);
        if (h) obs.observe(h);
      });
    }
  };

  return { title: `${sec.title} · ${mod.title}`, mode: 'LEARN', html, mount };
}

/* ------------------------------------------------------------ practice */

export async function practicePage(ctx, manifest) {
  const mod = getModule(manifest, ctx.parts[1]);
  if (!mod) return { title: 'Not found', mode: 'NORMAL', html: notFoundHtml(`module/${ctx.parts.slice(1).join('/')}`) };
  const tabRaw = ctx.parts[3] || 'quiz';
  const tab = tabRaw === 'exercises' ? 'exercises' : 'quiz';
  const exSlug = tab === 'exercises' ? ctx.parts[4] || null : null;

  // Pull in anything the student passed in a terminal since the last visit.
  const sync = await store.syncTerminal({ silent: true });
  if (sync.synced > 0) toast(`Synced ${sync.synced} passed exercise(s) from the terminal.`);

  const prog = store.moduleProgress(mod);
  const noteHtml = prog.learned
    ? `<div class="practice-note is-done"><span>Lesson marked as read ✓ — you are ready to practise.</span><a class="btn btn-sm btn-ghost" href="#/module/${esc(mod.id)}/learn">Review the lesson</a></div>`
    : `<div class="practice-note"><span>You have not marked the lesson as read yet. Practice is open anyway — the quiz works best after the lesson.</span><span class="btn-row"><button type="button" class="btn btn-sm" data-mark-learned>${icon('check')} I've read it — mark as read</button><a class="btn btn-sm btn-ghost" href="#/module/${esc(mod.id)}/learn">Read the lesson</a></span></div>`;

  const html =
    '<div class="page"><div class="wrap">' +
    crumbs([{ label: 'Home', href: '#/' }, { label: 'Modules', href: '#/modules' }, { label: `${pad2(mod.num)} · ${mod.title}`, href: `#/module/${mod.id}` }, { label: 'Practice' }]) +
    `<div class="page-head"><h1>Practice · <span style="color:var(--accent)">${pad2(mod.num)} ${esc(mod.title)}</span></h1><p class="lede">Quiz first, then hands-on exercises graded by real Bash checkers. Everything can be retried as often as you like.</p></div>` +
    noteHtml +
    '<nav class="tabs" aria-label="Practice sections">' +
    `<a href="#/module/${esc(mod.id)}/practice/quiz"${tab === 'quiz' ? ' aria-current="page"' : ''}>Quiz <span class="tab-count">${prog.quizTaken ? `best ${prog.quizBest}/${prog.quizTotal}` : `${mod.quiz.count} Qs`}</span></a>` +
    `<a href="${esc(exLink(mod, prog))}"${tab === 'exercises' ? ' aria-current="page"' : ''}>Exercises <span class="tab-count">${prog.exPassed}/${prog.exTotal} passed</span></a>` +
    '</nav>' +
    '<div id="practice-body"><p class="loading">Loading practice</p></div>' +
    '</div></div>';

  const mount = async (root) => {
    const body = root.querySelector('#practice-body');
    const noteBtn = root.querySelector('[data-mark-learned]');
    if (noteBtn) {
      noteBtn.addEventListener('click', () => {
        store.markLearned(mod.id);
        toast('Lesson marked as read. Good luck with the practice!');
        const note = root.querySelector('.practice-note');
        if (note) {
          note.classList.add('is-done');
          note.innerHTML = `<span>Lesson marked as read ✓ — you are ready to practise.</span><a class="btn btn-sm btn-ghost" href="#/module/${esc(mod.id)}/learn">Review the lesson</a>`;
        }
      });
    }
    if (tab === 'quiz') {
      await mountQuiz(body, mod, {
        onFinish: () => {
          const p = store.moduleProgress(mod);
          const qTab = root.querySelector('.tabs a[href$="/practice/quiz"] .tab-count');
          if (qTab) qTab.textContent = `best ${p.quizBest}/${p.quizTotal}`;
        },
      });
    } else {
      await mountExerciseBrowser(body, mod, manifest, exSlug, {
        onProgress: (p) => {
          const eTab = root.querySelector('.tabs a[href*="/practice/exercises"] .tab-count');
          if (eTab) eTab.textContent = `${p.exPassed}/${p.exTotal} passed`;
        },
      });
    }
  };

  return { title: `Practice · ${mod.title}`, mode: tab === 'quiz' ? 'QUIZ' : 'PRACTICE', html, mount };
}
