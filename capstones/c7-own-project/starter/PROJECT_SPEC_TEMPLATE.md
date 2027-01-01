# Project Spec — [Your tool name]

> Replace every prompt in square brackets with your own words, then delete the prompts.
> Keep the section headings — the rubric refers to them.

## 1. Problem and user

**For** [who has this problem] **who** [describe the problem in one sentence], my tool
[does what, in one sentence] **so that** [the outcome].

Existing approach and why it is a poor fit:

- [what people do today — e.g. a manual spreadsheet or a one-off command]
- [why that fails: not repeatable, easy to miss a file, needs a machine the lab does not have]

I will know it works when: [the single most important test, in one sentence].

## 2. Scope and non-goals

In scope for v1:

- [capability 1]
- [capability 2]
- [capability 3]

Out of scope (not built, and the tool should not pretend to):

- [non-goal 1 — e.g. does not edit files in place without a backup]
- [non-goal 2 — e.g. does not handle network access]
- [non-goal 3 — e.g. does not support nested archives]

## 3. Usage

Command name: [e.g. `./project.sh`]

```text
Usage: ./project.sh [options] [arguments]

Options:
  [--option VALUE]   [what it does; default]
  -h, --help         show this help and exit
```

Examples — replace with real output from your finished tool (fake data only):

```bash
$ ./project.sh [arguments]
[expected stdout]
```

Exit status: `0` success · `1` [runtime or validation failure] · `2` [usage error].
Errors are written to standard error; normal output goes to standard output.

## 4. Data formats

Input: [file type, delimiter, header row, required fields, encoding/newlines].

Rules for fields:

- [which characters are allowed or forbidden, how empty fields are treated]
- [what happens to blank lines, comments, a missing header, a short row]

Output: [what the tool prints or writes, where, and in which format].

## 5. Functional requirements

Each requirement must be testable by a command. Rewrite these prompts with your own.

1. [FR1 — when run with valid input, the tool prints …]
2. [FR2 — the tool rejects … with a message on stderr and exit status 1]
3. [FR3 — when … the output contains …]
4. [FR4 — an empty input produces … and exit status …]
5. [FR5 — `--option` changes … so that …]
6. [FR6 — with `--dry-run` (or equivalent) nothing on disk changes]
7. [FR7 — output is sorted by … with ties broken by …]
8. [FR8 — paths containing spaces work everywhere]

## 6. Validation and failure cases

| Input / situation | Expected message stream | Exit status | State of files after |
|---|---|---:|---|
| Missing input file | stderr | 1 | unchanged |
| Empty input file | [stdout or stderr] | [0 or 1] | unchanged |
| Malformed row (line number reported) | stderr | 1 | unchanged |
| Unknown option | stderr | 2 | unchanged |
| Path with spaces | normal output | 0 | correct result |
| Output path not writable | stderr | 1 | original target unchanged |

## 7. Safety rules

- The tool only reads the input path(s) and writes inside [target location].
- Overwriting an existing output file goes through a temporary file and a rename.
- Temporary files are created with `mktemp` and removed on failure (trap or explicit cleanup).
- No `eval`, no network access, no root privileges, no parsing of `ls` output.

## 8. Test plan

| # | Scenario | Input | Command | Expected result |
|---:|---|---|---|---|
| 1 | Happy path | [fixture] | [command] | [stdout / file / status] |
| 2 | Empty input | empty file | [command] | [result] |
| 3 | Malformed line | [fixture] | [command] | [stderr + status 1] |
| 4 | Boundary value | [fixture] | [command] | [result] |
| 5 | Path with spaces | [fixture path] | [command] | [result] |
| 6 | Dry run guard | [fixture] | [command] | nothing changed on disk |
| 7 | Failed write | read-only directory | [command] | original intact, status 1 |

## 9. Deliverables

- `PROJECT_SPEC.md` (this file)
- `RUBRIC.md`
- `project.sh` (plus helpers listed here: [none / names])
- `test.sh`
- `README.md`
- `SELF_ASSESSMENT.md`
