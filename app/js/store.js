/* store.js — progress persistence in localStorage (key: unixbashlab.v1).
 *
 * Shape:
 * {
 *   version: 1,
 *   modules: {
 *     "<module-id>": {
 *       sectionsRead: ["01-why", ...],
 *       learnedAt: "ISO" | null,
 *       quiz: { best: 8, total: 10, attempts: 2, lastAt: "ISO" },
 *       exercises: { "ex01": { passed: true, at: "ISO", source: "manual" | "terminal" } }
 *     }
 *   },
 *   settings: { theme: "dark" | "light" },
 *   last: { moduleId, at }
 * }
 */

import { toast } from './ui.js';

const KEY = 'unixbashlab.v1';

function fresh() {
  return { version: 1, modules: {}, exams: {}, capstones: {}, settings: { theme: 'dark' }, last: null };
}

function asObject(v) {
  return v && typeof v === 'object' && !Array.isArray(v) ? v : {};
}

/* Exam results: { "<slug>": { best, total, attempts, lastAt } } */
function cleanExams(raw) {
  const out = {};
  for (const [slug, entry] of Object.entries(asObject(raw))) {
    if (!entry || typeof entry !== 'object') continue;
    out[slug] = {
      best: Math.max(0, Number(entry.best) || 0),
      total: Math.max(0, Number(entry.total) || 0),
      attempts: Math.max(0, Number(entry.attempts) || 0),
      lastAt: typeof entry.lastAt === 'string' ? entry.lastAt : null,
    };
  }
  return out;
}

/* Capstone progress: { "<slug>": { done: [0, 2, ...], completedAt: ISO|null } } */
function cleanCapstones(raw) {
  const out = {};
  for (const [slug, entry] of Object.entries(asObject(raw))) {
    if (!entry || typeof entry !== 'object') continue;
    const done = Array.isArray(entry.done)
      ? Array.from(new Set(entry.done.map(Number).filter((n) => Number.isInteger(n) && n >= 0))).sort((a, b) => a - b)
      : [];
    out[slug] = {
      done,
      completedAt: typeof entry.completedAt === 'string' ? entry.completedAt : null,
    };
  }
  return out;
}

/* Last visited learning location: { moduleId?, route?, kind?, label?, title?, slug?, at? } */
function cleanLast(raw) {
  if (!raw || typeof raw !== 'object' || Array.isArray(raw)) return null;
  const route = typeof raw.route === 'string' && raw.route.startsWith('#/') ? raw.route : null;
  const moduleId = typeof raw.moduleId === 'string' ? raw.moduleId : null;
  if (!route && !moduleId) return null;
  const out = { at: typeof raw.at === 'string' ? raw.at : null };
  if (moduleId) out.moduleId = moduleId;
  if (route) out.route = route;
  if (typeof raw.kind === 'string') out.kind = raw.kind;
  if (typeof raw.label === 'string') out.label = raw.label;
  if (typeof raw.title === 'string') out.title = raw.title;
  if (typeof raw.slug === 'string') out.slug = raw.slug;
  return out;
}

class Store extends EventTarget {
  constructor() {
    super();
    this.state = fresh();
    this.storageAvailable = true;
    this.load();
  }

  load() {
    try {
      const raw = window.localStorage.getItem(KEY);
      if (!raw) return;
      const parsed = JSON.parse(raw);
      if (!parsed || typeof parsed !== 'object') return;
      const base = fresh();
      base.modules = asObject(parsed.modules);
      base.exams = cleanExams(parsed.exams);
      base.capstones = cleanCapstones(parsed.capstones);
      base.settings = { ...base.settings, ...asObject(parsed.settings) };
      if (base.settings.theme !== 'light') base.settings.theme = 'dark';
      base.last = cleanLast(parsed.last);
      this.state = base;
    } catch {
      this.storageAvailable = false;
      this.state = fresh();
    }
  }

  save() {
    try {
      window.localStorage.setItem(KEY, JSON.stringify(this.state));
    } catch {
      this.storageAvailable = false;
    }
    this.dispatchEvent(new CustomEvent('change'));
  }

  emit() {
    this.dispatchEvent(new CustomEvent('change'));
  }

  /* ------------------------------------------------------------ theme */

  get theme() {
    return this.state.settings.theme;
  }

  setTheme(theme) {
    this.state.settings.theme = theme === 'light' ? 'light' : 'dark';
    applyTheme(this.state.settings.theme);
    this.save();
  }

  toggleTheme() {
    this.setTheme(this.theme === 'dark' ? 'light' : 'dark');
    return this.theme;
  }

  /* ----------------------------------------------------- module helpers */

  moduleState(id, create = false) {
    let st = this.state.modules[id];
    if (!st && create) {
      st = { sectionsRead: [], learnedAt: null, quiz: null, exercises: {} };
      this.state.modules[id] = st;
    }
    if (!st) return { sectionsRead: [], learnedAt: null, quiz: null, exercises: {} };
    st.sectionsRead = Array.isArray(st.sectionsRead) ? st.sectionsRead : [];
    st.exercises = asObject(st.exercises);
    return st;
  }

  touchLast(moduleId, info = null) {
    const prev = this.state.last;
    const base = prev && prev.moduleId === moduleId ? prev : {};
    this.state.last = { ...base, ...(info || {}), moduleId, at: new Date().toISOString() };
    this.save();
  }

  /* Remember the exact learning page so Home can offer "Continue learning".
   * Ignored for non-learning pages (home, settings, reference, …). */
  recordVisit(info) {
    if (!info || typeof info !== 'object' || typeof info.route !== 'string') return;
    const prev = this.state.last;
    const same = prev && (
      (info.moduleId && prev.moduleId === info.moduleId && (!info.route || !prev.route || prev.route === info.route)) ||
      (!info.moduleId && prev.route === info.route)
    );
    const next = { ...(same ? prev : {}), ...info, at: new Date().toISOString() };
    if (!('moduleId' in info)) delete next.moduleId;
    this.state.last = cleanLast(next);
    this.save();
  }

  isSectionRead(moduleId, sectionId) {
    const st = this.moduleState(moduleId);
    return Boolean(st.learnedAt) || st.sectionsRead.includes(sectionId);
  }

  markSectionRead(moduleId, sectionId) {
    const st = this.moduleState(moduleId, true);
    if (st.learnedAt) return false;
    if (st.sectionsRead.includes(sectionId)) return false;
    st.sectionsRead.push(sectionId);
    this.touchLast(moduleId);
    return true;
  }

  markLearned(moduleId) {
    const st = this.moduleState(moduleId, true);
    const changed = !st.learnedAt;
    st.learnedAt = st.learnedAt || new Date().toISOString();
    this.touchLast(moduleId);
    this.save();
    return changed;
  }

  recordQuiz(moduleId, score, total) {
    const st = this.moduleState(moduleId, true);
    const prev = st.quiz || { best: 0, total: 0, attempts: 0, lastAt: null };
    st.quiz = {
      best: Math.max(prev.best || 0, score),
      total,
      attempts: (prev.attempts || 0) + 1,
      lastAt: new Date().toISOString(),
    };
    this.touchLast(moduleId);
    this.save();
  }

  setExercisePassed(moduleId, slug, passed, source = 'manual') {
    const st = this.moduleState(moduleId, true);
    if (passed) {
      st.exercises[slug] = { passed: true, at: new Date().toISOString(), source };
    } else {
      delete st.exercises[slug];
    }
    this.touchLast(moduleId);
    this.save();
  }

  exercisePassed(moduleId, slug) {
    return Boolean(this.moduleState(moduleId).exercises[slug]?.passed);
  }

  /* ------------------------------------------------- exam and capstone helpers */

  examState(slug) {
    const st = asObject(this.state.exams)[slug];
    return st && typeof st === 'object'
      ? st
      : { best: 0, total: 0, attempts: 0, lastAt: null };
  }

  recordExam(slug, score, total) {
    if (!this.state.exams || typeof this.state.exams !== 'object') this.state.exams = {};
    const prev = this.examState(slug);
    const entry = {
      best: Math.max(Number(prev.best) || 0, Number(score) || 0),
      total: Math.max(0, Number(total) || 0),
      attempts: (Number(prev.attempts) || 0) + 1,
      lastAt: new Date().toISOString(),
    };
    this.state.exams[slug] = entry;
    this.save();
    return entry;
  }

  capstoneState(slug) {
    const st = asObject(this.state.capstones)[slug];
    return st && typeof st === 'object'
      ? { done: Array.isArray(st.done) ? st.done : [], completedAt: st.completedAt || null }
      : { done: [], completedAt: null };
  }

  toggleCapstoneStep(slug, index, total) {
    if (!this.state.capstones || typeof this.state.capstones !== 'object') this.state.capstones = {};
    const st = this.capstoneState(slug);
    const set = new Set(st.done);
    if (set.has(index)) set.delete(index);
    else set.add(index);
    const done = Array.from(set).sort((a, b) => a - b);
    const allDone = total > 0 && done.length >= total;
    const entry = {
      done,
      completedAt: allDone ? (st.completedAt || new Date().toISOString()) : null,
    };
    this.state.capstones[slug] = entry;
    this.save();
    return entry;
  }

  /* ------------------------------------------------------------ progress */

  moduleProgress(mod) {
    const st = this.moduleState(mod.id);
    const sectionsTotal = mod.sections.length;
    const sectionsRead = st.learnedAt ? sectionsTotal : mod.sections.filter((s) => st.sectionsRead.includes(s.id)).length;
    const secRatio = sectionsTotal ? sectionsRead / sectionsTotal : 0;

    const exTotal = mod.exercises.length;
    const exPassed = mod.exercises.filter((exId) => {
      const slug = exId.split('/')[1];
      return Boolean(st.exercises[slug]?.passed);
    }).length;
    const exRatio = exTotal ? exPassed / exTotal : 0;

    const quizTaken = Boolean(st.quiz);
    const quizBest = st.quiz ? st.quiz.best : 0;
    const quizTotal = st.quiz?.total || mod.quiz.count || 0;
    const quizRatio = quizTaken && quizTotal ? quizBest / quizTotal : 0;

    const pct = Math.round((secRatio * 0.3 + quizRatio * 0.3 + exRatio * 0.4) * 100);
    const complete = Boolean(st.learnedAt) && quizTaken && exTotal > 0 && exPassed === exTotal;
    return {
      sectionsRead, sectionsTotal, learned: Boolean(st.learnedAt), learnedAt: st.learnedAt,
      quizTaken, quizBest, quizTotal, quizAttempts: st.quiz?.attempts || 0,
      exPassed, exTotal, pct, complete,
    };
  }

  overall(manifest) {
    const mods = manifest.modules;
    let pctSum = 0;
    let learned = 0;
    let quizzesTaken = 0;
    let exercisesPassed = 0;
    let totalExercises = 0;
    let completed = 0;
    let nextModule = null;
    for (const mod of mods) {
      const p = this.moduleProgress(mod);
      pctSum += p.pct;
      if (p.learned) learned += 1;
      if (p.quizTaken) quizzesTaken += 1;
      exercisesPassed += p.exPassed;
      totalExercises += p.exTotal;
      if (p.complete) completed += 1;
      if (!nextModule && !p.complete) nextModule = mod;
    }
    const totalModules = mods.length;
    return {
      pct: totalModules ? Math.round(pctSum / totalModules) : 0,
      learned, quizzesTaken, exercisesPassed, totalExercises, completed, totalModules, nextModule,
    };
  }

  /* ------------------------------------------------------ export / import */

  exportJSON() {
    return JSON.stringify(this.state, null, 2) + '\n';
  }

  importJSON(text) {
    let parsed;
    try {
      parsed = JSON.parse(text);
    } catch {
      return { ok: false, error: 'That file is not valid JSON.' };
    }
    if (!parsed || typeof parsed !== 'object' || !parsed.modules || typeof parsed.modules !== 'object') {
      return { ok: false, error: 'That JSON does not look like a Unix & Bash Lab progress export (missing "modules").' };
    }
    const base = fresh();
    base.modules = {};
    for (const [id, raw] of Object.entries(parsed.modules)) {
      if (!raw || typeof raw !== 'object') continue;
      const exercises = {};
      for (const [slug, ex] of Object.entries(asObject(raw.exercises))) {
        if (ex && typeof ex === 'object' && ex.passed === true) {
          exercises[slug] = { passed: true, at: typeof ex.at === 'string' ? ex.at : new Date().toISOString(), source: ex.source === 'terminal' ? 'terminal' : 'manual' };
        }
      }
      base.modules[id] = {
        sectionsRead: Array.isArray(raw.sectionsRead) ? raw.sectionsRead.filter((s) => typeof s === 'string') : [],
        learnedAt: typeof raw.learnedAt === 'string' ? raw.learnedAt : null,
        quiz: raw.quiz && typeof raw.quiz === 'object' ? {
          best: Math.max(0, Number(raw.quiz.best) || 0),
          total: Math.max(0, Number(raw.quiz.total) || 0),
          attempts: Math.max(0, Number(raw.quiz.attempts) || 0),
          lastAt: typeof raw.quiz.lastAt === 'string' ? raw.quiz.lastAt : null,
        } : null,
        exercises,
      };
    }
    base.exams = cleanExams(parsed.exams);
    base.capstones = cleanCapstones(parsed.capstones);
    base.settings = { ...base.settings, ...asObject(parsed.settings) };
    base.settings.theme = base.settings.theme === 'light' ? 'light' : 'dark';
    base.last = cleanLast(parsed.last);
    this.state = base;
    applyTheme(base.settings.theme);
    this.save();
    return { ok: true };
  }

  reset() {
    const theme = this.state.settings.theme;
    this.state = fresh();
    this.state.settings.theme = theme;
    this.save();
  }

  /* ------------------------------------------------------ terminal sync */

  async syncTerminal({ silent = false } = {}) {
    let data;
    try {
      const res = await fetch(`../workspace/.lab-results.json?t=${Date.now()}`, { cache: 'no-store' });
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      data = await res.json();
    } catch {
      if (!silent) toast('No terminal results found yet. Run ./check <module>/<exercise> first, then sync again.', 'warn');
      return { ok: false, synced: 0 };
    }
    if (!data || typeof data !== 'object') return { ok: false, synced: 0 };
    let synced = 0;
    let changed = false;
    for (const [exId, entry] of Object.entries(data)) {
      if (!entry || entry.passed !== true) continue;
      const [moduleId, slug] = exId.split('/');
      if (!moduleId || !slug) continue;
      const st = this.moduleState(moduleId, true);
      const had = Boolean(st.exercises[slug]?.passed);
      const at = typeof entry.at === 'string' ? entry.at : new Date().toISOString();
      if (!had || st.exercises[slug].source !== 'terminal') {
        st.exercises[slug] = { passed: true, at, source: 'terminal', checks: `${entry.passed_checks}/${entry.total_checks}` };
        changed = true;
        synced += 1;
      }
    }
    if (changed) this.save();
    if (!silent) {
      toast(synced > 0 ? `Synced ${synced} passed exercise(s) from the terminal.` : 'Already up to date with your terminal results.');
    }
    return { ok: true, synced };
  }
}

export function applyTheme(theme) {
  const t = theme === 'light' ? 'light' : 'dark';
  document.documentElement.dataset.theme = t;
  const meta = document.querySelector('meta[name="theme-color"]');
  if (meta) meta.setAttribute('content', t === 'light' ? '#E8D2A6' : '#17120F');
  const btn = document.getElementById('theme-btn');
  if (btn) {
    btn.setAttribute('aria-label', `Switch to ${t === 'dark' ? 'light' : 'dark'} theme`);
    btn.title = `Switch to ${t === 'dark' ? 'light' : 'dark'} theme (t)`;
  }
  const st = document.getElementById('status-theme');
  if (st) st.textContent = t === 'dark' ? 'dark ▪' : 'light ☀';
}

export const store = new Store();
