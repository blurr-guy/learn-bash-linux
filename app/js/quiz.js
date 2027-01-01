/* quiz.js — quiz engine: one question at a time, instant feedback, explanations,
 * review at the end, best score persisted through the store. */

import { esc, icon, toast, shuffled } from './ui.js';
import { inline } from './markdown.js';
import { highlight } from './highlight.js';
import { store } from './store.js';

const LETTERS = 'ABCDEFGH';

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

function checkAnswer(q, value) {
  switch (q.type) {
    case 'mcq':
      return Number(value) === q.answer;
    case 'truefalse': {
      // gatherValue() returns the radio index: 0 is True, 1 is False.
      if (typeof value === 'boolean') return value === q.answer;
      const pickedTrue = Number(value) === 0 || value === 'true';
      return pickedTrue === Boolean(q.answer);
    }
    case 'multi': {
      const picked = (value || []).map(Number).sort((a, b) => a - b);
      const want = q.answer.slice().sort((a, b) => a - b);
      return picked.length === want.length && picked.every((v, i) => v === want[i]);
    }
    case 'fill':
    case 'output': {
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
    case 'order':
      // gatherValue() returns original item indexes; q.items is already in the correct order.
      return Array.isArray(value) && value.length === q.items.length && value.every((v, i) => v === i);
    default:
      return false;
  }
}

function correctAnswerText(q) {
  switch (q.type) {
    case 'mcq': return inline(q.options[q.answer]);
    case 'truefalse': return q.answer ? 'True' : 'False';
    case 'multi': return q.answer.slice().sort((a, b) => a - b).map((i) => inline(q.options[i])).join(' · ');
    case 'fill':
    case 'output': return q.accept && q.accept.length ? `<code>${esc(q.accept[0])}</code>` : '';
    case 'order': return q.items.map((it, i) => `${i + 1}. ${esc(it)}`).join(' → ');
    default: return '';
  }
}

function promptBlock(q) {
  let html = `<div class="quiz-prompt" id="quiz-prompt">${inline(q.prompt)}</div>`;
  if (q.code) {
    const lang = q.codeLang || 'bash';
    html += `<div class="codeblock"><div class="codeblock-bar"><span class="codeblock-lang">${esc(lang)}</span></div><pre tabindex="0"><code>${highlight(q.code, lang)}</code></pre></div>`;
  }
  return html;
}

function inputBlock(q, answer, attempt, orderPick) {
  const locked = Boolean(answer);
  const dis = locked ? ' disabled' : '';
  if (q.type === 'mcq' || q.type === 'truefalse') {
    const opts = q.type === 'truefalse' ? ['True', 'False'] : q.options;
    const chosen = answer ? Number(answer.value) : -1;
    const correctIdx = q.type === 'truefalse' ? (q.answer ? 0 : 1) : q.answer;
    return (
      '<fieldset class="quiz-options"><legend class="sr-only">Choose one answer</legend>' +
      opts.map((opt, i) => {
        let cls = 'quiz-option';
        if (locked) {
          if (i === correctIdx) cls += ' is-correct';
          else if (i === chosen) cls += ' is-wrong';
          else cls += ' is-dim';
        }
        return `<label class="${cls}" data-opt="${i}"><input type="radio" name="quiz-choice" value="${i}"${i === chosen ? ' checked' : ''}${dis}><span class="opt-key">${LETTERS[i] || i + 1}</span><span class="opt-text">${inline(opt)}</span></label>`;
      }).join('') +
      '</fieldset>'
    );
  }
  if (q.type === 'multi') {
    const chosen = new Set(answer ? answer.value : []);
    const want = new Set(q.answer);
    return (
      '<fieldset class="quiz-options"><legend class="sr-only">Select all that apply</legend>' +
      q.options.map((opt, i) => {
        let cls = 'quiz-option';
        if (locked) {
          if (want.has(i)) cls += ' is-correct';
          else if (chosen.has(i)) cls += ' is-wrong';
          else cls += ' is-dim';
        }
        return `<label class="${cls}" data-opt="${i}"><input type="checkbox" name="quiz-choice" value="${i}"${chosen.has(i) ? ' checked' : ''}${dis}><span class="opt-key">${LETTERS[i] || i + 1}</span><span class="opt-text">${inline(opt)}</span></label>`;
      }).join('') +
      '</fieldset>'
    );
  }
  if (q.type === 'fill' || q.type === 'output') {
    const val = answer ? esc(answer.value) : '';
    const mono = q.type === 'output' ? ' mono' : '';
    return (
      '<div class="quiz-input-row"><label class="field-label" for="quiz-input">Your answer</label>' +
      `<input class="input${mono}" id="quiz-input" type="text" autocomplete="off" autocapitalize="off" spellcheck="false" value="${val}" placeholder="${esc(q.placeholder || 'Type your answer')}"${dis}></div>`
    );
  }
  if (q.type === 'order') {
    const items = shuffled(q.items.map((text, idx) => ({ text, idx })), `${q.id}-${attempt}`);
    const picked = orderPick.map((p) => items[p]);
    const pickedSet = new Set(orderPick);
    let html = '<div class="quiz-order-items" role="group" aria-label="Steps to put in order">';
    items.forEach((item, i) => {
      html += `<button type="button" class="order-chip${pickedSet.has(i) ? ' is-picked' : ''}" data-order-idx="${i}"${dis}>${inline(item.text)}</button>`;
    });
    html += '</div><div class="order-slots" aria-live="polite">';
    if (picked.length === 0) html += '<span class="placeholder">Click the steps in the correct order — click a chosen step again to remove it.</span>';
    picked.forEach((item, i) => { html += `<span class="order-chip is-picked">${i + 1}. ${inline(item.text)}</span>`; });
    html += '</div>';
    if (!locked) {
      html += `<div class="btn-row"><button type="button" class="btn btn-sm" data-quiz-act="clear-order">Clear</button><span class="muted" style="font-size:.82rem">${picked.length} of ${q.items.length} placed</span></div>`;
    }
    return html;
  }
  return '';
}

export async function mountQuiz(container, mod, { onFinish } = {}) {
  container.innerHTML = '<p class="loading">Loading quiz</p>';
  let quiz;
  try {
    const res = await fetch(`../${mod.quiz.file}`, { cache: 'no-store' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    quiz = await res.json();
  } catch (err) {
    container.innerHTML = `<div class="empty-state"><h2>Quiz could not be loaded</h2><p>${esc(err.message)}. Make sure you opened the lab through <code>./start.sh</code> or a local web server.</p></div>`;
    return;
  }
  const questions = Array.isArray(quiz.questions) ? quiz.questions : [];
  if (questions.length === 0) {
    container.innerHTML = '<div class="empty-state"><h2>No questions yet</h2><p>This module has no quiz questions published.</p></div>';
    return;
  }

  const state = {
    phase: 'intro', attempt: 0, order: [], index: 0, answers: {}, score: 0, orderPick: [], orderItems: [],
  };
  const root = document.createElement('div');
  root.className = 'quiz-shell';
  container.replaceChildren(root);

  const current = () => questions[state.order[state.index]];

  function start() {
    state.attempt += 1;
    state.order = shuffled(questions.map((_q, i) => i), `quiz-${mod.id}-${state.attempt}`);
    state.index = 0;
    state.answers = {};
    state.score = 0;
    state.orderPick = [];
    state.phase = 'question';
    render();
    root.focus?.();
  }

  function dotsHtml() {
    return state.order.map((qi, i) => {
      const ans = state.answers[questions[qi].id];
      let st = '';
      if (ans) st = ans.correct ? 'correct' : 'wrong';
      else if (i === state.index) st = 'current';
      return `<i data-state="${st}"></i>`;
    }).join('');
  }

  function renderIntro() {
    const prev = store.moduleState(mod.id).quiz;
    const best = prev ? `Best so far: <strong>${prev.best}/${prev.total}</strong> (${prev.attempts} attempt${prev.attempts === 1 ? '' : 's'}).` : 'No attempts yet.';
    root.innerHTML =
      '<div class="card card-pad">' +
      `<div class="quiz-topline"><span>${questions.length} question${questions.length === 1 ? '' : 's'} · one at a time</span><span>${best}</span></div>` +
      '<h2 class="card-title" style="font-size:1.25rem">Ready when you are</h2>' +
      '<p class="dim">You get instant feedback and an explanation after every answer. Wrong answers cost nothing — retake the quiz as often as you like; your best score is kept.</p>' +
      `<div class="btn-row"><button type="button" class="btn btn-primary btn-lg" data-quiz-act="start">${prev ? 'Retake quiz' : 'Start quiz'} ${icon('arrowRight')}</button></div>` +
      '</div>';
    root.querySelector('[data-quiz-act="start"]').addEventListener('click', start);
  }

  function renderQuestion() {
    const q = current();
    const answer = state.answers[q.id];
    if (q.type === 'order' && !answer) {
      state.orderItems = shuffled(q.items.map((_t, i) => i), `${q.id}-${state.attempt}`);
      // orderPick stores positions in the shuffled list
    }
    root.innerHTML =
      '<div class="card quiz-card">' +
      `<div class="quiz-topline"><span>Question ${state.index + 1} of ${state.order.length}</span><span class="quiz-dots" aria-hidden="true">${dotsHtml()}</span></div>` +
      promptBlock(q) +
      inputBlock(q, answer, state.attempt, state.orderPick) +
      (answer ? feedbackHtml(q, answer) : '') +
      '<div class="quiz-actions">' +
      `<span class="muted mono" style="font-size:.74rem">${esc(q.topic || mod.title)}</span>` +
      (answer
        ? `<button type="button" class="btn btn-primary" data-quiz-act="next">${state.index === state.order.length - 1 ? 'See results' : 'Next question'} ${icon('arrowRight')}</button>`
        : '<button type="button" class="btn btn-primary" data-quiz-act="check" disabled>Check answer</button>') +
      '</div></div>';

    bindQuestion(q, answer);
  }

  function feedbackHtml(q, answer) {
    const verdict = answer.correct ? '✓ Correct' : '✗ Not quite';
    const correct = q.type === 'order'
      ? `<p><strong>Correct order:</strong> ${correctAnswerText(q)}</p>`
      : (answer.correct ? '' : `<p><strong>Correct answer:</strong> ${correctAnswerText(q)}</p>`);
    return (
      `<div class="quiz-feedback ${answer.correct ? 'is-correct' : 'is-wrong'}" role="status">` +
      `<span class="verdict">${verdict}</span><p>${inline(q.explanation)}</p>${correct}` +
      '</div>'
    );
  }

  function gatherValue(q) {
    if (q.type === 'mcq' || q.type === 'truefalse') {
      const sel = root.querySelector('input[name="quiz-choice"]:checked');
      return sel ? Number(sel.value) : null;
    }
    if (q.type === 'multi') {
      return Array.from(root.querySelectorAll('input[name="quiz-choice"]:checked')).map((el) => Number(el.value));
    }
    if (q.type === 'fill' || q.type === 'output') {
      const el = root.querySelector('#quiz-input');
      return el ? el.value.trim() : '';
    }
    if (q.type === 'order') {
      const picked = state.orderPick.map((pos) => state.orderItems[pos]);
      return picked.length === q.items.length ? picked : null;
    }
    return null;
  }

  function hasEnough(q) {
    const v = gatherValue(q);
    if (v === null) return false;
    if (Array.isArray(v)) return v.length > 0;
    if (typeof v === 'string') return v.length > 0;
    return true;
  }

  function updateCheckState(q) {
    const btn = root.querySelector('[data-quiz-act="check"]');
    if (btn) btn.disabled = !hasEnough(q);
  }

  function doCheck() {
    const q = current();
    if (!hasEnough(q)) {
      toast(q.type === 'multi' ? 'Select at least one option first.' : q.type === 'order' ? 'Place every step first.' : 'Type an answer first.', 'warn');
      return;
    }
    const value = gatherValue(q);
    const correct = checkAnswer(q, value);
    if (correct) state.score += 1;
    state.answers[q.id] = { value, correct };
    renderQuestion();
    const nextBtn = root.querySelector('[data-quiz-act="next"]');
    if (nextBtn) nextBtn.focus({ preventScroll: true });
  }

  function bindQuestion(q, answer) {
    const checkBtn = root.querySelector('[data-quiz-act="check"]');
    if (checkBtn) checkBtn.addEventListener('click', doCheck);
    const nextBtn = root.querySelector('[data-quiz-act="next"]');
    if (nextBtn) {
      nextBtn.addEventListener('click', () => {
        if (state.index === state.order.length - 1) {
          finish();
        } else {
          state.index += 1;
          state.orderPick = [];
          renderQuestion();
          root.scrollIntoView({ block: 'start', behavior: 'auto' });
        }
      });
    }
    const input = root.querySelector('#quiz-input');
    if (input && !answer) {
      input.addEventListener('input', () => updateCheckState(q));
      input.addEventListener('keydown', (ev) => {
        if (ev.key === 'Enter') {
          ev.preventDefault();
          if (!checkBtn.disabled) doCheck();
        }
      });
    }
    root.querySelectorAll('input[name="quiz-choice"]').forEach((el) => {
      if (!answer) el.addEventListener('change', () => updateCheckState(q));
    });
    if (q.type === 'order' && !answer) {
      root.querySelectorAll('[data-order-idx]').forEach((btn) => {
        btn.addEventListener('click', () => {
          const pos = Number(btn.dataset.orderIdx);
          const at = state.orderPick.indexOf(pos);
          if (at >= 0) state.orderPick.splice(at, 1);
          else state.orderPick.push(pos);
          renderQuestion();
          updateCheckState(q);
          if (hasEnough(q)) {
            const cb = root.querySelector('[data-quiz-act="check"]');
            if (cb) cb.focus({ preventScroll: true });
          }
        });
      });
      const clearBtn = root.querySelector('[data-quiz-act="clear-order"]');
      if (clearBtn) clearBtn.addEventListener('click', () => { state.orderPick = []; renderQuestion(); updateCheckState(q); });
    }
  }

  function finish() {
    state.phase = 'result';
    store.recordQuiz(mod.id, state.score, questions.length);
    if (typeof onFinish === 'function') onFinish(state.score, questions.length);
    renderResult();
  }

  function renderResult() {
    const total = questions.length;
    const pct = Math.round((state.score / total) * 100);
    let msg;
    if (pct === 100) msg = 'Perfect score. You own this module.';
    else if (pct >= 80) msg = 'Strong work. Skim the explanations for anything you missed.';
    else if (pct >= 60) msg = 'Solid start. Re-read the sections behind the missed questions, then retake the quiz.';
    else msg = 'Worth another pass through the lesson before retaking. The exercises will help it stick.';
    const review = state.order.map((qi, i) => {
      const q = questions[qi];
      const a = state.answers[q.id];
      const ok = a && a.correct;
      return `<li><span class="mark ${ok ? 'ok' : 'no'}">${ok ? '✓' : '✗'}</span><div><strong>Q${i + 1}.</strong> ${inline(q.prompt)}${ok ? '' : `<br><span class="muted">Answer: ${correctAnswerText(q)}</span>`}</div></li>`;
    }).join('');
    root.innerHTML =
      '<div class="card card-pad quiz-result">' +
      '<div class="quiz-score"><span class="big">' + state.score + '</span><span class="of">/ ' + total + ' correct · ' + pct + '%</span></div>' +
      `<p class="dim">${esc(msg)}</p>` +
      `<ul class="quiz-review">${review}</ul>` +
      '<div class="btn-row">' +
      '<button type="button" class="btn btn-primary" data-quiz-act="retry">Retake quiz</button>' +
      `<a class="btn" href="#/module/${esc(mod.id)}/practice/exercises">Go to exercises ${icon('arrowRight')}</a>` +
      `<a class="btn btn-ghost" href="#/module/${esc(mod.id)}/learn">Back to the lesson</a>` +
      '</div></div>';
    root.querySelector('[data-quiz-act="retry"]').addEventListener('click', start);
  }

  function render() {
    if (state.phase === 'intro') renderIntro();
    else if (state.phase === 'question') renderQuestion();
    else renderResult();
  }

  render();
}
