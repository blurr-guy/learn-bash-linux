<p align="center">
  <img src="app/favicon.svg" alt="Unix & Bash Lab logo" width="80" height="80">
</p>

<h1 align="center">Unix &amp; Bash Lab</h1>

An interactive, fully offline lab that takes you from **"what is a terminal?"** to **writing
safe, well-tested automation scripts** — plus the C environment and process topics.

- **38 topic modules** across Unix Foundations, Bash Scripting, and The C Environment
- **7 capstone projects** and **3 final exams**
- Every module has **Learn** (Markdown lessons on disk) and **Practice** (quizzes + hands-on
  exercises graded by real Bash checkers)
- **In-browser checker**: write your script on the exercise page and press **Run checker**
- **100% local**: no accounts, no CDN, no telemetry, no build step, no third-party JS

> **Status — complete.** The lab is built and verified:
>
> | Stage | State |
> |---|---|
> | Curriculum, stack, folder layout, exercise format | **done** |
> | App shell, local server, data generator, `check` runner, test suite | **done** |
> | All 38 modules with lessons, quizzes and checked exercises | **done** |
> | 7 capstones, 3 final exams, reference, documentation, final QA | **done** |
> | Polish: full-width layout, warm dark/sand themes, in-browser checker, beginner onboarding | **done** |
>
> **Final QA report:** [docs/FINAL_REPORT.md](docs/FINAL_REPORT.md) — URL, coverage, test
> results, browser QA notes and screenshots.
>
> Final content: **38 modules** in Parts A–C, **228 lesson sections**, **343 quiz questions**,
> **229 Bash-graded exercises**, **236 reference commands**, **7 capstones** with briefs,
> starter folders, rubrics and saved checklists, and **3 final exams** (29 questions each:
> 60 auto-graded marks + 40 written marks). Run `./tests/run-all.sh` to verify everything on
> your machine.

---

## 1. Quick start

**You need** Linux, macOS, or Windows + WSL with **Bash 4+** and **Python 3.10+**. That is it
for starting the lab — the exercise checkers use standard command-line tools that are already
present on almost every Linux/WSL/macOS system.

```bash
# 1. Get the folder (clone your repository, or unzip the download)
git clone <your-repo-url> learn_bash
cd learn_bash

# 2. Start the lab
./start.sh
```

That is the whole setup. On first run `./start.sh`:

1. creates `workspace/` with your 229 exercise sandboxes (later runs keep your answers),
2. starts a local server at `http://127.0.0.1:8000/app/` (localhost only),
3. opens the lab in your browser when a desktop is available.

Then pick a module, open an exercise, type your script in the editor and press **Run checker**.
No internet connection is needed at any point.

```bash
./start.sh --no-open     # don't launch a browser
PORT=8080 ./start.sh     # start looking for a free port at 8080 instead of 8000
```

<details>
<summary>Optional: check your tools before you begin</summary>

`./setup-check.sh` lists every tool used by the lessons and exercises and tells you what to
install. Required for the lab itself: `bash` 4+ and `python3` 3.10+. Exercises also use:

`jq`, `awk`, `sed`, `grep`, `tar`, `gzip`, `bzip2`, `xz`, `zip`, `unzip`, `file`, `stat`, `diff`,
`comm`, `find`, `xargs`, `curl`, `rsync`, `gcc`, `make`, `perl`, `tree`, `column`

Optional extras: `shellcheck` (linting in module 29 and the test suite), `gdb` (module 37),
`valgrind` (module 36), `at` (module 17), `cal` and `info` (module 01). The lessons mark
optional examples, and no checker requires these tools.

</details>

> **Windows users:** install **WSL 2 with Ubuntu** (`wsl --install -d Ubuntu` in an admin
> PowerShell, then reboot). Keep this repository inside the Linux filesystem (for example
> `~/learn_bash`), **not** under `/mnt/c/...` — file permissions, line endings, and speed are
> all better there. Run everything from the Ubuntu terminal.
>
> **macOS users:** the built-in Bash is 3.2 and `sed`, `awk`, `date`, `stat` are BSD variants.
> Lessons flag every place where that matters with a `GNU vs BSD` callout. The module 01
> exercises use GNU `date -u -d '…'`, which the BSD `date` on macOS does not accept, so install
> GNU coreutils for the full experience:
>
> ```bash
> brew install bash coreutils gnu-sed gawk findutils gnu-tar grep
> ```
>
> Then either put Homebrew's `gnubin` directories first on `PATH`, or call the GNU tools by
> their `g` names (`gdate -u -d '2026-12-19' '+%A'`, `gsed`, `gawk`, `grep`/`ggrep`). The
> reference solutions use plain `date`, so on macOS run the exercises with the `gnubin`
> directory on `PATH` (see `brew info coreutils`), or use WSL 2 / a Linux container.

---

## 2. Using the site

1. **Home** shows your **Continue learning** card (resumes the exact lesson, quiz, exercise, capstone or exam you last opened), your overall dashboard, and how the lab works. Part A/B/C module listings live on the **Modules** page; capstones and exams have their own pages.
2. Pick a module (start with **01 · Unix, the shell and help**) → **Learn**.
3. Read the sections in order and run every example in your own terminal. Lessons follow
   *why → how → example with expected output → common mistakes → cheat sheet*.
4. At the end of the lesson click **"I've read this, take me to practice"**.
5. **Practice → Quiz**: answer the questions, read the explanation for each one, retry to
   improve your score.
6. **Practice → Exercises**: read the prompt, write your script in the editor on the page and
   press **Run checker** (or `Ctrl`/`⌘` + `Enter`).

   - The checker runs your script in a throwaway copy of the exercise data and prints
     `PASS` / `FAIL` for each requirement. On failure it tells you what was expected.
   - A `PASS` marks the exercise as passed automatically and saves your script to
     `workspace/<module>/<exercise>/answer.sh`.
   - Three progressive hints are available in the exercise page (use them before the
     solution). A reference solution is available under **Show reference solution** *after*
     you have attempted the exercise.
   - Prefer a terminal? The same checker runs from the lab folder with
     `./check <module>/<exercise>`, and **Sync terminal results** in the exercise page or
     Settings imports those PASSes into your dashboard.
7. Check **Results**, then go to the **Next module**.
8. Finish a part with its **Final Exam** (A, B or C), then tackle the **Capstones**.
   - **Capstones** (`#/capstones`) have a brief, starter folder, deliverables, rubric and a
     self-check checklist saved in your browser; copy the starter into `workspace/capstones/`.
   - **Final exams** (`#/exams`) are 29 questions each. Sections A–C are auto-graded on submit;
     written answers reveal model answers and marking points. Your best score and attempt count
     are kept, and you can retake an exam at any time.
   - **Results** shows your progress plus Part D: capstone checklist completion and exam
     best scores.

**Appearance & support** — **Settings** lets you switch between the dark terminal theme and
the warm sand light theme, export/import progress, and find the **Support this project**
card with a link to support us on GitHub.

**Where your files live**

| What | Where |
|---|---|
| Your exercise answers | `workspace/<module>/<exercise>/answer.sh` |
| Throwaway output from checkers | `workspace/.check/` (safe to delete) |
| Terminal check results | `workspace/.lab-results.json` |
| Lesson sources | `content/<module>/*.md` |
| Exercise definitions & solutions | `exercises/<module>/<exercise>/` |
| Fake datasets | `data/` |
| Browser progress | `localStorage` (export/import JSON from **Settings**) |

Nothing you do in the lab touches files outside this repository. `reset-lab.sh` only ever
recreates `workspace/` and refuses to run if the path does not resolve inside the lab.

**Useful commands**

| Command | What it does |
|---|---|
| `./start.sh` | prepare `workspace/` if needed, start the local server (with in-browser checker) and open the lab |
| `./start.sh --no-open` | start the server without opening a browser |
| `./check <module>/<exercise>` | grade one exercise from the terminal |
| `./check --list` | list all exercises |
| `./reset-lab.sh` | recreate `workspace/` from scratch (answers reset to templates) |
| `./reset-lab.sh --keep-answers` | refresh the sandbox while keeping your `answer.sh` files and terminal results |
| `./setup-check.sh` | optional diagnostic: show which lab tools are installed |
| `./tests/run-all.sh` | full self-test: reference solutions pass, wrong/empty solutions fail, ShellCheck, lesson examples, data integrity |
| `bash scripts/build-manifest.sh` | regenerate `app/manifest.js` after editing lessons or exercises |
| `python3 -m http.server 8000` | plain static server (no in-browser checker; terminal workflow only) |

---

## 3. How to study (what to do each day)

- **One module per sitting** (45–90 minutes). Do not skip Learn to jump to the quiz.
- **Type the commands; do not copy-paste.** Muscle memory is most of the battle.
- **Predict before you run.** Every example in a transcript shows the expected output; cover it,
  guess, then run.
- **Break things on purpose** in `workspace/` — that is what it is for.
- **Do the Challenge exercise** of each module; it is where the ideas combine.
- **Review with the cheat sheet and common-mistakes section** at the end of each module. Try the
  checkpoints again from memory a day or two later.
- **Checkpoint:** Part A ends with **Final Exam A**, Part B with **Final Exam B**, Part C with
  **Final Exam C**. Capstones C1–C7 are open-ended projects with rubrics; C7 is your own
  project spec, which you write yourself and then build.

Suggested pace at one module per day (about 6 weeks):

| Week | Modules |
|---|---|
| 1 | 01–04 (shell, filesystem, files & links, globbing & quoting) |
| 2 | 05–08 (permissions, streams, pipes, find & grep) |
| 3 | 09–12 (regex, sed, awk, perl) |
| 4 | 13–15 (processes, archives & transfer, system info) |
| 5 | 16–18 (environment & packages, scheduling, networking) → **Final Exam A** |
| 6 | 19–22 (first script, variables, parameter expansion, input & args) |
| 7 | 23–26 (conditionals, loops, arrays, functions) |
| 8 | 27–30 (traps, advanced I/O, debugging, safety & style) |
| 9 | 31–33 + **Final Exam B** (real data, networking scripts, security scripts) |
| 10 | 34–38 + **Final Exam C** (C environment) |
| 11+ | Capstones C1–C7 |

---

## 4. What is in the lab

**Part A — Unix Foundations (01–18)**

| # | Module id | # | Module id |
|---|---|---|---|
| 01 | `01-unix-shell-and-help` | 10 | `10-sed-stream-editor` |
| 02 | `02-filesystem-and-paths` | 11 | `11-awk-text-processing` |
| 03 | `03-files-inodes-and-links` | 12 | `12-perl-for-text` |
| 04 | `04-globbing-and-quoting` | 13 | `13-processes-and-jobs` |
| 05 | `05-permissions-and-users` | 14 | `14-archives-and-transfer` |
| 06 | `06-streams-and-redirection` | 15 | `15-system-info-and-disks` |
| 07 | `07-pipes-and-filters` | 16 | `16-path-environment-and-packages` |
| 08 | `08-finding-and-searching` | 17 | `17-scheduling-and-boot` |
| 09 | `09-regular-expressions` | 18 | `18-networking-tools` |

**Part B — Bash Scripting (19–33)**

| # | Module id | # | Module id |
|---|---|---|---|
| 19 | `19-first-script` | 27 | `27-exit-codes-and-traps` |
| 20 | `20-variables-and-expansion` | 28 | `28-advanced-io` |
| 21 | `21-parameter-expansion` | 29 | `29-debugging` |
| 22 | `22-input-and-arguments` | 30 | `30-script-safety-and-style` |
| 23 | `23-conditionals` | 31 | `31-real-data-csv-logs-json` |
| 24 | `24-loops` | 32 | `32-networking-from-scripts` |
| 25 | `25-arrays` | 33 | `33-security-and-sysadmin-scripts` |
| 26 | `26-functions` | | |

**Part C — The C Environment (34–38)**

`34-c-vi-and-gcc` · `35-c-projects-and-make` · `36-c-memory-management` ·
`37-c-libraries-and-gdb` · `38-c-processes-and-signals`

**Part D — Capstones & Final Exams**

C1 Backup with rotation & logging · C2 Log analyzer report · C3 Bulk file organizer/renamer ·
C4 System health monitor · C5 Menu-driven CLI · C6 Todo manager in pure Bash ·
C7 Your own project spec + rubric · Final Exams A, B, C.

Every module contains: Markdown lessons (`content/`), a quiz with explanations
(`quizzes/`), and at least six exercises across Easy / Medium / Hard / Challenge with
three progressive hints, a reference solution, and a Bash checker (`exercises/`).

---

## 5. Repository layout

```
learn_bash/
├── README.md                       ← you are here
├── LICENSE                         MIT
├── CONTRIBUTING.md
├── start.sh                        prepare workspace, serve the lab, open the browser
├── setup-check.sh                  optional tool check
├── reset-lab.sh                    rebuild workspace/ safely
├── check                           ./check <module>/<exercise>
├── docs/
│   ├── CURRICULUM.md               objectives, prerequisites, module map
│   ├── DESIGN.md                   theme, components, accessibility
│   ├── AUTHORING.md                how lessons/quizzes/exercises are written
│   └── FINAL_REPORT.md             QA results and screenshots
├── app/                            zero-build web app (index.html, js/, styles/)
├── content/<module-id>/NN-*.md     lessons
├── quizzes/<module-id>.json        quiz questions
├── exercises/<module-id>/exNN/     exercise.json, answer.sh, solution.sh, check.sh
├── expected/<module-id>/exNN.out   expected checker output
├── data/                           deterministic fake datasets
├── scripts/                        serve.py, generate-data.sh, gen_data.py,
│                                   build-manifest.sh, lib/checklib.sh
├── workspace/                      your sandbox (generated automatically; safe to reset)
├── capstones/                      C1–C7 briefs, starters, rubrics
├── assessments/                    final exams A, B, C
├── glossary.md, cheatsheet.md, thinking-like-a-shell-scripter.md
└── tests/run-all.sh                the lab's own test suite
```

All data in `data/` is **fake**: documentation IP ranges only (`192.0.2.0/24`,
`198.51.100.0/24`, `203.0.113.0/24`), `example.com` addresses, invented people and logs.

---

## 6. Troubleshooting

| Symptom | Fix |
|---|---|
| `./start.sh: Permission denied` | `chmod +x start.sh setup-check.sh reset-lab.sh check tests/run-all.sh` |
| I don't want the browser to open automatically | `./start.sh --no-open`, then open the printed `http://127.0.0.1:<port>/app/` URL yourself |
| Port 8000 already in use | `PORT=8080 ./start.sh` |
| No editor or **Run checker** button on the exercise page | launch with `./start.sh` (not a plain static server); the checker needs `scripts/serve.py` |
| `python3: command not found` | Debian/Ubuntu: `sudo apt install python3`; macOS: `brew install python` |
| Lesson examples fail on macOS (`date: illegal option -- d`) | BSD tools differ; see the `GNU vs BSD` callouts, install GNU coreutils with Homebrew and put its `gnubin` directory first on `PATH` (see §1) |
| Lesson examples fail on other systems | run `./setup-check.sh`; optional examples (`cal`, `info`) are marked as optional and never graded |
| `$'\r': command not found` | your script has Windows line endings — `sed -i 's/\r$//' file` (taught in module 29) |
| `./check` says `FAIL` but output "looks right" | read each check line; trailing spaces, sort order, and header lines matter (by design) |
| Exercise broken / sandbox messed up | `./reset-lab.sh` (or `./reset-lab.sh --keep-answers` to keep your answers) |
| Optional tool missing in tests | install it (see §1); tests print `SKIP` with a reason |

---

## 7. License

MIT — see [`LICENSE`](LICENSE).

Made with purpose ♡  
by **Blurr Guy**.
