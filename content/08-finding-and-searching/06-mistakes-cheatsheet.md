:::why "The two tools are only useful if you trust the result"
A `find` command that silently missed a file or a `grep` that treated "no match" as a crash is worse
than no command at all, because you stop looking. Almost every failure in this module comes from a
handful of causes: an unquoted wildcard, forgotten logical grouping, a non-NUL delimiter, a
mismatched option, or misreading an exit status. This section gathers those traps, gives you a
one-page reference for both tools, and ends with a checkpoint you can use for exam revision.
:::

## Twelve mistakes that catch everyone

| # | What people type | What happens | What to do instead |
|---:|---|---|---|
| 1 | `find . -name *.log` | If the current directory has files matching `*.log`, the shell expands the pattern and `find` reports `paths must precede expression`; if it has none, the command accidentally works | Quote the pattern: `find . -name '*.log'` |
| 2 | `find . -type f -name '*.c' -o -name '*.h'` | The `-o` branch loses `-type f` and matches directories named `*.h` too | Group: `find . -type f \( -name '*.c' -o -name '*.h' \)` |
| 3 | `find . -name 'src/*.c'` | Nothing matches: `-name` tests the basename, which never contains `/` | Use `-path '*/src/*.c'` |
| 4 | `find . -exec rm {} ;` | The shell consumes `;`; `find` reports `missing argument to '-exec'` | Escape or quote: `-exec rm {} \;` or `-exec rm {} ';'` |
| 5 | `find . -name '*.tmp' -delete` before checking | Files are gone immediately; no confirmation, no trash | Run with `-print` first, verify the list, then use `-delete` |
| 6 | `find / -name '*.log'` as a regular user | Permission errors and a very long wait; on a server, needless load | Start in the narrowest directory; add `-maxdepth`; redirect stderr only when you expect noise |
| 7 | `find . -type f \| xargs grep error` | Spaces, quotes and newlines split names; `xargs: unmatched single quote; by default quotes are special to xargs unless you use the -0 option` | `find . -type f -print0 \| xargs -0 -r grep -H error` |
| 8 | `for f in $(find . -name '*.txt')` | Word splitting turns `a b.txt` into two iterations and a newline name into two lines | Use `-exec` or `find -print0 \| while IFS= read -r -d '' f; do …; done` |
| 9 | `grep -r error /var/log` without filters | Follows huge or special files, floods output with binaries and archived logs | Add `--include='*.log'`, `--exclude-dir=old`, or use `find -type f -name '*.log' -exec grep -Hn … +` |
| 10 | `if [ "$(grep pattern file)" ]` | Stores entire matching output in memory; slow on big files and fails oddly on some values | `if grep -q pattern file; then …` |
| 11 | `set -e` with `grep pattern file` | Script exits when there are simply no matches, because `grep` returns 1 | Put `grep` in an `if`/`while` condition, or append `\|\| true` where "no match" is acceptable |
| 12 | `xargs rm` on empty input | GNU `xargs` runs the command once with no arguments unless `-r` is given; `echo done` prints `done`, and commands that read stdin behave unexpectedly | Add `-r` to GNU `xargs`, and prefer `-print0 \| xargs -0 -r` |

:::mistake "Reading only stderr and missing the exit status"
- **Symptom:** `find: '/root': Permission denied` appears on stderr, but stdout is full of valid
  paths. A script that checks only `if [ $? -ne 0 ]` may treat the whole search as failed, or one
  that ignores status may miss that a directory was unreadable.
- **Fix:** decide which errors matter. For an interactive search, `2>/dev/null` hides noise you
  cannot fix. For an audit script, keep stderr and check status, or redirect it to a log. `grep`'s
  status 2 is a real error; status 1 is not.
:::

## Cheat sheet

### find tests

| Goal | Test | Example |
|---|---|---|
| name, exact case | `-name 'GLOB'` | `-name '*.log'` |
| name, ignore case | `-iname 'GLOB'` | `-iname 'readme*'` |
| whole path | `-path 'GLOB'` | `-path '*/src/*.c'` |
| regular file | `-type f` | `-type f` |
| directory | `-type d` | `-type d -empty` |
| symlink | `-type l` | `-type l` |
| depth limit | `-maxdepth N`, `-mindepth N` | `-maxdepth 2 -type f` |
| larger / smaller | `-size +Nc`, `-size -Nc` | `-size +1M`, `-size 0` |
| modified within a day | `-mtime -1` | `-mtime +30` for older than 30 days |
| modified within minutes | `-mmin -30` | `-mmin +120` |
| newer than a file | `-newer FILE` | `-newer marker` |
| after a date (GNU) | `-newermt 'DATE'` | `-newermt '2026-12-01'` |
| exact mode | `-perm 644` | all bits must match |
| all these bits set | `-perm -u+x` | owner can execute |
| any of these bits (GNU) | `-perm /111` | something is executable |
| empty | `-empty` | `-type d -empty` |
| logical AND | implicit or `-a` | `-type f -name '*.log'` |
| logical OR | `-o` | `\( -name '*.c' -o -name '*.h' \)` |
| logical NOT | `!` or `-not` | `! -name '*.tmp'` |

### find actions and operators

| Action | Effect | Safe habit |
|---|---|---|
| `-print` | print path + newline (default) | always run this first |
| `-print0` | print path + NUL | pair with `xargs -0` |
| `-exec CMD {} \;` | run CMD once per path | escape `;`; use when one file per run is needed |
| `-exec CMD {} +` | batch paths into few CMD runs | fast and safe for `grep`, `wc`, `rm` |
| `-delete` | remove matched files/dirs | no undo; prove with `-print` first |
| `-prune` | do not descend into a directory | `-path '*/skip' -prune -o -type f -print` |
| `-quit` | stop after first match | GNU bonus: `-name '*.log' -print -quit` |

### grep options

| Option | Effect | Example |
|---|---|---|
| `-i` | ignore case | `grep -i error app.log` |
| `-v` | invert: lines that do **not** match | `grep -v '^#' config` |
| `-w` | whole-word match | `grep -w error app.log` |
| `-x` | whole-line match | `grep -x ok status.txt` |
| `-c` | count matching lines | `grep -c error app.log` |
| `-l` | names of files with a match | `grep -rl error logs` |
| `-L` | names of files without a match | `grep -L error *.log` |
| `-n` | line number | `grep -n error app.log` |
| `-H` / `-h` | force / suppress file name prefix | `grep -H error app.log` |
| `-o` | print only the matching part | `grep -o 'job=[0-9]*' jobs.txt` |
| `-q` | quiet; status only | `if grep -q error app.log; then …` |
| `-r` / `-R` | recursive (follow symlinks) | `grep -rn error logs` |
| `-E` | extended regex (ERE) | `grep -E 'cat\|dog' file` |
| `-F` | fixed string, no regex | `grep -F 'a.b' file` |
| `-e` | add a pattern (repeatable) | `grep -e cat -e dog file` |
| `--include='GLOB'` | search only matching files | `grep -rn --include='*.c' main src` |
| `--exclude-dir=NAME` | skip a directory | `grep -rn --exclude-dir=.git main .` |
| `-m N` | stop after N matches per file | `grep -m1 ERROR app.log` |

### grep exit status

| Status | Meaning | Script pattern |
|---:|---|---|
| `0` | at least one matching line | `if grep -q pat file; then` |
| `1` | no matching line | not an error; handle with `\|\| true` or `if` |
| `2` | error (bad option, missing file) | check stderr or fail loudly |

### xargs options

| Option | Effect | Example |
|---|---|---|
| `-0` | NUL-delimited input, no quote parsing | `find . -print0 \| xargs -0 -r cmd` |
| `-r` | do nothing on empty input (GNU) | `xargs -0 -r rm --` |
| `-n N` | pass at most N items per invocation | `xargs -0 -n1 basename` |
| `-I STR` | replace STR in the command, one item per run | `xargs -I{} echo 'file: {}'` |
| `-P N` | run up to N commands in parallel | `xargs -0 -P4 -n1 slow_command` |
| `-t` | print the command before running it (stderr) | dry-run debugging |
| `-p` | prompt before each run | interactive only |

### Pipeline recipes

```bash
# Find large old logs and list them by size
find logs -type f -name '*.log' -size +1M -mtime +7 -printf '%s %p\n' 2>/dev/null | sort -nr

# Safe recursive search over awkward names
find . -type f -name '*.txt' -print0 | xargs -0 -r grep -Hn 'needle'

# Prune build/vcs directories while grepping source
find . \( -name .git -o -name node_modules -o -name build \) -prune -o -type f -name '*.c' -exec grep -Hn 'main' {} +

# List files in a tree that do not contain a required header line
grep -rL --include='*.sh' '^#!/usr/bin/env bash' scripts

# Delete only after printing the candidate list
find tmp -type f -name '*.tmp' -print
find tmp -type f -name '*.tmp' -delete
```

:::exam "Exam tip — structure answers as command, parts, caveat"
For a "write a command" question, give the command, then one short sentence naming each option.
For a "find the mistake" question, quote the broken fragment, say what the shell or tool actually
received, and show the corrected fragment. For an "explain the difference" question
(`grep -r` vs `find -exec grep`, `-exec \;` vs `+`, `find | xargs` vs `find -print0 | xargs -0`,
`-c` vs `-l`, `-w` vs `-x`), use a two-column table or two short paragraphs, and always mention the
effect on file names or output format.
:::

## Checkpoint

Answer these without looking back. Then mark yourself with the answers below.

1. Write a `find` command that lists regular `.md` files under `notes`, at most two levels deep,
   excluding anything under a directory called `drafts`.
2. What is the difference between `-mtime -1` and `-mtime 1`?
3. Why is `find . -name '*.c' -o -name '*.h' -delete` dangerous, and how do you fix the expression?
4. Explain why `find . -print0 | xargs -0 -r cmd` survives a file called `a b.txt` but
   `find . | xargs cmd` does not.
5. Which `grep` option prints only the matching part of each line, and which prints file names
   without line numbers?
6. What exit status does `grep` return when the file exists but no line matches? What should a
   `set -e` script do about it?
7. Write one pipeline that searches every `.log` file under `logs` for the whole word `timeout`,
   showing `file:line:text`, safe for names with spaces.
8. What does `find . -path './cache' -prune -o -type f -print` print, and why is `-o` essential?

## Checkpoint answers

### Section 01 — Finding files by name, type and depth

1. `-maxdepth 1` starts at depth 0 (the starting directory itself) and descends only to its direct
   children (depth 1); grandchildren and deeper are excluded.
2. The shell expands an unquoted `*.txt` against the current directory before `find` runs. If
   files match, `find` receives extra path arguments and complains that paths must precede
   the expression; quoting passes the literal pattern to `find`, which matches each basename.
3. `find src -type f \( -name '*.c' -o -name '*.h' \)`.
4. `-name` matches only the basename (the text after the last slash) and never sees a `/`;
   `-path` matches the whole path and its `*` can cross slashes.
5. Names do not determine file type: a directory can be called `logs.txt`, a socket can end in
   `.log`. `-type f` guarantees only regular files are printed or acted on.

### Section 02 — Size, age, permission and action

1. `-size 10c` means exactly 10 bytes; `-size +10c` means strictly more than 10 bytes.
2. `-mtime` counts complete 24-hour periods backwards from the moment `find` runs. `-mtime 0`
   means the file was modified within the last 24 hours (not necessarily today since midnight);
   `-mtime -1` expresses the same "less than one day old" range.
3. `-perm -u+x`: it requires all the listed bits (owner execute) to be set, while allowing other
   bits to be anything. `-perm 755` demands an exact mode; `/u+x` means "any execute bit".
4. Use `\;` when the command should run once per file, for example when it only accepts one
   operand or must see each file separately. Use `+` to batch many files into one invocation
   for speed when the command accepts multiple operands.
5. First run the same search with `-print` and inspect the list; then replace `-print` with
   `-delete` (or move the candidates to a quarantine directory). Never delete blind.
6. It skips any path whose name ends in `/skip` without descending into it, then prints every
   regular file elsewhere in the tree.

### Section 03 — Odd names, locate and safety

1. A file name may itself contain a newline. Newline-separated `find` output then represents one
   path as two records, so `wc -l` counts more lines than there are files.
2. `-print0` ends each path with a NUL byte instead of a newline. NUL is not legal in a file name,
   so no path can be confused with the separator.
3. `xargs -0` reads NUL-delimited records and passes each as one complete argument without
   interpreting spaces, quotes or backslashes.
4. `rm -- './-dash.txt'` (or `rm -- -dash.txt`). The `--` marks the end of options, so the name is
   treated as a file operand.
5. `locate` reads a database that may be stale or missing, and updating it usually needs root.
   A script that must report the current state of the tree cannot depend on that index.
6. Without `-L`, `find` does not follow symbolic links, so a link is reported only as `-type l`;
   with `-L`, it follows links and `-type f` tests the target, so both the link and its target
   are printed.

### Section 04 — grep

1. `-i` ignores case; `-o` prints only the matching part of each line.
2. `-c` prints a count of matching lines (per file when several files are given). `-l` prints
   only the name of each file that has at least one matching line.
3. The names of files that contain **no** matching line.
4. `-w` requires the match to be bounded by non-word characters (start/end of line or characters
   outside letters, digits and underscore). In `concatenate`, `cat` is surrounded by letters, so
   there is no word boundary around it.
5. `0` — at least one line matched; `1` — no line matched (not an error); `2` — an error such as
   an invalid option or unreadable file.
6. `grep -rnw --include='*.c' --include='*.h' --exclude-dir=.git 'main' src`.

### Section 05 — xargs and pipelines

1. `-n1` appends one item per invocation at the end of the command. `-I{}` replaces the `{}`
   placeholder wherever it appears and implies one item per invocation; it is slower per item.
2. `find` output is newline-separated, so a name with a space arrives as several arguments and
   `wc` reports several files (and may fail on the fragments). Safe version:
   `find . -name '*.txt' -print0 | xargs -0 -r wc -l`.
3. On GNU `xargs`, `-r` makes it run the command zero times when the input is empty; without
   `-r` the command runs once with no arguments. (BSD/macOS behaves as if `-r` were always on.)
4. Output order becomes unpredictable because jobs finish at different times. Sort the combined
   output afterwards, or have each job write to its own file.
5. `-exec … +` is portable, needs no pipe, and is ideal when you simply want to batch files into
   one command. `xargs` is preferable when you need `-P`, `-n`, `-I` or `-r`, or when the list is
   produced by something other than `find`.
6. `find . -name '*.log' -print0 | xargs -0 -r grep -Hn 'error'`.

### Section 06 — Mixed review

1. `find notes -maxdepth 2 -type f -name '*.md' ! -path '*/drafts/*'`. (The starting point
   `notes` is depth 0, direct children are depth 1 and `notes/a/b.md` is depth 2; `-path` excludes
   any path with a `drafts` component.)
2. `-mtime -1` selects files modified less than 24 hours ago. `-mtime 1` selects files whose age
   is between 24 and 48 hours (rounded down to whole 24-hour periods equal to 1).
3. Because `-o` has lower precedence than the implicit AND, the second branch is
   `-name '*.h' -delete` without `-type f`; directories or other non-regular objects matching
   `*.h` would be deleted too. Group the names:
   `find . -type f \( -name '*.c' -o -name '*.h' \) -delete`.
4. `-print0` emits a NUL terminator that cannot occur in a name, and `xargs -0` reads that format
   without splitting on spaces or interpreting quotes, so `a b.txt` arrives as one argument.
   Plain `find | xargs` sends a newline-separated `a b.txt` and `xargs` splits it at the space
   into `a` and `b.txt`.
5. `-o` prints only the matching part; `-l` prints file names only (with no line numbers).
6. Status `1`. A `set -e` script would exit, so guard it: `if grep -q pattern file; then …`,
   or `grep -q pattern file || true` when "no match" is acceptable.
7. `find logs -type f -name '*.log' -print0 | xargs -0 -r grep -Hnw 'timeout'` — add `| sort` if
   a stable display order is wanted.
8. It prints every regular file reachable from `.` except anything under `./cache`, which is
   pruned before descent. Without `-o`, `-prune` returns true and `-print` is never reached for
   the files you wanted; with `-o`, the right-hand branch handles the not-pruned case.

:::tip "Before you move on"
Open a scratch directory, create five files with spaces and mixed case in their names, and run the
pipeline from checkpoint question 7 on them. If the output looks right and `echo $?` is 0, you are
ready for regular expressions — the next module replaces the literal `'timeout'` here with
patterns that describe whole families of lines.
:::
