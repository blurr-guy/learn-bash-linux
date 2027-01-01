# Design Notes

This document records how the web app is put together: the visual language, the layout and
navigation, the data model in `localStorage`, the accessibility and responsive rules, and the
constraints that keep the lab offline and build-free.

## 1. Principles

1. **Zero build, zero dependencies.** `app/` is plain HTML, CSS and native ES modules. There is
   no bundler, no `node_modules`, no transpiler, no CDN font and no analytics. The only runtime
   is a browser and Python's standard library via `./start.sh` (`scripts/serve.py`).
2. **Content lives on disk, not in the bundle.** Lessons are fetched as Markdown from
   `content/`, quizzes from `quizzes/`, exercises from `exercises/` and the command reference from
   `reference/commands.json` at view time (`cache: 'no-store'`). Editing a lesson only needs a
   page reload; the small generated files `app/manifest.js` and `app/search-index.js` are
   rebuilt with `bash scripts/build-manifest.sh`.
3. **A terminal you can read.** The interface borrows the vocabulary of the thing being taught:
   a prompt-style brand, a vim-like status bar (`NORMAL` / `INSERT` / `PRACTICE` / `RESULTS` …),
   ASCII progress bars (`[███░░░░░░░] 30%`), monospace for anything the student will type.
4. **Learn before practice, but never block the student.** Marking a lesson as read unlocks
   practice *softly*: practice is always reachable, it is simply shown as the natural next step
   after the lesson.

## 2. Visual language

### Themes

The default theme is **dark, "warm bash terminal"**; the alternate is **light, "warm sand / soft
paper"**. Both are defined as CSS custom properties in `app/styles/tokens.css` so every
component switches with a single attribute, `data-theme` on `<html>`.

| Token group | Dark | Light |
|---|---|---|
| Background | warm near-black `#17120F` with faint radial glow and grid | warm sand `#E8D2A6` with a faint light gradient |
| Surfaces | `#241B15`, `#2C2119`, `#35281E` | `#F6ECC9`, `#FFF5E5`, `#E1CB9F` |
| Text | `#FFF5E5` / muted `#BFA88F` | `#241B15` / muted `#5E452B` |
| Accent | sand `#E8D2A6` (secondary `#F6ECC9`) | deep brown `#5B3714` |
| Semantic | amber, red, blue, violet, teal (each with a soft background variant) | darker equivalents with the same meaning |
| Code | `#100C09` with its own token colours (`--syn-*`) | warm cream `#FBF3E0` with darker token colours |

The saved theme is applied by a tiny inline script in `<head>` **before first paint** so a light
theme does not flash dark while the modules load.

Typography uses two system font stacks only: `--font-mono` for code, prompts, commands, pills
and the brand; `--font-prose` for lesson text and UI labels. Type steps are tokens
`--step--2` … `--step-5` with a fluid `clamp()` for the hero.

### Callouts

Lesson Markdown callouts (`:::why`, `:::note`, `:::tip`, `:::warning`, `:::mistake`, `:::tryit`,
`:::exam`, `:::gnu`, `:::checkpoint`, `:::story`) render as `<aside class="callout callout-TYPE"
role="note">` with a small uppercase label and a coloured left border. The colour carries meaning
consistently: `why` accent green, `warning`/`mistake` red/amber, `exam` violet, `gnu` blue, `tip`
teal, `story` neutral.

### Code blocks

- Fenced `bash`, `c`, `make`, `json`, `diff`, `csv`, `console`, … are highlighted by the
  hand-written tokenizer in `app/js/highlight.js` (keywords, builtins, strings, variables,
  numbers, comments) — no external highlighter.
- `transcript` blocks get a terminal-window chrome (three dots), `$ ` prompts in accent colour,
  output lines dimmed. A **Copy** button copies only the command lines (without the `$ `) so the
  student can paste them into a terminal. An `aria-live` toast confirms the copy.

## 3. Information architecture and routing

Hash routing (`#/…`) is used because the site is served as static files with no rewrite rules.
The router in `app/js/main.js` maps paths to page functions:

| Hash | Page | Source |
|---|---|---|
| `#/` | Home: Continue learning card, progress dashboard, how-it-works, guides | manifest + store |
| `#/modules` | Module list grouped by part, with filters and progress | manifest |
| `#/module/:id` | Module overview: objectives, sections, practice steps | `content/<id>/module.json` |
| `#/module/:id/learn/:section` | Lesson reader | `content/<id>/NN-*.md` |
| `#/module/:id/practice/quiz` | Quiz | `quizzes/<id>.json` |
| `#/module/:id/practice/exercises[/:slug]` | Exercise list and detail | `exercises/<id>/exNN/exercise.json` |
| `#/results` | Progress summary, per-part breakdown, export | store + manifest |
| `#/reference` | Command reference (search, category filter, `?cmd=` deep link) | `reference/commands.json` |
| `#/cheatsheet`, `#/glossary`, `#/guide` | Extra pages rendered from Markdown | `cheatsheet.md`, `glossary.md`, `thinking-like-a-shell-scripter.md` |
| `#/capstones`, `#/capstones/:slug` | Capstone hub (checklist progress) and detail page: brief, rubric, starter files, persistent self-check | manifest + `capstones/<slug>/` |
| `#/exams`, `#/exams/:slug` | Final exam hub (best score chips) and detail page: sections, auto-grading, written model answers, retake | manifest + `assessments/<slug>/exam.json` |
| `#/settings` | Theme, export/import progress, reset, terminal sync, support link | store |
| `#/search?q=…` | Full search results (the palette opens with `Ctrl+K` or `/`) | `app/search-index.js` |

Every route change moves focus to `<main>` (or the page heading), updates `document.title`,
updates `aria-current` on the primary navigation, announces the new page in a visually hidden
live region, scrolls to the top, and updates the status bar mode.

**Keyboard shortcuts:** `Ctrl/⌘+K` or `/` opens the search palette (arrow keys, `Enter`, `Esc`);
`t` toggles the theme; `g` then `h` / `m` / `r` / `s` jumps to Home, Modules, Results, Settings.
Shortcuts are ignored while typing in an input, textarea or select.

## 4. Pages

- **Home** — a prompt-style hero (`student@unix-lab:~$ ./start.sh`), a **Continue learning**
  card that resumes the exact lesson, quiz, exercise, capstone or exam last visited (tracked in
  `store.state.last` with the route and label; non-learning pages never overwrite it), overall
  progress, a short "How the lab works" loop, and quick links to reference material. Part A/B/C
  module cards stay on **Modules**; capstones and exams stay on their own pages.
- **Modules** — cards in curriculum order grouped by part, each with number, title, tagline,
  level, minutes, section count, quiz/exercise counts and a progress ring/bar. A filter row
  narrows by part or status (not started / in progress / complete).
- **Module overview** — objectives, prerequisites, the ordered section list with read ticks,
  and two practice cards (Quiz, Exercises). The **"I've read this, take me to practice"**
  button marks the module as learned (soft unlock) and navigates to practice.
- **Lesson reader** — one section per page with a sticky "on this page" rail (desktop), prev /
  next section buttons, a per-section "Mark as read" toggle, and a finish button on the last
  section. Reading progress feeds the module bar.
- **Quiz** — one question at a time; types `mcq`, `multi`, `truefalse`, `fill`, `output`,
  `order` (drag-free: move up/down or click sequence). "Check answer" gives instant feedback
  plus the explanation; the best score and number of attempts are persisted. At the end a
  review lists every question with the student's answer, the correct answer and the
  explanation. Answers may be retried; the best score is kept.
- **Exercises** — a list (difficulty chip, time estimate, pass badge) and a detail pane. The
  detail shows the prompt (Markdown), "Your script must …" requirements, a code editor loaded
  from `workspace/<id>/answer.sh`, and a **Run checker** button (`Ctrl`/`⌘` + `Enter`). Running
  posts the script to the local server (`POST /api/check`), which saves `answer.sh`, runs the
  real Bash checker in a scratch directory, and returns the output. A PASS marks the exercise
  automatically with `source: "checker"`. Three hints are revealed one at a time, and a
  reference solution sits behind **Show reference solution**. The terminal flow remains
  available in a disclosure (`./check <id>` with a copy button) and through **Sync terminal
  results**, which imports `workspace/.lab-results.json`. When the app is served without
  `scripts/serve.py` (for example a plain static server), the editor is replaced by terminal
  instructions and manual marking still works.
- **Results** — overall progress, per-part tables, quiz best scores, passed exercises, recent
  activity, export/import shortcuts, and a Part D summary listing capstone checklist completion
  and final-exam best scores/attempts.
- **Capstones hub and detail** (`partd.js`) — hub cards show level, duration, module count,
  checklist steps and completion state. A detail page loads the Markdown brief, rubric table
  (weights add to 100), starter folder list with a copy command, deliverables and linked
  modules. The self-check panel toggles steps via `store.toggleCapstoneStep` and updates the
  count, progress bar, ARIA value and completion chip live.
- **Exams hub and detail** — hub cards show question/mark mix and best score/pass state. The
  detail page renders instructions, coverage links, objective question types (`mcq`, `multi`,
  `truefalse`, `fill`, `output`) and written questions. On submit it grades objective questions,
  reveals explanations and written model answers/marking points, records the best score with
  `store.recordExam`, keeps previous best and attempts, and offers a retake that clears the form.
- **Settings** — theme choice, export progress as a `.json` download, import from file with
  validation, reset progress (with confirmation), sync terminal results, storage availability
  notice, and a **Support this project** card linking to GitHub. A shared `.site-footer` with
  “Made with purpose ♡ / by Dhakad Labs” closes every page. The main `.wrap` is full-width (fluid gutters) and the root font size is slightly larger for readability.
- **Reference / Cheat sheet / Glossary / Guide** — searchable command cards (synopsis, summary,
  example with copy, link to the teaching module); long-form printable pages rendered by the
  same Markdown renderer, with a print button and print-specific CSS.

## 5. Progress data model (`localStorage`)

Single key: `unixbashlab.v1`. The store in `app/js/store.js` is an `EventTarget` so the shell
(status bar, nav) re-renders on changes.

```json
{
  "version": 1,
  "modules": {
    "01-unix-shell-and-help": {
      "sectionsRead": ["01-why-unix-and-the-shell.md"],
      "learnedAt": "2026-12-19T18:20:00.000Z",
      "quiz": { "best": 10, "total": 12, "attempts": 2, "lastAt": "..." },
      "exercises": { "ex01": { "passed": true, "at": "...", "source": "checker" } }
    }
  },
  "settings": { "theme": "dark" },
  "exams": {
    "final-exam-a": { "best": 46, "total": 60, "attempts": 2, "lastAt": "..." }
  },
  "capstones": {
    "c1-backup-rotation-logging": { "done": [0, 1, 2], "completedAt": null }
  },
  "last": { "moduleId": "01-unix-shell-and-help", "at": "..." }
}
```

- Loading is defensive: unknown or malformed shapes fall back to defaults; if `localStorage` is
  blocked the app still works for the session and shows a notice in Settings.
- Export downloads the JSON; import accepts a file, validates the shape, fills defaults, and
  saves. Import is all-or-nothing and reports what was imported.
- Exercise results store a `source` of `"checker"` (in-browser Run checker), `"terminal"`
  (`workspace/.lab-results.json` via Sync) or `"manual"`.
- Terminal sync merges `workspace/.lab-results.json` (written by `run_check.sh --record`, which
  both `./check` and the in-browser checker call): passed results from the terminal set
  `passed: true` with `source: "terminal"`; they never clear a pass already recorded in the
  browser.
- Module progress formula in `store.js` (`moduleProgress`): average of lesson fraction (30 %,
  sections read or all when `learnedAt` is set), quiz fraction (30 %, best score over total when
  attempted) and exercise fraction (40 %, passed exercises over total). A module is complete
  when the lesson is marked read, the quiz has been attempted, and every exercise is passed.
- Capstone state stores the sorted indices of ticked checklist items and a `completedAt`
  timestamp when all steps are done. Exam state keeps the best auto-graded score, the auto-graded
  total, attempt count and last-attempt time.

## 6. Markdown dialect

`app/js/markdown.js` is a deliberately small, safe renderer:

- Every input is HTML-escaped first; the only raw HTML that survives is what the renderer
  itself emits (plus external links with `rel="noopener noreferrer"`). HTML comments are
  stripped — except the authoring-only `<!-- verify: skip … -->` markers, which never reach the
  output.
- Supports headings, paragraphs, lists (nested, ordered/unordered, task-like checkboxes shown as
  literal `- [ ]` text), blockquotes, tables (pipe-aware splitting that respects `` `code` ``
  spans and `\|` escapes), fenced code with language, inline code/bold/italic/strikethrough,
  links and `#/…` hash links, horizontal rules, and `:::` callout containers.
- Reduces `#` headings inside lessons to `<h2>` so the page title (from `module.json`) is the
  only `<h1>`.
- Provides `stripMarkdown()` for search snippets and the quiz prompt text.

## 7. Accessibility

- Skip link to `#main`; `<main>` is focusable (`tabindex="-1"`) and receives focus on route
  changes. A visually hidden `#route-announcer` (`aria-live="polite"`) announces page names.
- Landmarks: `header.topbar`, `nav[aria-label="Primary"]`, `main`, `footer.site-footer` and
  `footer.statusbar`.
- Every icon-only button has an `aria-label`; the theme button's label describes the action and
  is updated on toggle. Decorative SVGs are `aria-hidden="true"`.
- `aria-current="page"` marks the active nav link, active section in the reader, and the
  selected exercise. Quiz option groups use `role="group"` with labelled inputs; feedback is
  announced through `aria-live`. The exercise editor has an `aria-label`, the run status is an
  `aria-live` region, and the checker output panel appears next to the editor. Hint disclosure
  uses `<details>`-style buttons with `aria-expanded`.
- Visible focus ring (`--ring`, 3px accent halo) on all interactive elements; contrast targets
  WCAG AA for text on both themes (accent-on-dark and ink-green-on-paper were chosen for this).
- Motion: transitions are short and disabled under `prefers-reduced-motion: reduce`. A
  `prefers-color-scheme` note in Settings mentions the theme toggle is manual by design so the
  "terminal" default is predictable.
- Print stylesheet: the top bar, status bar, side rails and buttons are hidden; lesson and
  cheat-sheet content print in black on white with code blocks wrapped.

## 8. Responsive behaviour

- Breakpoints: single column under 720px, two-column home/overview under 960px, full layout
  with sticky reader rail and exercise sidebar at ≥ 1100px.
- The primary navigation collapses into a horizontally scrollable row on narrow screens; the
  search and theme buttons keep icon-only form via `.btn-label` visually hidden below 860px.
- Tables in lessons scroll horizontally inside a wrapper; code blocks scroll horizontally and
  never force the page wider. Long paths and log lines use `overflow-wrap: anywhere` in prose
  and `white-space: pre` in code.
- Tap targets are at least 40×40 px on touch widths; the status bar hides secondary items under
  600px.

## 9. Security and privacy

- No network requests leave `127.0.0.1`. External links in lessons open in a new tab with
  `rel="noopener noreferrer"`.
- All user-supplied text (quiz answers typed by the student) is inserted with `textContent` or
  escaped before rendering; imported progress JSON is treated as data only.
- The server (`start.sh` → `scripts/serve.py`) binds to `127.0.0.1` only and serves the
  repository root so `../content/…` resolves. Static files never execute. The local checker API
  (`GET /api/health`, `GET /api/answer`, `POST /api/check`) accepts requests only from loopback
  clients whose `Host` header names `localhost`/`127.0.0.1`, requires the
  `X-Lab-Request: check` header on POSTs, validates exercise ids against
  `^[a-z0-9-]+/ex\d{2}$`, caps request bodies at 200 KB, and runs the same
  `scripts/lib/run_check.sh` checker as `./check` in a scratch directory with a timeout. It
  sends `Cache-Control: no-store` so edited lessons and styles are picked up on the next reload
  instead of being served stale from the browser cache.
- No cookies, no telemetry, no service worker (so updates are never stale), no third-party
  scripts.

## 10. File map of the app

```text
app/
  index.html            shell: head, topbar, main, statusbar, toast/palette roots
  manifest.js           generated window.LAB_MANIFEST
  search-index.js       generated window.LAB_SEARCH_INDEX
  styles/
    tokens.css          design tokens, dark and light themes
    base.css            reset, typography, layout primitives, print
    components.css      buttons, chips, callouts, code blocks, tables, palette, toast
    pages.css           page-specific layouts (home, modules, reader, practice, results, Part D)
  js/
    main.js             hash router, nav, theme, status bar, shortcuts, boot
    common.js           manifest lookups (module by id, prev/next, crumbs), escaping helpers
    store.js            localStorage progress store + export/import/sync, exam and capstone state
    ui.js               DOM helpers, icons, toasts, clipboard, seeded shuffle
    markdown.js         Markdown renderer + callouts + copy registry
    highlight.js        offline syntax highlighter for bash/c/make/json/text/transcripts
    pages.js            home, modules, results, reference, docs, capstones, exams, settings
    module.js           module overview, lesson reader, practice tabs
    quiz.js             quiz engine (six question types, review, best score)
    practice.js         exercise browser/detail, editor + Run checker, hints, solution
    partd.js            capstone detail (brief, rubric, checklist) and exam engine
    search.js           search index querying, palette, results page
```

## 11. Constraints for future work

- Any new lesson, quiz, exercise or reference entry must pass `scripts/build_manifest.py`,
  `scripts/validate_lab.py` and `tests/run-all.sh`; the authoring rules are in
  [`AUTHORING.md`](AUTHORING.md).
- Styles stay in the four CSS files; new components reuse the existing tokens and `.btn`,
  `.chip`, `.card`, `.callout`, `.codeblock` classes instead of introducing a second visual
  language.
- No new runtime dependencies. If a feature needs data, generate it at build time in Python
  (standard library only) or fetch a content file.
- Keep the repository under roughly 30 MB: fixtures are generated deterministically (≈ 2 MB),
  lessons are plain text.
