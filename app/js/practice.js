/* practice.js — exercise browser: list + detail, in-browser editor and checker,
 * terminal fallback, hints, lazy reference solution, manual mark and terminal sync. */

import { esc, icon, toast, copyText } from './ui.js';
import { renderMarkdown, inline } from './markdown.js';
import { highlight } from './highlight.js';
import { store } from './store.js';

const DIFF_ORDER = ['Easy', 'Medium', 'Hard', 'Challenge'];

function diffChip(diff) {
  return `<span class="chip diff-${esc(diff)}">${esc(diff)}</span>`;
}

function passedSourceLabel(source) {
  if (source === 'checker') return 'via checker';
  if (source === 'terminal') return 'via ./check';
  return 'marked by you';
}

function passedChipHtml(passed, source) {
  return passed ? `<span class="chip chip-green">passed ✓ ${esc(passedSourceLabel(source))}</span>` : '';
}

function statusRowHtml(passed) {
  return passed
    ? '<span class="dim" style="font-size:.88rem">Passed ✓ — nice work.</span><button type="button" class="btn btn-sm btn-ghost" data-act="unmark">Mark as not passed</button>'
    : `<button type="button" class="btn btn-primary btn-sm" data-act="mark">${icon('check')} Mark as passed</button><span class="muted" style="font-size:.84rem">Only tick this when your script passes the checker.</span>`;
}

/* The in-browser checker talks to scripts/serve.py. Probe once per page load; a
 * static copy of the site (no ./start.sh) falls back to the terminal workflow. */
let apiProbe = null;
function checkerApiAvailable() {
  if (!apiProbe) {
    apiProbe = fetch('../api/health', { cache: 'no-store' })
      .then((res) => (res.ok ? res.json() : null))
      .then((data) => Boolean(data && data.ok))
      .catch(() => false);
  }
  return apiProbe;
}

function listHtml(mod, manifest, selectedSlug) {
  const rows = mod.exercises.map((exId) => {
    const s = manifest.exercises[exId];
    if (!s) return '';
    const passed = store.exercisePassed(mod.id, s.slug);
    return (
      `<a class="ex-item" href="#/module/${esc(mod.id)}/practice/exercises/${esc(s.slug)}"${selectedSlug === s.slug ? ' aria-current="page"' : ''}>` +
      `<span class="ex-num">${String(s.num).padStart(2, '0')}</span>` +
      `<span><span class="ex-name">${esc(s.title)}</span><span class="ex-meta">${diffChip(s.difficulty)}<span class="chip">~${esc(s.minutes)} min</span></span></span>` +
      `<span class="ex-state${passed ? ' passed' : ''}" aria-label="${passed ? 'passed' : 'not passed yet'}">${passed ? '✓' : '○'}</span></a>`
    );
  }).join('');
  return `<div class="ex-list">${rows}</div>`;
}

function syncRowHtml(mod) {
  const p = store.moduleProgress(mod);
  return (
    '<div class="sync-row">' +
    `<span><span data-ex-count>${p.exPassed}/${p.exTotal} exercises passed</span> · open an exercise and press <strong>Run checker</strong>, or use <code>./check ${esc(mod.id)}/exNN</code> in a terminal.</span>` +
    `<button type="button" class="btn btn-sm" data-act="sync">${icon('sync')} Sync terminal results</button>` +
    '</div>'
  );
}

function solutionBlock(ex, code) {
  return (
    `<p class="dim" style="font-size:.9rem">${inline(ex.solution_explanation || '')}</p>` +
    `<div class="codeblock"><div class="codeblock-bar"><span class="codeblock-lang">solution.sh</span><button type="button" class="copy-btn" data-copy-solution>copy</button></div>` +
    `<pre tabindex="0"><code>${highlight(code, 'bash')}</code></pre></div>` +
    '<p class="muted" style="font-size:.82rem;margin:0">Reference solution — other correct approaches pass too. The checker only looks at behaviour.</p>'
  );
}

function editorBlock(ex, source, inWorkspace) {
  return (
    '<div class="ex-editor-wrap" data-editor-wrap>' +
    '<div class="ex-editor-head">' +
    `<div><span class="ex-editor-title">workspace/${esc(ex.id)}/answer.sh</span>` +
    `<span class="ex-editor-sub">${inWorkspace ? 'loaded from your workspace' : 'starter template — saved when you run the checker'}</span></div>` +
    '<div class="ex-editor-actions">' +
    `<button type="button" class="btn btn-sm btn-ghost" data-act="starter" title="Load the blank starter template into the editor">${icon('reset')} Starter</button>` +
    `<button type="button" class="btn btn-primary btn-sm" data-act="run">${icon('play')} Run checker</button>` +
    '</div>' +
    '</div>' +
    `<textarea class="ex-editor" data-editor spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" aria-label="Your answer.sh script" rows="12">${esc(source)}</textarea>` +
    '<div class="ex-editor-foot">' +
    `<span>Press <kbd>Ctrl</kbd> / <kbd>⌘</kbd> + <kbd>Enter</kbd> to run. Running saves your script to <code>workspace/${esc(ex.id)}/answer.sh</code>.</span>` +
    '<span class="ex-run-state" data-run-state aria-live="polite"></span>' +
    '</div>' +
    '<div class="ex-output" data-output hidden>' +
    '<div class="ex-output-head"><span class="chip" data-output-chip></span><button type="button" class="copy-btn" data-copy-output>copy</button></div>' +
    '<pre tabindex="0"><code data-output-text></code></pre>' +
    '</div>' +
    '</div>'
  );
}

function terminalDetails(ex) {
  return (
    '<details class="disclosure ex-terminal"><summary>Prefer the terminal? Run ./check locally</summary><div class="disclosure-body">' +
    '<div class="ex-check-cmd">' +
    `<code>./check ${esc(ex.id)}</code><button type="button" class="btn btn-sm" data-copy-check>${icon('copy')} Copy command</button>` +
    `<span class="hint">Starting the lab with <code>./start.sh</code> also keeps <code>workspace/${esc(ex.id)}/answer.sh</code> in sync whenever you press Run checker. <code>./check</code> uses the same grader and its own scratch copy.</span>` +
    '</div></div></details>'
  );
}

function terminalFallback(ex, loadError) {
  const reason = loadError
    ? `Could not load the in-browser checker (${esc(loadError)}).`
    : 'The in-browser checker is available when the lab is served with <code>./start.sh</code>.';
  return (
    '<div class="ex-check-cmd">' +
    `<code>./check ${esc(ex.id)}</code><button type="button" class="btn btn-sm" data-copy-check>${icon('copy')} Copy command</button>` +
    `<span class="hint">${reason} Edit <code>workspace/${esc(ex.id)}/answer.sh</code> and run the command from the lab folder — the checker uses a scratch copy, so nothing in the sandbox can break it.</span>` +
    '</div>'
  );
}

function renderDetail(ex, mod, manifest, ctx = {}) {
  const slug = ex.id.split('/', 2)[1];
  const st = store.moduleState(mod.id).exercises[slug];
  const passed = Boolean(st?.passed);
  const idx = mod.exercises.indexOf(ex.id);
  const prev = idx > 0 ? manifest.exercises[mod.exercises[idx - 1]] : null;
  const next = idx >= 0 && idx < mod.exercises.length - 1 ? manifest.exercises[mod.exercises[idx + 1]] : null;
  const prog = store.moduleProgress(mod);
  const plain = renderMarkdown(ex.prompt || '');
  const fixtures = Array.isArray(ex.fixtures) ? ex.fixtures : [];
  const fixtureLine = fixtures.length
    ? `Your script runs in a fresh directory that contains: ${fixtures.map((f) => `<code>${esc(f)}</code>`).join(', ')}. Fixture files are restored from pristine copies for every check, so edit only <code>answer.sh</code>.`
    : 'Your script runs in a fresh, empty scratch directory — there are no fixture files for this exercise.';
  const hints = (ex.hints || []).map((h, i) => (
    `<details class="disclosure ex-hints"><summary>Hint ${i + 1}${i === 0 ? ' — nudge' : i === 1 ? ' — stronger' : ' — almost the answer'}</summary><div class="disclosure-body"><div class="prose" style="font-size:.95rem">${renderMarkdown(h).html}</div></div></details>`
  )).join('');
  const nextBlock = next
    ? `<a class="btn btn-sm" href="#/module/${esc(mod.id)}/practice/exercises/${esc(next.slug)}">Next exercise: ${esc(next.title)} ${icon('arrowRight')}</a>`
    : (prog.exTotal > 0 && prog.exPassed === prog.exTotal ? '<span class="chip chip-green">All exercises passed ✓</span>' : '<span class="muted" style="font-size:.84rem">Last exercise — press Run checker (or mark it passed) when your checker says PASS.</span>');
  const workArea = ctx.api
    ? editorBlock(ex, ctx.source || '', ctx.inWorkspace) + terminalDetails(ex)
    : terminalFallback(ex, ctx.loadError);

  return (
    '<div class="card ex-detail">' +
    `<div class="ex-detail-head"><span class="chip">Exercise ${String(ex.num || 0).padStart(2, '0')}</span>${diffChip(ex.difficulty || 'Medium')}<span class="chip">~${esc(ex.minutes || 10)} min</span><span data-passed-chip>${passedChipHtml(passed, st?.source)}</span></div>` +
    `<h2>${esc(ex.title)}</h2>` +
    `<div class="ex-prompt prose" style="font-size:.98rem">${plain.html}</div>` +
    '<h3 class="mono" style="font-size:.78rem;text-transform:uppercase;letter-spacing:.08em;color:var(--muted);margin:1rem 0 .35rem">Your script must</h3>' +
    `<ul class="ex-reqs">${(ex.requirements || []).map((r) => `<li>${inline(r)}</li>`).join('')}</ul>` +
    `<p class="muted" style="font-size:.86rem">${fixtureLine}</p>` +
    workArea +
    '<h3 class="mono" style="font-size:.78rem;text-transform:uppercase;letter-spacing:.08em;color:var(--muted);margin:1rem 0 .35rem">Hints — open one at a time</h3>' +
    hints +
    `<details class="disclosure ex-solution" data-solution data-ex="${esc(ex.id)}"><summary>Show reference solution (try the hints first)</summary><div class="disclosure-body"><p class="muted" style="font-size:.86rem">Loading…</p></div></details>` +
    `<div class="ex-status-row" data-status-row>${statusRowHtml(passed)}</div>` +
    `<div class="ex-nav">${prev ? `<a class="btn btn-sm btn-ghost" href="#/module/${esc(mod.id)}/practice/exercises/${esc(prev.slug)}">${icon('arrowLeft')} ${esc(prev.slug)}</a>` : '<span></span>'}${nextBlock}</div>` +
    '</div>'
  );
}

export async function mountExerciseBrowser(container, mod, manifest, slug, opts = {}) {
  const notify = () => {
    if (typeof opts.onProgress === 'function') opts.onProgress(store.moduleProgress(mod));
  };
  const valid = slug && mod.exercises.includes(`${mod.id}/${slug}`);
  const selected = valid ? slug : null;
  let detailHtml = '';
  let ex = null;
  let apiAvailable = false;
  let source = '';
  let inWorkspace = false;
  let sourceError = '';

  if (selected) {
    apiAvailable = await checkerApiAvailable();
    try {
      const res = await fetch(`../exercises/${mod.id}/${selected}/exercise.json`, { cache: 'no-store' });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      ex = await res.json();
      ex.id = ex.id || `${mod.id}/${selected}`;
      ex.num = ex.num || (manifest.exercises[ex.id]?.num || 0);
      if (apiAvailable) {
        try {
          const ans = await fetch(`../api/answer?id=${encodeURIComponent(ex.id)}`, { cache: 'no-store' });
          if (!ans.ok) throw new Error(`HTTP ${ans.status}`);
          const data = await ans.json();
          if (!data || !data.ok) throw new Error((data && data.error) || 'unexpected reply');
          source = typeof data.source === 'string' ? data.source : '';
          inWorkspace = Boolean(data.inWorkspace);
        } catch (err) {
          sourceError = err && err.message ? err.message : 'request failed';
        }
      }
      detailHtml = renderDetail(ex, mod, manifest, {
        api: apiAvailable && !sourceError,
        source,
        inWorkspace,
        loadError: sourceError,
      });
    } catch (err) {
      detailHtml = `<div class="empty-state"><h2>Exercise could not be loaded</h2><p>${esc(err.message)}</p></div>`;
    }
  } else {
    const prog = store.moduleProgress(mod);
    const passed = prog.exPassed;
    detailHtml =
      '<div class="card card-pad">' +
      `<h2 class="card-title" style="font-size:1.15rem">${passed === 0 ? 'Pick an exercise to begin' : passed === prog.exTotal ? 'Every exercise passed — well done.' : 'Keep going'}</h2>` +
      '<p class="dim" style="margin-bottom:.8rem">Each exercise gives you a task, three progressive hints, a reference solution and a Bash checker. Open an exercise on the left (or below) to see its full prompt. Recommended order: Easy → Medium → Hard → Challenge.</p>' +
      '<ol class="ex-reqs" style="margin-bottom:0">' +
      '<li>Open the exercise and read the prompt and requirements.</li>' +
      '<li>Write your script in the editor on the exercise page (it saves to <code>workspace/&lt;module&gt;/&lt;exercise&gt;/answer.sh</code>).</li>' +
      '<li>Press <strong>Run checker</strong> and read the result; a PASS marks the exercise for you.</li>' +
      '<li>Prefer the terminal? Run <code>./check &lt;module&gt;/&lt;exercise&gt;</code> and use “Sync terminal results”.</li>' +
      '</ol></div>';
  }

  container.innerHTML =
    syncRowHtml(mod) +
    '<div class="practice-layout">' +
    `<aside aria-label="Exercises">${listHtml(mod, manifest, selected)}</aside>` +
    `<section aria-label="Exercise details">${detailHtml}</section>` +
    '</div>';

  const syncBtn = container.querySelector('[data-act="sync"]');
  if (syncBtn) {
    syncBtn.addEventListener('click', async () => {
      syncBtn.disabled = true;
      const res = await store.syncTerminal({ silent: false });
      syncBtn.disabled = false;
      if (res.ok) {
        notify();
        void mountExerciseBrowser(container, mod, manifest, selected, opts);
      }
    });
  }
  if (!ex) return;

  const detail = container.querySelector('.ex-detail');
  if (!detail) return;

  const refreshMetaUi = () => {
    const prog = store.moduleProgress(mod);
    const countEl = container.querySelector('[data-ex-count]');
    if (countEl) countEl.textContent = `${prog.exPassed}/${prog.exTotal} exercises passed`;
    const st = store.moduleState(mod.id).exercises[selected];
    const passed = Boolean(st?.passed);
    const chipHost = detail.querySelector('[data-passed-chip]');
    if (chipHost) chipHost.innerHTML = passedChipHtml(passed, st?.source);
    const row = detail.querySelector('[data-status-row]');
    if (row) {
      row.innerHTML = statusRowHtml(passed);
      bindStatusRow(row);
    }
    container.querySelectorAll('.ex-item').forEach((a) => {
      const href = a.getAttribute('href') || '';
      if (!href.endsWith(`/exercises/${selected}`)) return;
      const state = a.querySelector('.ex-state');
      if (!state) return;
      state.classList.toggle('passed', passed);
      state.textContent = passed ? '✓' : '○';
      state.setAttribute('aria-label', passed ? 'passed' : 'not passed yet');
    });
  };

  const bindStatusRow = (scope) => {
    const markBtn = scope.querySelector('[data-act="mark"]');
    if (markBtn) {
      markBtn.addEventListener('click', () => {
        store.setExercisePassed(mod.id, selected, true, 'manual');
        toast(`Marked ${ex.id} as passed.`);
        notify();
        refreshMetaUi();
      });
    }
    const unmarkBtn = scope.querySelector('[data-act="unmark"]');
    if (unmarkBtn) {
      unmarkBtn.addEventListener('click', () => {
        store.setExercisePassed(mod.id, selected, false);
        toast(`Unmarked ${ex.id}.`);
        notify();
        refreshMetaUi();
      });
    }
  };
  bindStatusRow(detail);

  const copyCheck = detail.querySelector('[data-copy-check]');
  if (copyCheck) {
    copyCheck.addEventListener('click', async () => {
      const ok = await copyText(`./check ${ex.id}`);
      toast(ok ? `Copied: ./check ${ex.id}` : 'Could not access the clipboard — select the command and copy it manually.', ok ? 'info' : 'warn');
    });
  }

  /* ------------------------------------------------ in-browser editor/checker */

  const editor = detail.querySelector('[data-editor]');
  const runBtn = detail.querySelector('[data-act="run"]');
  const starterBtn = detail.querySelector('[data-act="starter"]');
  const output = detail.querySelector('[data-output]');
  const outputChip = detail.querySelector('[data-output-chip]');
  const outputText = detail.querySelector('[data-output-text]');
  const runState = detail.querySelector('[data-run-state]');
  let running = false;
  let lastOutput = '';

  const showOutput = (passed, text) => {
    if (!output || !outputChip || !outputText) return;
    lastOutput = text || '';
    output.hidden = false;
    output.classList.toggle('is-pass', passed === true);
    output.classList.toggle('is-fail', passed === false);
    outputChip.classList.toggle('chip-green', passed === true);
    outputChip.classList.toggle('chip-red', passed === false);
    outputChip.textContent = passed === true ? 'PASS ✓' : passed === false ? 'FAIL' : 'Error';
    outputText.textContent = lastOutput;
  };

  const runChecker = async () => {
    if (!editor || !runBtn || running) return;
    running = true;
    runBtn.disabled = true;
    editor.readOnly = true;
    runBtn.innerHTML = `${icon('play')} Running…`;
    if (runState) runState.textContent = 'Running the checker in a fresh scratch directory…';
    try {
      const res = await fetch('../api/check', {
        method: 'POST',
        cache: 'no-store',
        headers: { 'Content-Type': 'application/json', 'X-Lab-Request': 'check' },
        body: JSON.stringify({ id: ex.id, source: editor.value }),
      });
      let data = null;
      try {
        data = await res.json();
      } catch (_err) {
        data = null;
      }
      if (!res.ok || !data || !data.ok) {
        const msg = (data && data.error) ? data.error : `The checker request failed (HTTP ${res.status}).`;
        showOutput(null, msg);
        toast(msg, 'error');
        if (runState) runState.textContent = '';
        return;
      }
      const text = typeof data.output === 'string' ? data.output : '';
      showOutput(Boolean(data.passed), text);
      if (data.passed) {
        store.setExercisePassed(mod.id, selected, true, 'checker');
        toast(`PASS — ${ex.id} marked as passed ✓`);
        notify();
        refreshMetaUi();
        if (runState) runState.textContent = 'PASS — saved to workspace/ and marked as passed.';
      } else {
        if (runState) runState.textContent = 'Not passing yet — read the checker output below and try again.';
        toast('Not passing yet — see the checker output.', 'warn');
      }
    } catch (err) {
      const msg = `Could not reach the local checker. Is ./start.sh still running? (${err.message})`;
      showOutput(null, msg);
      toast('Could not reach the local checker — is the server still running?', 'error');
      if (runState) runState.textContent = '';
    } finally {
      running = false;
      runBtn.disabled = false;
      editor.readOnly = false;
      runBtn.innerHTML = `${icon('play')} Run checker`;
    }
  };

  if (runBtn) {
    runBtn.addEventListener('click', () => { void runChecker(); });
  }
  if (editor) {
    editor.addEventListener('keydown', (event) => {
      if ((event.ctrlKey || event.metaKey) && event.key === 'Enter') {
        event.preventDefault();
        void runChecker();
      }
    });
  }
  if (starterBtn && editor) {
    starterBtn.addEventListener('click', async () => {
      if (!window.confirm('Replace the editor with the blank starter template? Your saved answer.sh only changes when you press Run checker.')) return;
      try {
        const res = await fetch(`../exercises/${ex.id}/answer.sh`, { cache: 'no-store' });
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        editor.value = await res.text();
        if (runState) runState.textContent = 'Starter template loaded — press Run checker to save it and grade it.';
        editor.focus();
      } catch (err) {
        toast(`Could not load the starter template (${err.message}).`, 'error');
      }
    });
  }
  const copyOutput = detail.querySelector('[data-copy-output]');
  if (copyOutput) {
    copyOutput.addEventListener('click', async () => {
      const ok = await copyText(lastOutput);
      toast(ok ? 'Copied the checker output.' : 'Clipboard unavailable — select the output and copy it manually.', ok ? 'info' : 'warn');
    });
  }

  const sol = detail.querySelector('[data-solution]');
  if (sol) {
    let loaded = false;
    let solutionCode = '';
    sol.addEventListener('toggle', async () => {
      if (!sol.open || loaded) return;
      loaded = true;
      const body = sol.querySelector('.disclosure-body');
      try {
        const res = await fetch(`../exercises/${ex.id}/solution.sh`, { cache: 'no-store' });
        if (!res.ok) throw new Error(`HTTP ${res.status}`);
        solutionCode = await res.text();
        body.innerHTML = solutionBlock(ex, solutionCode);
        const copyBtn = body.querySelector('[data-copy-solution]');
        if (copyBtn) {
          copyBtn.addEventListener('click', async () => {
            const ok = await copyText(solutionCode);
            toast(ok ? 'Copied the reference solution.' : 'Clipboard unavailable — select the code and copy it manually.', ok ? 'info' : 'warn');
          });
        }
      } catch (err) {
        body.innerHTML = `<p class="muted">Could not load the reference solution (${esc(err.message)}).</p>`;
      }
    });
  }
}

export function exerciseListFor(mod, manifest) {
  // helper used by overview pages: exercises sorted by num
  return mod.exercises.map((id) => manifest.exercises[id]).filter(Boolean);
}

export { DIFF_ORDER, diffChip };
