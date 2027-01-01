# Unix & Bash Lab — Final Report

**Status:** complete — all four stages plus the final polish pass are built, verified, and
browser-tested. The lab is fully offline and starts with one command.

## URL and quick start

The lab is a zero-build, fully offline static app in `app/`, served from the repository root:

```bash
git clone <your-repo-url> learn_bash
cd learn_bash
./start.sh
# → http://127.0.0.1:8000/app/
```

On first run `./start.sh` creates the 229-exercise `workspace/` sandbox automatically (later
runs preserve existing answers), starts the local server on `127.0.0.1` only, and opens the lab
in the default browser when a desktop is available. Use `./start.sh --no-open` or set
`NO_BROWSER=1` to skip opening a browser, or `PORT=8080 ./start.sh` to start looking for a free
port at 8080. No CDN, account, telemetry, or network access is used.

The local server (`scripts/serve.py`, Python standard library only) also exposes a
loopback-only checker API for the in-browser exercise editor:

- `GET /api/health` → `{"ok": true, "api": 1}`
- `GET /api/answer?id=<module>/<exNN>` → current `workspace/.../answer.sh` (or starter template)
- `POST /api/check` with `{id, source}` and `X-Lab-Request: check` → saves
  `workspace/<module>/<exNN>/answer.sh` and runs `scripts/lib/run_check.sh <id> answer.sh
  --record --timeout 15` in a scratch directory, returning `{ok, id, passed, output}`.

The API accepts loopback clients only, validates `Host`, exercise ids
(`^[a-z0-9-]+/ex\d{2}$`) and path containment, caps request bodies at 200 KB, serialises checker
runs, and caps/truncates output. Serving the app with a plain static server still works: the
exercise page falls back to the `./check` terminal workflow and manual marking.

## Final polish changes

- **Full-width layout and larger type.** The main `.wrap` now fills the viewport edge to edge with
  fluid gutters (no centred 1180 px cap), the grid/doc/quiz containers expand with it, and the
  root font size is 106.25% for easier reading.
- **Warm bash dark theme and warm sand light theme.** The default dark theme uses background
  `#17120F`, surface `#241B15`, primary accent `#E8D2A6`, secondary accent `#F6ECC9`, text
  `#FFF5E5` and borders `#57412C`. The light theme uses the warm sand palette based on `#E8D2A6`
  with light surfaces and dark text. The theme toggle and Settings radio buttons switch themes
  immediately, persist in `localStorage`, and keep `meta[name="theme-color"]` in sync.
- **In-browser exercise editor and checker.** Opening an exercise while served by `./start.sh`
  shows a monospace editor loaded from `workspace/<id>/answer.sh` (or the starter template), a
  **Run checker** button (`Ctrl`/`⌘` + `Enter`), a **Starter** reset button, and an output panel
  styled for PASS/FAIL with a copy button. A `PASS` marks the exercise automatically with
  `source: "checker"`, updates the chip, status row, sidebar checkmark and passed count in place,
  and persists across reload. When the page is served statically (no checker API), it shows the
  `./check` command with a copy button and manual marking still works.
- **Beginner onboarding.** `./start.sh` auto-prepares/repairs `workspace/` (with
  `--keep-answers` semantics), prints a short banner with the URL and stop hint, and opens the
  browser by default. No separate setup, checker, or reset step is required before learning.
- **Branding and footer.** A visible **“Made with purpose ♡ / by Dhakad Labs”** footer closes every page (hidden in
  print). All source-note, institution, exam-paper and programme-code references were removed
  from content, capstones, exams, manifest metadata, quizzes, docs and app copy. The separate
  `notes/` source folder was accidentally removed during that pass and has been restored
  intact from the original downloads (15 PDFs); `docs/NOTES_ANALYSIS.md` remains removed. The
  explicit identifier scan on the lab is clean.
- **Settings support card.** Settings includes a **Support this project** card inviting visitors
  to “support us on GitHub”, with a `Support us on GitHub` button that opens in a new tab with
  `rel="noopener noreferrer"`. The target is `SUPPORT_URL = 'https://github.com/'` in
  `app/js/pages.js`; change that constant to the project repository or sponsors page when known.

## Coverage

| Area | Delivered |
|---|---|
| Modules | **38** — Part A Unix Foundations `01–18`, Part B Bash Scripting `19–33`, Part C The C Environment `34–38` |
| Lesson sections | **228** — 6 sections per module (why-before-how, verified transcripts, common mistakes, cheat sheet, exam tips) |
| Quiz questions | **343** — mixed MCQ, true/false, multi-select, fill, output-prediction and ordering questions |
| Graded exercises | **229** — Easy ≥1, Medium ≥2, Hard ≥2, Challenge ≥1 per module; exactly 3 hints, reference solution, and Bash checker per exercise |
| Command reference | **236** commands across 17 categories, each linked to its teaching module |
| Capstones | **7** (`C1–C7`) — brief, starter folder, deliverables, weighted rubric, saved self-check checklist |
| Final exams | **3** (`A`, `B`, `C`) — 29 questions each: 60 auto-graded marks + 40 written marks with model answers; 60% pass mark |
| Supporting pages | Home dashboard, Modules, Lesson reader, Practice (Quiz + Exercises with in-browser checker), Results, Command Reference, Cheat Sheet, Glossary, Guide, Settings (theme/export/import/reset/support), quick search (`Ctrl+K` / `/`), site footer |

Authored content is in `content/` (lessons), `quizzes/`, `exercises/` (prompt, hints, solution,
checker), `capstones/`, `assessments/` and `reference/commands.json`. The deterministic fixtures
in `data/` are regenerated byte-for-byte by `bash scripts/generate-data.sh`
(`LC_ALL=C`, `TZ=UTC`; documentation/test address ranges `192.0.2.0/24`,
`198.51.100.0/24`, `203.0.113.0/24`, `example.com`).

## Test results

Final run on the completed repository:

| Check | Result |
|---|---|
| `./tests/run-all.sh` | **699 passed, 0 failed, 0 skipped — RESULT: PASS** |
| Lesson transcript verification | 329 blocks verified (1218 commands), 8 skipped with documented reason, 1 display-only block |
| `python3 scripts/validate_lab.py` | **7/7 checks passed** (required files, executable scripts, JSON parse, placeholder scan, local Markdown links, lesson structure, no machine-specific paths) |
| `bash scripts/build-manifest.sh --check` | `app/manifest.js`, `app/search-index.js`, `docs/CURRICULUM.md` up to date (included in suite) |
| ShellCheck (0.12.0, `-x`) | clean across `scripts/`, `exercises/`, `tests/` and root scripts |
| `data/` freshness | fresh `scripts/generate-data.sh` output matches `data/` with `diff -r` clean |
| Repository size | **~13 MB** excluding the student sandbox (~18 MB including `workspace/`; screenshots ~1.3 MB) — under the 30 MB target |
| Local server | `http://127.0.0.1:8000/app/` → HTTP 200; `GET /api/health` → `{"ok": true, "api": 1}` |

The suite verifies, for every exercise, that the reference solution passes, the blank template
fails, and a wrong answer fails. The lab sandbox was reset with `./reset-lab.sh` (229 exercise
sandboxes, 30 fixture copies); `workspace/` starts from pristine templates and has no
`.lab-results.json`.

## Browser QA

Tested in the in-app Chromium browser against the running local server, plus a headless Chromium
CDP pass for screenshots:

- **In-browser checker:** opening `01-unix-shell-and-help/ex01` showed the editor loaded from
  `workspace/`. Submitting the blank template produced FAIL output with check-by-check feedback
  and left the exercise unmarked. Loading the reference solution and pressing **Run checker**
  produced `PASS ✓`, showed all 7/7 checks, auto-marked the exercise as `PASSED ✓ VIA CHECKER`
  (`source: "checker"`), updated the sidebar state and the passed count in place, and persisted
  after reload. The **Starter** button restored the blank template; the `Ctrl`/`⌘` + `Enter`
  shortcut handler was exercised with a dispatched key event because the hidden desktop window
  does not deliver native key presses to the in-app tab. Saving and checking wrote
  `workspace/01-unix-shell-and-help/ex01/answer.sh` and `.lab-results.json` as expected.
- **Static fallback:** serving the same repository with `python3 -m http.server` (no API) showed
  the terminal command hint instead of the editor, and manual **Mark as passed** still worked.
- **API security:** manual HTTP checks returned `403` for a bad `Host` header and for a POST
  missing `X-Lab-Request: check`, `404` for a path-traversal/traversal-like exercise id, and
  `200` for valid health, answer and check requests.
- **Themes:** toggling to light sets `data-theme="light"`, the warm sand background `#E8D2A6`,
  and updates `meta[name="theme-color"]`; toggling back restores dark `#17120F`. Settings radio
  pills and the status-bar theme indicator stay in sync.
- **Footer and sanitisation:** **“Made with purpose ♡ / by Dhakad Labs”** was present on 13 key routes (Home,
  Modules, Module overview, Learn, Quiz, Exercises, Results, Reference, Capstones, Final exams,
  Settings, Cheat Sheet, Glossary). A text scan of those routes for removed source-note, institution,
  exam-paper and programme-code identifiers returned no hits.
- **Settings:** the **Support this project** card renders with a “Support us on GitHub” link
  (`https://github.com/`, `target="_blank"`, `rel="noopener noreferrer"`). Export/Import/Reset
  and terminal sync remain intact.
- **Core flow (earlier QA):** Home → Modules → Module overview → Learn (mark read, soft-unlock
  practice) → Practice quiz (completed 12/12 with instant feedback and review) → Exercise detail
  (hints, reference solution, copy buttons, mark/unmark, terminal sync) all worked; tab counts
  updated immediately.
- **Reference, search and docs pages:** Command Reference rendered all 236 commands, free-text
  filter (`chmod` → 1 result) and category filter (`C toolchain` → 25 results) worked; `Ctrl+K`
  search palette results for `trap` span modules, exercises, commands, lessons and quizzes;
  Cheat Sheet, Glossary and Guide pages render full content.
- **Part D:** Capstone hub/detail pages show brief, rubric, starter folder, deliverables, linked
  modules and checklist; checklist progress (`3/10`, 30%) persists across reload with ARIA
  `progressbar` values. Final Exam A grades objective sections (60/60), shows per-question
  feedback and written model answers, retake resets inputs, a wrong retake keeps the best score
  and reports the previous best; Results shows Part D capstone/exam summaries alongside the
  38-module table.
- **Bugs found and fixed during QA:**
  - Exam objective legends showed `Qundefined`; question numbers are now passed through.
  - Exam document titles were duplicated; titles now come from the exam data.
  - Retake cleared the submit bar; the bar is preserved and reattached.
  - Previous-best on a retake used stale load-time state; it now reads current stored state.
  - Capstone brief header displayed a literal `${esc(c.dir)}/brief.md`; it now interpolates
    the real path.
  - Capstone detail page overflowed horizontally on narrow screens because grid children
    ignored available width; `.cap-main` now uses a `minmax(0, 1fr)` track with constrained
    children, so code blocks and rubric tables scroll inside their own containers.
- **Responsive:** all 16 key routes were exercised in a 390 px-wide mobile viewport with no
  horizontal page overflow (desktop at ~1296 px also has none); mobile home was recaptured at
  390 px in the warm sand light theme.
- **Accessibility / Lighthouse:** Home, Settings and the exercise editor with the checker panel
  each score **1.00 Accessibility, 1.00 Best Practices, 1.00 SEO** with no failures; earlier QA
  recorded the same scores for module overview, lesson, Final Exam A and Command Reference.
- **Console/network:** no application JavaScript exceptions. The only console message is the
  expected 404 for the optional `workspace/.lab-results.json` probe before a checker has
  recorded any result (it is created on the first pass).

## Screenshots

Captured from the running app on 2026-12-20 (desktop 1281×869 viewport, mobile 390×869; demo
progress stored in the browser's `localStorage`):

| Screenshot | Shows |
|---|---|
| ![Home (dark) — hero, stats and dashboard](screenshots/home-dark.jpg) | **Home (dark)** — hero with `./start.sh` terminal, live stats and dashboard |
| ![Home — Part D cards](screenshots/home-part-d.jpg) | **Home Part D** — 7 capstone cards and 3 final exam cards with progress |
| ![Capstone detail and checklist](screenshots/capstone-detail.jpg) | **Capstone 1 detail** — brief, deliverables, modules and saved self-check checklist (3/10, 30%) |
| ![Final Exam A result](screenshots/exam-result.jpg) | **Final Exam A result** — PASS 60/60 with best kept, attempts and per-question review |
| ![Results Part D summary](screenshots/results.jpg) | **Results** — module table plus Part D capstone checklist and exam best-score summary |
| ![Command Reference](screenshots/reference.jpg) | **Command Reference** — 236 commands with search and category filters |
| ![Search palette](screenshots/search.jpg) | **Quick search** — `Ctrl+K` palette showing mixed results for `trap` |
| ![Lesson in warm sand light theme](screenshots/light-theme.jpg) | **Warm sand light theme** — lesson reader with TOC, section progress and callouts |
| ![In-browser exercise editor and checker](screenshots/exercise-checker.jpg) | **In-browser checker** — exercise editor, **Run checker**, PASS output and automatic pass mark in the light theme |
| ![Settings support card and footer](screenshots/settings-support.jpg) | **Settings & footer** — warm sand light theme, **Support this project** GitHub card and the “Made with purpose ♡ / by Dhakad Labs” footer |
| ![Mobile home](screenshots/mobile-home.jpg) | **Mobile (390 px)** — responsive Home layout in the light theme |

Full-size files are in [`screenshots/`](screenshots/).

## How to run from scratch

```bash
cd /path/to/learn_bash
./start.sh                # prepares workspace/, serves http://127.0.0.1:8000/app/, opens browser
./start.sh --no-open      # same, without opening a browser
./tests/run-all.sh        # full self-test (699 checks)
python3 scripts/validate_lab.py

# Optional diagnostics / maintenance
./setup-check.sh          # show which required and optional lab tools are installed
./reset-lab.sh            # recreate a pristine workspace/ (answers reset to templates)
./reset-lab.sh --keep-answers   # repair sandbox while keeping your answers and results
```

`./reset-lab.sh` and `./start.sh` only ever create or refresh `workspace/` inside the lab;
`reset_lab.py` refuses to run against a directory that is not the lab. See `README.md` for study
workflow, WSL/macOS notes, troubleshooting and commands.
