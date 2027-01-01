# Capstone 7 — Your Own Project: Spec + Rubric

> **Mission:** pick a small, real automation problem, write the **spec** and the **rubric** a
> marker could use, then build and test the tool yourself. This is the capstone where you stop
> answering questions and start setting them.

## 1. Why this capstone exists

Every other capstone hands you a brief. In a real lab — or a job — nobody does. You notice a
chore, decide what "done" means, write it down so someone else could build it, then build it
and prove it works. That whole loop is the skill this capstone grades.

You have three to five hours. Choose a problem you can finish well rather than an ambitious
one that stays half-built. Small and complete beats big and broken.

## 2. Choosing your project

Use one of the ideas in [`starter/PROJECT_IDEAS.md`](starter/PROJECT_IDEAS.md) or invent your
own. A good candidate:

- takes one or a few files as input and produces a report, a cleaned copy or an organised tree;
- is driven by a script with `--help`, a few options and clear exit codes;
- can be tested offline with fake data, no root, no network and no packages to install;
- has 6–10 requirements you can finish in a few hours;
- does not duplicate an exercise you already submitted (going deeper is fine, copying is not).

Write down your choice in two sentences before you write anything else:

> **For** [who] **who** [has this problem], **my tool** [does what] **so that** [outcome].
> I will know it works when [the single most important test].

## 3. Step 1 — Write the spec (`PROJECT_SPEC.md`)

Start from `starter/PROJECT_SPEC_TEMPLATE.md` and keep every section:

1. **Problem and user** — the two sentences above plus why existing tools are a poor fit
   (missing on the lab machine, too manual, too error-prone, needs a specific format).
2. **Scope and non-goals** — what v1 does, and three things it deliberately does **not** do.
3. **Usage** — the exact command line with `--help` output, subcommands/options, defaults,
   input and output paths. Show two complete example invocations with realistic expected
   output (fake data only).
4. **Data formats** — file layouts, delimiters, required header or fields, encoding/newlines,
   and what the tool does with unexpected fields.
5. **Functional requirements** — 6–10 numbered requirements, each independently testable.
   Write "The script prints …" or "The script exits 1 when …", not "handles errors nicely".
6. **Validation and exit codes** — list every bad input you will reject and the message
   stream (stderr) and status (0 success, 1 runtime or validation, 2 usage). Define what
   happens with a missing input file, empty input and a path containing spaces.
7. **Safety rules** — where the tool may write, how it avoids partial writes, how it cleans
   up temporary files, and the promise that it never touches files outside the target folder.
8. **Test plan** — at least six scenarios: a happy path, an empty input, a malformed line, a
   boundary value, a path with spaces, and one destructive-action guard (e.g. `--dry-run`
   changes nothing).

A good test for ambiguity: hand the spec to a classmate. If they build something different
from what you meant, the spec is not finished.

## 4. Step 2 — Write the rubric (`RUBRIC.md`)

Start from `starter/RUBRIC_TEMPLATE.md`. Your rubric grades **the tool you are building**,
not the lab. Rules:

- 5–6 criteria; weights are positive integers summing to **exactly 100**.
- Every criterion describes what **full marks** looks like in observable terms ("adds a
  record without touching the original file if `mv` fails" — not "good code").
- Include criteria for behaviour, validation/exit codes, safety, and tests/documentation.
- For each criterion write a line saying how you will **collect evidence** (which command,
  which test case, which file to inspect).

Example row:

| Criterion | Weight | Full marks look like | Evidence |
|---|---:|---|---|
| Correct report totals | 25 | Total, per-category and percentage figures match an independent awk calculation on both sample datasets, with zero off-by-one errors | `test.sh` cases 1–3, manual comparison with `awk` |

## 5. Step 3 — Build (`project.sh`)

Start from `starter/project.sh`. Keep it one executable script unless your spec justifies
helper files (if it does, list them in the spec and deliverables).

- `#!/usr/bin/env bash`, `set -euo pipefail` (or a documented alternative), `--help`.
- Quote every expansion; use `[[ ]]`; use `while IFS= read -r` for files; use arrays for
  lists; keep functions small and `local`-scoped.
- Validate **before** writing; write output through a temp file and rename when overwriting
  something that matters.
- No network, no root, no `eval`, no parsing `ls`, no hard-coded absolute paths.
- Every error goes to stderr with the offending value and exits non-zero.
- Fake data only: `example.com` and the documentation IP ranges.

## 6. Step 4 — Test (`test.sh`)

Start from `starter/test.sh`. It must run offline from your workspace folder and exit
non-zero on the first failed assertion. Assert on real behaviour: exact stdout, exit status,
whether a file exists, file contents. Use a fresh `mktemp -d` directory per test case so
tests do not depend on each other or on leftover files.

Cover at least: one complete happy path; empty input; malformed input; a boundary value; a
path containing a space; a "dry run or guard" case that proves nothing was changed; and one
case that proves a failed write leaves the original intact.

## 7. Step 5 — Document and self-assess

- `README.md`: what it does, requirements, install/copy step, three example commands with
  output, exit codes, known limits and a "what I would add next" paragraph.
- `SELF_ASSESSMENT.md`: copy the criteria and weights from your rubric. For each, state the
  mark you award (out of the weight) and cite evidence (a test case name, a command and its
  output, a file). If you deduct marks, say why and what the fix would be. Partial marks must
  be justified with arithmetic that sums to your total out of 100.

## 8. Suggested schedule

| Time | Activity |
|---|---|
| 0:00–0:20 | Choose the problem, write the two-sentence pitch, copy the starter into workspace |
| 0:20–0:50 | Draft `PROJECT_SPEC.md`; circle anything you cannot test |
| 0:50–1:05 | Draft `RUBRIC.md` and check the weights sum to 100 |
| 1:05–2:30 | Build the happy path, then validation and exit codes, then safety |
| 2:30–3:00 | Write `test.sh`, break your own script on purpose, fix what it finds |
| 3:00–3:20 | README and `SELF_ASSESSMENT.md`; ShellCheck and final fresh-copy test run |

## 9. Rules

- Work only inside `workspace/capstones/c7-own-project/` (and `mktemp -d` dirs).
- Copy the templates first: `cp -R capstones/c7-own-project/starter/. workspace/capstones/c7-own-project/`.
- No placeholder text in the final documents: every angle-bracket prompt from the template
  must be replaced or deleted.
- No real people's names, real hostnames or real credentials in examples or tests.

## 10. How the rubric is applied

This capstone's rubric (shown in the app) grades the **process**: is the problem well chosen
and specified, is the rubric usable by someone else, does the tool do what the spec promises,
is it safe, do the tests prove it, and is the self-assessment honest. A small tool with a
crisp spec, ten passing tests and an honest self-assessment scores higher than a sprawling
tool with no spec and hopeful testing.

## 11. Deliverables

In `workspace/capstones/c7-own-project/`:

1. `PROJECT_SPEC.md`
2. `RUBRIC.md`
3. `project.sh` (plus any helper files named in the spec)
4. `test.sh`
5. `README.md`
6. `SELF_ASSESSMENT.md`
