# Capstone 5 — Menu-Driven CLI Tool

> **Mission:** build `menu.sh`, a friendly student-records manager that runs with nothing
> but Bash. No Python, no `awk` for state, no database — just arrays, functions, `read` and a
> CSV file you protect with an atomic save.

## 1. The scenario

The department office keeps a tiny CSV of student marks on a shared lab machine. There is no
package manager available and no database. A lab assistant needs a tool they can double-click
in a terminal: a numbered menu, plain prompts, and a guarantee that a typo never corrupts the
roster.

The lab ships a sample `students.csv` in [`starter/`](starter/students.csv):

```csv
Roll,Name,Branch,Marks
101,Amit,CSE,85
102,Neha,IT,92
103,Rahul,CSE,74
104,Priya,IT,88
105,Ankit,ECE,79
106,Riya,CSE,91
```

Copy the starter folder into your sandbox before you begin:

```bash
mkdir -p workspace/capstones/c5-menu-cli
cp -R capstones/c5-menu-cli/starter/. workspace/capstones/c5-menu-cli/
cd workspace/capstones/c5-menu-cli
```

Work **only** inside `workspace/capstones/c5-menu-cli/`. Add other fake students if you want
more test data; never put real names or marks in the file.

## 2. What you are building

`menu.sh` is a single executable Bash script that reads a CSV roster, shows a numbered menu in
a loop, and edits the roster through that menu.

```text
Usage: menu.sh [--data FILE] [--help]

Options:
  --data FILE   CSV file to read and write (default: students.csv)
  --help        show this help and exit

Menu:
  1) List all students
  2) Search by branch
  3) Add a student
  4) Delete a student
  5) Class summary
  0) Save and quit
```

The data format is fixed and deliberately simple: comma-separated fields, a header row, and
**no commas or double quotes inside names** (fields are `Roll,Name,Branch,Marks`). You do not
need a full RFC 4180 CSV parser; you do need to reject input that would break the format.

### Functional requirements

1. **Start-up** — parse `--data FILE` and `--help` (any order; reject unknown options with a
   message on stderr and exit status 2). If the data file is missing at start-up, create it
   with the header row `Roll,Name,Branch,Marks` once the menu starts. If it exists but is not
   readable or lacks the header, print a clear error and exit non-zero.
2. **Load** — read every data row into indexed arrays (`rolls`, `names`, `branches`, `marks`)
   with `while IFS=, read -r roll name branch marks`. Skip the header; skip blank lines. If a
   row has a missing field or a non-numeric roll/marks, report the line number to stderr and
   exit 1 without starting the menu.
3. **Menu loop** — print the menu, prompt `Choice: `, and read a line. `1`–`5` run an action
   and return to the menu; `0` saves and exits with status 0. Anything else prints
   `Invalid choice.` and shows the menu again. A blank line is an invalid choice, not a crash.
4. **1) List all students** — print a header row and one line per student with roll, name,
   branch and marks. Align columns with `printf`; names may contain spaces. Example:

   ```text
   ROLL  NAME           BRANCH  MARKS
   101   Amit           CSE     85
   102   Neha           IT      92
   ```

   With no students, print `No students recorded.` instead of a header.
5. **2) Search by branch** — prompt `Branch: `, match case-insensitively (so `cse` finds
   `CSE`), and print the matching students in the same layout as option 1. Print
   `No students in that branch.` when nothing matches. An empty answer re-prompts or returns
   to the menu with a clear message — pick one and document it.
6. **3) Add a student** — prompt for roll, name, branch and marks in that order. Validate:
   - roll: digits only (`^[0-9]+$`) and not already present;
   - name: non-empty after trimming, and no comma or double quote;
   - branch: non-empty after trimming, and no comma or double quote;
   - marks: integer from 0 to 100 inclusive.
   On the first invalid field print a specific error (for example `Error: marks must be an
   integer from 0 to 100.`) to stderr, change nothing, and return to the menu. On success add
   the student to the arrays, print `Added <roll> <name>.`, and save immediately so a crash
   later cannot lose the record.
7. **4) Delete a student** — prompt for a roll. If it is not in the roster print
   `Error: no student with roll <roll>.` to stderr and return to the menu. Otherwise ask
   `Delete <roll> <name>? [y/N] ` and delete only when the answer is `y` or `Y`; anything else
   prints `Cancelled.` and keeps the student. A successful delete prints `Deleted <roll>.` and
   saves immediately.
8. **5) Class summary** — compute from the arrays (never hard-coded): number of students,
   average marks with two decimals, highest mark (first name listed on a tie), and one line
   per branch with its count. Example for the starter file:

   ```text
   Students: 6
   Average:  84.83
   Highest:  92 (Neha)
   Branches: CSE=3 IT=2 ECE=1
   ```

   With no students print `No students recorded.`
9. **Atomic save** — write the header and every record to a temporary file created with
   `mktemp` in the same directory as the data file, then `mv` it over the original. Quote
   every expansion so paths with spaces work. If writing fails, report the error, leave the
   original untouched and return non-zero. Use a `trap` (or explicit cleanup) so the temporary
   file never survives a failed save.
10. **EOF behaviour** — when input ends (for example a here-document runs out), treat it like
    `0`: save and exit 0. Never loop forever printing `Invalid choice.` on EOF.

## 3. Non-functional requirements

- **Pure Bash.** Arrays, parameter expansion, `[[ ]]`, functions and builtins do the work.
  You may call `mktemp`, `mv`, `rm`, `printf` and `mkdir`; do **not** use `awk`, `sed`, `grep`,
  `cut`, `sort` or Python to read, filter or rewrite the CSV.
- **Quoting.** Every variable expansion is double-quoted; every `read` uses
  `IFS= read -r` (with `IFS=,` when splitting records).
- **Functions.** Keep each action in its own function (`cmd_list`, `cmd_search`, `cmd_add`,
  `cmd_delete`, `cmd_summary`, `save_data`); use `local` for variables that are not shared.
- **Strictness.** Start with `set -u` (or `set -euo pipefail` with care around intentional
  non-zero statuses) and keep ShellCheck quiet or explain each suppression.
- **No global state surprises.** The data file is the only persistent state; running the
  tool twice in a row gives the same result for the same inputs.

## 4. Suggested milestones

| Milestone | What to finish | How you know it works |
|---|---|---|
| 1 | Argument parsing, `--help`, load and validate the CSV | `./menu.sh --help` prints usage; bad row exits 1 with a line number |
| 2 | Menu loop, option 0 and EOF | Piping `0` exits 0; pressing Enter reprints the menu |
| 3 | Option 1 and option 5 | Starter file prints the exact sample numbers above |
| 4 | Option 3 with all validations and atomic save | Add 105, check the file; then try roll `101`, marks `101`, marks `abc`, blank name |
| 5 | Option 2 and option 4 | Search `cse` finds two; delete `103` only after `y` |
| 6 | `tests.sh` and README | A here-document session adds, lists and deletes without manual typing |

## 5. Testing plan

Drive the menu from a here-document so every run is repeatable:

```bash
cp students.csv /tmp/roster-test.csv
./menu.sh --data /tmp/roster-test.csv <<'EOF'
1
3
107
Riya
CSE
91
1
5
0
EOF
```

Cover at least these cases:

- add a valid student, then list and check the new row;
- duplicate roll, blank name, marks `-1`, marks `101`, marks `3.5`, marks `abc` — each rejected
  with no change to the file;
- delete a missing roll; delete and answer `n`; delete and answer `y`;
- search `cse`, `CSE` and `eee` (no match);
- a data path containing a space (`--data "/tmp/my roster.csv"`);
- an empty roster (header only) for options 1 and 5;
- a corrupted row in a copy of the CSV exits 1 with the line number;
- EOF in the middle of the menu saves and exits 0.

## 6. Safety and scope

- Work only under `workspace/capstones/c5-menu-cli/` (and `/tmp` for test copies).
- Never follow a `--data` path that is a directory; print an error instead.
- Do not overwrite the data file with a partial write: temp file + `mv` only.
- Do not use `eval` on user input.

## 7. Stretch goals

- `--export FILE` writes a Markdown table of the roster.
- Undo the last delete by keeping a one-line backup copy before each save.
- Add a sixth menu item that lists students by mark band (Distinction ≥ 75, Pass ≥ 40,
  Fail below 40).
- Colour the menu prompts with ANSI escapes only when stdout is a terminal (`[[ -t 1 ]]`).

## 8. Deliverables and submission

Submit in `workspace/capstones/c5-menu-cli/`:

1. `menu.sh` — executable, ShellCheck-clean (or justified suppressions).
2. `README.md` — how to run it, the menu map, CSV limits, and the exact test commands.
3. `tests.sh` — a scripted here-document session that exits non-zero if any assertion fails.
4. `students.csv` — your final test roster (fake data only).

## 9. How the rubric is applied

The self-check list in the app covers the basics. Full marks on **Menu-driven behaviour**
requires every option to be reachable and a clean loop; **Pure Bash data handling** means an
examiner can point at arrays and a computed summary; **Safe file updates** is checked by
making the destination directory read-only (save must fail without damaging the original) and
by running with a path containing spaces. The remaining criteria reward clear messages, a
useful README and a test script someone else can run.
