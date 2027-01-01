# Capstone 6 — Todo Manager in Pure Bash

> **Mission:** build `todo.sh`, a multi-subcommand task manager that stores everything in one
> pipe-delimited text file. It is the classic "small tool, big practice" project: arrays,
> associative arrays, functions, validation, atomic file writes and traps, all in one script.

## 1. The scenario

You want a task list that works over SSH on any machine with Bash — no Python, no Node, no
database. It must be safe to run from cron, kind to paths with spaces, and honest about bad
input. The lab's fake starter file [`starter/todos.txt`](starter/todos.txt) uses the tool's
storage format; `data/todo/initial-todos.txt` uses a simpler `id|due|title|status` format,
so your tool also supports importing that format.

Copy the starter into your sandbox first:

```bash
mkdir -p workspace/capstones/c6-todo-manager
cp -R capstones/c6-todo-manager/starter/. workspace/capstones/c6-todo-manager/
cd workspace/capstones/c6-todo-manager
```

## 2. What you are building

A single executable `todo.sh` with subcommands:

```text
Usage:
  todo.sh [--file FILE] <command> [arguments]

Global options:
  --file FILE     use FILE as the task store (default: $TODO_FILE or todos.txt)
  -h, --help      show this help and exit

Commands:
  add TITLE [--due YYYY-MM-DD] [--priority high|normal|low] [--tag TAG[,TAG...]]
  list [--all | --done | --open] [--sort id|priority|due]
  done ID
  remove ID
  search TEXT
  stats [--today YYYY-MM-DD]
  import FILE
  export [--format tsv|md]
```

`--file` may appear before or after the subcommand. `--due` and `--priority` may appear in any
order after the title; the title is everything else that is not an option, and it may contain
spaces. Unknown options and missing values are usage errors.

### Storage format

One task per line, six pipe-separated fields, with `-` for "none":

```text
id|status|priority|due|title|tags
1|open|normal|2026-12-20|Buy groceries|-
2|open|high|2026-12-21|Finish awk exercises|lab,exam
3|done|low|2026-12-18|Submit lab record|-
```

- `id`: positive integer, unique, never reused. New ids are `max(existing ids) + 1` (or 1).
- `status`: `open` or `done`.
- `priority`: `high`, `normal` or `low` (default `normal`).
- `due`: `YYYY-MM-DD` or `-` (default `-`).
- `title`: non-empty, no `|`, newlines or leading/trailing whitespace after trimming.
- `tags`: comma-separated `[a-z0-9_-]+` tags or `-` (default `-`). Tags may also be supplied
  several times (`--tag lab --tag exam`), in which case they are merged.

### Command requirements

1. **`add`** — validate every field before touching the file. Dates must be real calendar
   dates: `2026-02-30` and `2026-13-01` are rejected. On GNU systems `date -d "$value" +%F`
   must print exactly the same string; document the macOS/BSD alternative in your README.
   Print `Added <id>: <title>` and exit 0. Errors go to stderr and exit 1, leaving the file
   untouched. If the store does not exist yet, `add` creates it with the header line
   `id|status|priority|due|title|tags` — do not count the header as a task.
2. **`list`** — default filter is `--open`; `--all` and `--done` select the others. Default
   sort is `due`: earliest real date first, then undated `-` rows, tie-broken by numeric id.
   `--sort id` is numeric ascending; `--sort priority` is high → normal → low, then due then
   id. Print a table with `ID`, `STATUS`, `PRIORITY`, `DUE`, `TITLE`, `TAGS` columns (use
   `printf`; titles may contain spaces and are shown in full). Print `No matching tasks.`
   when the selected view is empty. Example:

   ```text
   ID  STATUS  PRIORITY  DUE         TITLE                    TAGS
   3   done    low       2026-12-18  Submit lab record        -
   1   open    normal    2026-12-20  Buy groceries            -
   2   open    high      2026-12-21  Finish awk exercises     lab,exam
   ```

3. **`done ID`** — mark an existing `open` task as `done` and print `Done <id>: <title>`.
   Unknown id or an already-done task: clear stderr message, exit 1, file unchanged.
4. **`remove ID`** — delete the task permanently and print `Removed <id>: <title>`. Unknown id
   is an error (exit 1). Removing the last task leaves the header line only.
5. **`search TEXT`** — case-insensitive substring match against the title and tags; print the
   same table layout as `list`. An empty `TEXT` is a usage error. No matches prints
   `No matching tasks.` and exits 0.
6. **`stats [--today YYYY-MM-DD]`** — default `--today` is today's date from `date +%F`.
   Validate it like any other date. Print:

   ```text
   Total: 3  Open: 2  Done: 1  Overdue: 0
   Priorities: high=1 normal=1 low=1
   ```

   "Overdue" means an `open` task with a real due date strictly before today. Compute counts
   with an associative array (`declare -A counts`) or clearly documented helper logic.
7. **`import FILE`** — read a legacy file with four `|`-separated fields
   `id|due|title|status` (the `data/todo/initial-todos.txt` format; `due` may be `-`), and
   insert each line as a task. Existing tasks are kept; the imported task gets a fresh id
   (never reuse or overwrite) and its `status` is kept. Print one line per imported task:
   `Imported <old-id> as <new-id>: <title>`. Bad lines are reported with their line number;
   import is all-or-nothing (validate every line first, then save once). Priority is `normal`
   and tags are `-` for imported tasks.
8. **`export [--format tsv|md]`** — default `tsv` prints the raw storage lines including the
   header. `md` prints a Markdown list, one line per task in `list --all --sort id` order:

   ```markdown
   - [ ] 1. Buy groceries (due 2026-12-20, normal) #-
   - [x] 3. Submit lab record (done, low) #-
   ```

   For open tasks with a real due date use `(due DATE, PRIORITY)`; open tasks with no due date
   use `(open, PRIORITY)`; done tasks use `(done, PRIORITY)`. The trailing `#TAGS` is `#-`
   when there are no tags and `#lab #exam` when there are tags.
9. **Global behaviour** — `TODO_FILE` sets the default store; `--file` overrides it. A missing
   store is treated as empty by `list`, `search`, `stats` and `export`; `done`, `remove` and
   `import` on a missing store fail with a clear message. Paths containing spaces must work.
   `--help`/`-h`/`help` print usage and exit 0.

### Safe writes (non-negotiable)

Every command that changes the store must:

1. validate all input first;
2. serialise every task in memory (header + rows) into a temporary file created with
   `mktemp` in the **same directory** as the store (`"$(dirname "$file")"`);
3. write and close the temp file, then `mv` it over the store;
4. remove the temp file on any failure via `trap`/cleanup, and leave the original untouched.

Never rebuild the file with `>` directly. Always quote expansions; a title with spaces or
`*` must never be re-split or glob-expanded.

## 3. Suggested milestones

| Milestone | Goal | Proof |
|---|---|---|
| 1 | Argument parsing, help, `--file`, load/save with atomic write | `add` and `list` work on a copy of the starter |
| 2 | Validation helpers (`valid_date`, `valid_priority`, `valid_title`, `valid_tags`) | `2026-02-30`, `urgent`, `a|b` are rejected |
| 3 | `done`, `remove`, `search` | Throw-away store shows correct changes; unknown ids fail |
| 4 | Sorting and table formatting for `list` | `--sort priority` and `--sort due` match the samples |
| 5 | `stats`, `import`, `export` | `import data/todo/initial-todos.txt` produces four tasks with ids after existing ones |
| 6 | `tests.sh`, README, ShellCheck cleanup | `bash tests.sh` exits 0 from a clean copy |

## 4. Testing plan

Use a throw-away store for every test (`f="$(mktemp -d)/todos with space.txt"`). Suggested
scenario on the starter file (copied):

```bash
./todo.sh --file "$f" add "Pay electricity bill" --due 2026-12-22 --priority high --tag home,urgent
./todo.sh --file "$f" list --sort priority
./todo.sh --file "$f" done 2
./todo.sh --file "$f" stats --today 2026-12-19
./todo.sh --file "$f" export --format md
```

Edge cases to cover in `tests.sh`:

- invalid dates (`2026-02-30`, `2026-1-5`, `tomorrow`), invalid priority, empty title, title
  with `|`, tag with a space;
- `done` on a missing id and on an already-done id;
- `add` when the store does not exist yet (creates header, id 1);
- `list` on an empty header-only store prints `No matching tasks.`;
- a title containing spaces, `*`, `?` and apostrophes round-trips exactly;
- `--file` path with spaces and a filename with spaces;
- importing `data/todo/initial-todos.txt` (copy it to a temp path) into a store that already
  has ids 1–2: imported tasks receive ids 3–6, existing rows unchanged;
- a simulated write failure (destination directory made read-only or an invalid temp dir)
  leaves the original store intact.

## 5. Safety and scope

- Work only inside `workspace/capstones/c6-todo-manager/` (and `mktemp -d` dirs for tests).
- Reject any `--file` that names a directory; never follow a symlink blindly when saving
  (write the temp file next to the resolved path).
- No `eval`, no `ls` parsing, no unquoted `$(...)` splitting.
- Fake data only in examples and tests.

## 6. Stretch goals

- `update ID [--due …] [--priority …] [--title …] [--tag …]` for editing in place.
- `--json` output for `list` and `stats` (hand-rolled JSON with string escaping).
- Locking with `mkdir` so two concurrent `add` runs cannot lose a task.
- Coloured priorities only when stdout is a terminal.

## 7. Deliverables and submission

In `workspace/capstones/c6-todo-manager/`:

1. `todo.sh` — executable, ShellCheck-clean or justified.
2. `README.md` — commands, storage format, exit codes (0 ok, 1 runtime/validation, 2 usage)
   and three sample sessions.
3. `tests.sh` — repeatable checks for every subcommand using a temporary store; exits non-zero
   on the first failure.
4. Optional: your test fixtures (fake only).

## 8. How the rubric is applied

**Subcommand functionality** checks the happy paths and sorting/filters against a known
store. **Validation and exit codes** probes the error matrix above. **Pure Bash arrays and
functions** looks for indexed arrays of records, associative arrays for id lookup or counts,
and small `local`-scoped helpers. **Safe file handling** tests a read-only destination
directory, paths with spaces, and a title full of glob characters. The final criteria reward
output that a human can read and a test script a marker can run.
