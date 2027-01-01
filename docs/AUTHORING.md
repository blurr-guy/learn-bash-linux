# Authoring Guide

This guide describes every content format the lab uses. If you add a module, lesson, quiz
question, exercise or fixture, follow the formats here — `scripts/build_manifest.py` and
`tests/run-all.sh` enforce most of them automatically.

## 1. Folder map

```text
content/<module-id>/
  module.json              module metadata + ordered section list
  01-slug.md … 06-slug.md  lesson sections
quizzes/<module-id>.json   quiz questions
exercises/<module-id>/exNN/
  exercise.json            task description, requirements, hints, solution note
  answer.sh                starter template copied into workspace/ (comments only)
  solution.sh              reference solution (must pass check.sh)
  check.sh                 Bash checker that grades answer.sh
expected/<module-id>/exNN.out   fixed expected output for checkers that use one
data/                      generated deterministic fixtures (never edit by hand)
reference/commands.json    command reference (categories, commands, module links)
capstones/<slug>/
  capstone.json            id, title, summary, scenario, level, minutes, modules,
                           brief, starterDir, starter[], deliverables[], checklist[], rubric[]
  brief.md                 full project brief rendered on the capstone page
  starter/                 starter files copied into workspace/capstones/<slug>/
assessments/<slug>/exam.json   final exam: metadata, coverage, 4 sections, 29 questions
```

Module ids look like `NN-kebab-case` (`01-unix-shell-and-help`); the number must match `num` in
`module.json`. Exercise folders are `exNN`, numbered without gaps from `ex01`.

## 2. Module metadata — `module.json`

```json
{
  "id": "01-unix-shell-and-help",
  "num": 1,
  "part": "A",
  "title": "Unix, the Shell, and Getting Help",
  "tagline": "One sentence shown on cards and the module header.",
  "level": "Beginner",
  "minutes": 45,
  "objectives": ["At least three measurable outcomes", "…"],
  "prerequisites": [],
  "sections": [
    { "file": "01-why-unix-and-the-shell.md", "title": "Why UNIX? …" }
  ]
}
```

- `part` is `A` (Unix Foundations, 01–18), `B` (Bash Scripting, 19–33) or `C` (The C Environment, 34–38).
- Every `.md` file in the module folder must be listed in `sections`, and every listed file must
  exist. Section files are named `NN-lowercase-slug.md`.
- Each section needs at least 300 characters of real content, at least 3 sections per module.

## 3. Lesson Markdown

The web app renders a deliberately small Markdown dialect (`app/js/markdown.js`):

- Headings `##` and `###` (an `#` heading is shown as `##`; the page title comes from `module.json`).
- Paragraphs, **bold**, *italic*, `inline code`, ~~strikethrough~~, `[links](https://…)` and
  `[hash routes](#/modules)`.
- Fenced code blocks with a language: `bash`, `text`, `transcript`, `c`, `json`, `csv`, `make`,
  `console`, `diff`, `plain`. The highlighter is hand-written and offline.
- Tables with pipe syntax (`| a | b |`); a delimiter row of dashes makes it a table. Escape a
  literal pipe inside a cell as `\|`; pipes inside backtick code spans are kept automatically.
- Ordered and unordered lists (nest by indenting).
- Blockquotes (`> text`).
- Callout containers opened by `:::type "Optional title"` and closed by a line containing only
  `:::`:

  | Type | Tag shown | Use for |
  |---|---|---|
  | `why` | WHY THIS MATTERS | opening of every lesson section: the motivation before the how |
  | `note` | NOTE | background, clarifications, "beyond the basics" |
  | `tip` | TIP | practical habits and shortcuts |
  | `warning` | WARNING | things that can break or bite |
  | `mistake` | COMMON MISTAKE | classic errors with the fix |
  | `tryit` | TRY IT | short safe commands to run right now |
  | `exam` | EXAM TIP | what exam questions ask and how to phrase the answer |
  | `gnu` | GNU vs BSD | Linux/macOS differences |
  | `checkpoint` | CHECKPOINT | self-test questions (answers in the last section) |
  | `story` | BACKGROUND | history or mental-model stories |

- HTML comments `<!-- … -->` are stripped before rendering. The one special form is the
  transcript skip marker described below.
- A lesson section **must not** open or close with the word "Deep dive" or similar filler; the
  builder rejects `TODO`, `FIXME`, `TBD` and lorem ipsum (case-insensitive) anywhere in content.

### Verified transcripts

A fenced block with the info string `transcript` is executed by `tests/verify_lesson_examples.py`:

````markdown
```transcript
$ date -u -d '2026-12-19' '+%A'
Saturday
```
````

Rules:

1. Lines starting with `$ ` are commands (everything after the `$ ` is sent to Bash).
2. Every other line is expected **standard output** of the preceding command. Compare after
   stripping trailing whitespace and trailing blank lines; leading whitespace is significant.
   (GNU `ls` prints one entry per line when its output is captured, so transcripts show that
   form — mention the column layout in prose if it matters on an interactive terminal.)
3. Lines starting with `# ` are notes for the reader and are ignored.
4. A block with **no** `$ ` lines (for example a prompt display such as
   `student@unix-lab:~$ `) is skipped silently as display-only.
5. A block that cannot be reproduced everywhere must carry a skip marker on a line before it:

   ```markdown
   <!-- verify: skip depends on your account, host and open terminals -->
   ```transcript
   $ whoami
   student
   ```
   ```

   The marker applies to the next `transcript` block only, and its reason is required (also
   checked by `scripts/validate_lab.py`). Use it only for genuinely environment-dependent output
   (user/host, installed packages such as `cal`, man-db index, error wording) — not to avoid
   making examples correct.
6. All commands of one block run in **one persistent** `bash --noprofile --norc` session, in a
   fresh empty scratch directory, with `HOME` set to a sibling fake home outside scratch, and:

   ```text
   TZ=UTC LC_ALL=C.UTF-8 LANG=C.UTF-8 SHELL=/bin/bash USER=student LOGNAME=student TERM=dumb
   ```

   Commands therefore must create any files they need (for example with `printf … > hello.txt`)
   and must not rely on your real home directory. Prefer GNU `date -u -d '2026-12-19' …` and
   fixed inputs so outputs are reproducible. `cal` and `info` are optional and may be absent; use
   skip-marked illustrative blocks for them and never require `cal` in an exercise.

Write transcripts from real terminal output on a clean machine, then run
`python3 tests/verify_lesson_examples.py` to prove it.

## 4. Quiz — `quizzes/<module-id>.json`

```json
{
  "module": "01-unix-shell-and-help",
  "title": "… — Quiz",
  "questions": [
    { "id": "q01", "type": "mcq", "topic": "Kernel vs shell",
      "prompt": "Which statement best describes the **kernel**?",
      "options": ["…", "…", "…", "…"], "answer": 1,
      "explanation": "Why the answer is right and the others are wrong." }
  ]
}
```

- At least 8 questions per module (published modules have 9–12); ids unique (`q01`, `q02`, …).
- Every question needs `prompt`, `explanation` and preferably `topic`.
- Prompts, options and explanations support inline Markdown. A question may include a `code`
  string plus optional `codeLang` (default `bash`) shown in a highlighted block.
- Supported `type` values:

  | Type | Extra fields | Notes |
  |---|---|---|
  | `mcq` | `options` (2+), `answer` (0-based index) | one correct option |
  | `multi` | `options` (2+), `answer` (non-empty list of indices) | "Select all that apply" |
  | `truefalse` | `answer` (`true` / `false`) | shown as True / False |
  | `fill` | `accept` (non-empty list of strings), optional `caseSensitive` | short typed answer; whitespace is normalised |
  | `output` | `accept` (non-empty list), optional `caseSensitive`, `placeholder` | typed command output; shown in monospace |
  | `order` | `items` (3+ strings) | the array is the **correct order**; the UI shuffles the chips |

- `fill`/`output` matching lowercases and collapses whitespace unless `caseSensitive` is `true`.
  Avoid answers whose only difference is spacing (it is normalised away) — use `mcq` for spacing
  concepts, or ask for output that does not depend on runs of spaces.

## 5. Exercises

### `exercise.json`

```json
{
  "id": "01-unix-shell-and-help/ex01",
  "num": 1,
  "title": "Who and where am I?",
  "difficulty": "Easy",
  "minutes": 5,
  "prompt": "Markdown description, possibly with a fenced example block.",
  "requirements": ["One sentence per bullet shown as 'Your script must …'."],
  "fixtures": [],
  "hints": ["nudge", "stronger hint", "almost the answer"],
  "solution_explanation": "Why the reference solution works and what the checker verifies."
}
```

- `id` must be `<module-id>/exNN` and match the folder; `num` matches `NN`.
- `difficulty` is `Easy`, `Medium`, `Hard` or `Challenge`. Each module needs at least **1 Easy,
  2 Medium, 2 Hard and 1 Challenge** exercise (6+ total).
- `hints` must contain **exactly three** non-empty strings, progressively more specific.
- `fixtures` lists paths relative to `data/` (files or directories) that the runner copies into
  the scratch directory before running the answer and into `workspace/<id>/` on `./reset-lab.sh`.
  Pristine copies are always restored from `data/` for every check.
- `prompt` is rendered as Markdown; `requirements` as inline Markdown list items.
- Avoid the words `TODO`, `FIXME`, `TBD` and lorem ipsum in the JSON, even in examples.

### `answer.sh` (starter template)

Copied to `workspace/<module>/<ex>/answer.sh` by `./reset-lab.sh` (and on first `./start.sh`).
It should contain the shebang and comments describing the task — no working solution (the test
suite requires the empty/template answer to fail). Keep it valid Bash (`shellcheck` runs on it).
Learners can edit their copy in the browser or in a terminal.

### `solution.sh`

The reference solution. It must pass the checker on Linux, be readable, use `#!/usr/bin/env bash`,
quote expansions, and avoid tools that are not installed by default (no `cal`, `info`, `gdb`,
`tree`, `column` unless the exercise is specifically optional). The test suite runs every
`solution.sh` against its checker and requires `PASS`.

### `check.sh` and the checker contract

`scripts/lib/run_check.sh <module/exNN> <answer-file> [--record] [--keep] [--timeout N]` is the
engine behind `./check`. For each run it:

1. creates `workspace/.check/<module>__<exNN>__XXXXXX/{run,meta}`;
2. copies `<answer-file>` to `run/answer.sh` and each fixture from `data/` into `run/`;
3. runs `bash exercises/<id>/check.sh` with stdin `/dev/null` and these environment variables:

   | Variable | Meaning |
   |---|---|
   | `CHECK_ID` | `01-unix-shell-and-help/ex01` |
   | `CHECK_MODULE` / `CHECK_EX` | module id / exercise slug |
   | `CHECK_ANSWER` | path of the copied `answer.sh` inside the scratch directory |
   | `CHECK_SCRATCH` | private working directory (cwd for the answer), outside `meta` |
   | `CHECK_META` | directory for checker capture files (stdout, stderr, result) |
   | `CHECK_REPO` | repository root |
   | `CHECK_EXPECTED` | `expected/<module>/<exNN>.out` (may not exist) |
   | `CHECK_TIMEOUT` | seconds before the answer is killed (default 15) |
   | `CHECK_RESULT_FILE` | where `finish` writes `<passed> <failed>` |

4. Prints `PASS`/`FAIL` and, with `--record` (used by `./check` and the in-browser checker,
   not by the tests), appends the result to `workspace/.lab-results.json`, which the web app
   imports when you press **Sync terminal results**.

The in-browser checker (`app/js/practice.js`) calls `scripts/serve.py`:
`GET /api/answer?id=<module>/<exNN>` loads the current workspace answer (or the starter
template) and `POST /api/check` with `{id, source}` writes `workspace/<id>/answer.sh` and runs
`run_check.sh <id> workspace/<id>/answer.sh --record --timeout 15`, returning the checker
output. Keep the checker contract and scratch-directory rules unchanged so both interfaces stay
equivalent.

A checker sources `scripts/lib/checklib.sh` and looks like:

```bash
#!/usr/bin/env bash
# Checker for 07-pipes-and-filters/ex03 — Count errors per service
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0
expect_stderr_empty
expect_stdout_matches_expected

finish
```

`checklib.sh` API (all helpers record a pass or a fail and print `[ok]` / `[FAIL]` lines):

| Helper | Checks |
|---|---|
| `run_answer [ARGS…]` | runs `answer.sh` in `CHECK_SCRATCH` under `timeout`; captures stdout/stderr/status into `CHECK_OUT`/`CHECK_ERR`/`CHECK_EXIT` |
| `run_in_scratch CMD [ARGS…]` | runs a helper command with cwd = scratch |
| `expect_exit [N] [DESC]` / `expect_exit_nonzero [DESC]` | exit status |
| `expect_stdout_eq "TEXT" [DESC]` | stdout equals text |
| `expect_stdout_file FILE [DESC]` / `expect_stdout_matches_expected [DESC]` | stdout equals a file / `$CHECK_EXPECTED` |
| `expect_stdout_contains TEXT` / `expect_stdout_not_contains TEXT` | substring search |
| `expect_stdout_regex ERE [DESC] [HINT]` | stdout matches an extended regex |
| `expect_stdout_lines N`, `expect_stdout_line N TEXT`, `expect_stdout_line_regex N ERE`, `expect_stdout_line_contains N TEXT` | exact line checks |
| `expect_stderr_contains TEXT`, `expect_stderr_regex ERE`, `expect_stderr_empty` | standard error |
| `expect_file_exists REL`, `expect_file_missing REL`, `expect_file_eq REL TEXT`, `expect_file_contains REL TEXT` | files created in the scratch directory |
| `expect_answer_regex ERE [DESC] [HINT]` | source-level check on `answer.sh` (use sparingly — prefer behaviour) |
| `pass TEXT`, `fail TEXT [HINT]`, `detail TEXT` | manual reporting |
| `finish` | writes counts to `CHECK_RESULT_FILE` and exits 0 (all passed) or 1 |

Guidelines:

- Compare with `expected/<module>/<exNN>.out` when the answer is fixed; use dynamic checks
  (`$(whoami)`, `$(id -u)`, `$(uname -s)`, `$(hostname)`, scratch path) when the correct output
  depends on the machine. Never hard-code the author's username, host or architecture.
- Give every `expect_*` call a clear description: on failure it becomes the student's diagnostic.
- Timeouts: `run_answer` kills the script after `CHECK_TIMEOUT` seconds (exit 124/137) and records
  a failure, so an infinite loop cannot hang `./check`.
- Checkers must not read or write outside `CHECK_SCRATCH`, `CHECK_META`, `CHECK_EXPECTED` and the
  repository's `scripts/lib/`.
- Every checker must pass `shellcheck -x` from the repository root (the source directive above
  lets ShellCheck follow `checklib.sh`).
- The answer sees a private scratch directory with fixtures, stdin `/dev/null`, and the normal
  environment. The empty answer and a deliberately wrong answer must both FAIL.

## 6. Command reference — `reference/commands.json`

```json
{
  "categories": ["Identity & sessions", "…"],
  "commands": [
    {
      "name": "id",
      "synopsis": "id [OPTION]... [USER]",
      "category": "Identity & sessions",
      "summary": "One or two sentences with `inline code`.",
      "example": "id -u",
      "module": "01-unix-shell-and-help"
    }
  ]
}
```

Every command must have all six fields, a category listed in `categories`, a unique name and a
`module` that exists under `content/`. Add commands when you publish the module that teaches them.
The current reference has 236 commands in 17 categories and covers every one of the 38 modules.

## 7. Capstones and final exams — Part D

`scripts/build_manifest.py` validates both trees before generating `app/manifest.js`:

- **Capstone** (`capstones/<slug>/capstone.json`): `slug` matches the folder; unique `id` and
  `slug`; required `title`, `summary`, `scenario`, `level`, `minutes`, `brief`,
  `starterDir`, `modules`, `starter`, `deliverables`, `checklist`, `rubric`. Linked `modules`
  exist under `content/`; `brief` exists and is at least 300 characters; every `starter` file
  exists under `starterDir/`; `rubric` rows have `criterion`, `detail` and positive integer
  `weight`, and weights sum to 100; `checklist` and `deliverables` are non-empty.
- **Final exam** (`assessments/<slug>/exam.json`): `slug` matches the folder; unique `id` and
  `slug`; required `title`, `summary`, `instructions`, `minutes`, `passPercent`, `coverage`,
  `sections`. Every coverage module exists; exactly 4 sections; exactly 29 questions with unique
  ids across the exam; objective sections total 60 marks and the written section 40 marks;
  objective questions have valid types, answers and explanations; written questions have a
  non-empty `modelAnswer` and `markingPoints` list. The UI grades objective sections
  automatically and reveals written model answers after submit.

Checklists, exam scores and attempts are stored in `localStorage` alongside module progress and
are included in export/import.

## 8. Fixtures — `data/`

`scripts/gen_data.py` is the single source of truth for fake data (deterministic bytes and a
fixed mtime). Run `bash scripts/generate-data.sh` to regenerate `data/`; never edit files under
`data/` by hand. `tests/run-all.sh` regenerates into a temp directory and runs `diff -rq` against
`data/`, so the output must be byte-for-byte reproducible (sort everything, avoid current time
and randomness, use only documentation IP ranges and `example.com`).

## 9. Publishing checklist

```bash
bash scripts/build-manifest.sh            # validate + write manifest, search index, CURRICULUM.md
python3 tests/verify_lesson_examples.py   # transcript blocks match their output
python3 scripts/validate_lab.py           # static validation (files, JSON, placeholders, links)
./tests/run-all.sh                        # the whole self-test suite
```

The manifest builder refuses to write anything if validation fails, so a successful build means
every structural rule in this document was satisfied. `./tests/run-all.sh` additionally checks
that every reference solution passes, every empty and deliberately wrong answer fails, every
shell script is `shellcheck -x` clean, and generated files are current.
