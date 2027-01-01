:::why "The answer is in the text, not in the file name"
Operations produce logs, configuration files, CSV exports and source code, and the question is
almost always "which line says X?". Reading a 12,000-line log in `less` works once; doing it every
day does not scale. `grep` reads line by line, prints only the lines that match, and can tell you
how many matched, which files contain them and where in the line the match sits. It is also the
tool scripts use to make decisions: `if grep -q pattern file; then …` is the backbone of half of
system administration.
:::

## How grep thinks: lines in, matching lines out

`grep` stands for *global regular expression print* (the name comes from an old `ed` command,
`g/re/p`). Its model is simple and worth saying out loud:

1. Read the input one **line** at a time (a line ends at `\n`).
2. Test the pattern against the line.
3. Print the line if it matches (or print its name, or a count, depending on your options).

A pattern is normally a **basic regular expression** (BRE), which is the subject of the next
module. For now, treat a plain word as a literal: `grep 'error' app.log` finds lines containing the
four characters `e-r-r-o-r` anywhere in the line. That substring behaviour is intentional and
surprises beginners: `grep 'error'` also matches `errors`, `error_code` and `terror`.

```transcript
$ printf 'alpha\nbeta\nALPHA\n' > words.txt
$ printf 'error one\nwarning\nerror two\n' > app.log
$ printf 'info line\n' > other.log
$ grep 'error' app.log
error one
error two
$ grep -n 'alpha' words.txt
1:alpha
$ grep -in 'alpha' words.txt
1:alpha
3:ALPHA
```

`-n` prepends the 1-based line number with a colon; `-i` ignores case; combining them as `-in` is
the same as `-i -n`. Line numbers are what let you open the file in an editor and jump straight to
the problem (`vi +42 app.log`).

:::mistake "Pattern first, file second"
- **What people type:** `grep app.log 'error'`
- **What happens:** `grep` treats `app.log` as the pattern and `'error'` as a file name
  (`grep: error: No such file or directory`), then finds nothing in the real log.
- **Fix:** `grep 'error' app.log` — options, then pattern, then files. When the pattern starts
  with a dash, use `grep -e '-x' file` or `grep -- '-x' file`.
:::

## Choosing what counts as a match

| Option | Question it answers | Example |
|---|---|---|
| `-i` | Ignore upper/lower case? | `grep -i error app.log` |
| `-v` | Which lines do **not** match? | `grep -v '^#' config` |
| `-w` | Must the match be a whole word? | `grep -w 'error'` skips `errors` |
| `-x` | Must the match be the whole line? | `grep -x 'ok'` |
| `-F` | Treat the pattern as fixed text, not regex? | `grep -F 'a.b'` |
| `-E` | Use extended regular expressions? | `grep -E 'cat\|dog'` |
| `-e` | Add another pattern (OR)? | `grep -e cat -e dog` |

```transcript
$ printf 'error one\nwarning\nerror two\n' > app.log
$ printf 'ok\nokay\nok\n' > status.txt
$ grep -c 'error' app.log
2
$ grep -v 'error' app.log
warning
$ grep -w 'error' app.log
error one
error two
$ grep -x 'ok' status.txt
ok
ok
```

`-w` checks for word boundaries: it matches `error` in `error one` but not in `errors` or
`my_error`. `-x` is stricter still: the entire line must match, which is exactly what validation
tasks want. `-c` counts matching lines, not occurrences; a line with three errors counts once.

## Showing which file matched

When `grep` is given several files it prefixes each match with the file name. With one file it
normally omits the prefix; `-H` forces the prefix and `-h` suppresses it.

```transcript
$ printf 'error one\nwarning\nerror two\n' > app.log
$ printf 'info line\n' > other.log
$ grep -l 'error' *.log
app.log
$ grep -L 'error' *.log
other.log
$ grep -H 'error' app.log
app.log:error one
app.log:error two
$ grep -h 'error' app.log
error one
error two
```

| Option | Output for each match |
|---|---|
| `-l` | just the name of the file (once), if any line matches |
| `-L` | just the names of files with **no** matching line |
| `-H` | `file:line` even when only one file was given |
| `-h` | never show the file name |
| `-n` | line number, `file:line:text` when combined with `-H` or multiple files |
| `-o` | only the matching part, not the whole line |

`-l` and `-L` are surprisingly useful in pipelines: `grep -rl --include='*.py' 'DEPRECATED' .` gives you
the exact list of files to edit, and `grep -L` finds files that are missing a required header.

## Printing only the match: -o

`-o` changes the output from "the whole line" to "each matching piece of the line". If the line
contains two matches, `-o` prints two lines.

```transcript
$ printf 'job=1011 job=1033\n' > jobs.txt
$ grep -o 'job=[0-9]*' jobs.txt
job=1011
job=1033
```

This is the start of extraction pipelines: `grep -o` pulls out a timestamp, an IP address or an ID,
and `sort -u` or `uniq -c` summarises it. Remember that `-o` prints **every** non-overlapping match
on each line, in order.

## Recursive search: -r, --include and --exclude-dir

`-r` (recursive) makes `grep` walk directories. `-R` also follows symbolic links; use it only when
you mean to leave the tree. Two options keep recursive searches small and fast:

- `--include='GLOB'` searches only files whose name matches the glob.
- `--exclude-dir=NAME` skips an entire directory by name.

```transcript
$ mkdir -p logs/old
$ printf 'ERROR disk\nINFO ok\n' > logs/app.log
$ printf 'ERROR old\n' > logs/old/app.log
$ printf 'ERROR text\n' > logs/note.txt
$ grep -rn --include='*.log' 'ERROR' logs | sort
logs/app.log:1:ERROR disk
logs/old/app.log:1:ERROR old
$ grep -rn --include='*.log' --exclude-dir=old 'ERROR' logs | sort
logs/app.log:1:ERROR disk
```

Without `--include`, the `.txt` file would be searched too. Without `--exclude-dir=old`, archived
logs would flood the output. In a large source tree, the usual recipe is
`grep -rn --include='*.c' --include='*.h' --exclude-dir=.git pattern src`.

:::tip "grep -r is convenient; find + grep is explicit"
`grep -r` decides which files to search from its own options. `find … -exec grep … +` lets `find`
choose the files by name, type, size, age or permission and then hands the safe list to `grep`.
When the selection is more than "all text files under here", build it with `find`.
:::

## grep -r vs find -exec grep

Both of these commands search the same two `.log` files and produce the same `file:line:text`
format:

```transcript
$ mkdir -p logs/old
$ printf 'ERROR disk\nINFO ok\n' > logs/app.log
$ printf 'ERROR old\n' > logs/old/app.log
$ printf 'ERROR text\n' > logs/note.txt
$ find logs -name '*.log' -exec grep -Hn 'ERROR' {} + | sort
logs/app.log:1:ERROR disk
logs/old/app.log:1:ERROR old
```

| Situation | Prefer |
|---|---|
| "Search every `.log` under `logs`" | `grep -rn --include='*.log' ERROR logs` |
| "Search files modified today, size > 1M" | `find logs -type f -mtime -1 -size +1M -exec grep -Hn ERROR {} +` |
| "Search files whose names contain a space safely" | `find … -print0 \| xargs -0 grep -Hn ERROR` |
| "Search a single file" | `grep ERROR app.log` |

`grep -r` is shorter and uses fewer processes. `find … -exec grep … +` is more precise and handles
awkward names safely when the selection criteria come from `find`. Mixing the two carelessly —
`find . -name '*.log' -exec grep ERROR {} \;` — is correct but slower because `\;` starts one
`grep` process per file; `+` or `xargs` batches the work.

:::warning "-r does not mean 'regular files only'"
`grep -r` follows symbolic links that it encounters as starting points and may read special files
or enormous binaries that happen to match `--include`. In a directory containing sockets or
devices, a plain `grep -r` can block. Restrict with `--include`, use `find -type f`, or add
`--exclude-dir`. Also remember that recursive output order is the directory order, not sorted;
pipe through `sort` when the order matters.
:::

## Exit status: 0, 1 and 2 are all meaningful

`grep` uses its exit status as a three-way answer, and scripts depend on the difference:

| Status | Meaning |
|---:|---|
| `0` | at least one line matched |
| `1` | no line matched (this is not an error) |
| `2` | an error occurred (bad option, missing file, unreadable input) |

```transcript
$ mkdir -p logs
$ printf 'ERROR disk\nINFO ok\n' > logs/app.log
$ grep -q 'ERROR' logs/app.log; echo $?
0
$ grep -q 'FATAL' logs/app.log; echo $?
1
$ grep -q 'ERROR' missing.txt 2>/dev/null; echo $?
2
```

`-q` (quiet) suppresses output and exits as soon as a match is found; it is the right option for
`if grep -q pattern file; then …`. Never write `if [ "$(grep pattern file)" ]` instead — that runs
`grep`, stores the whole matching output in a variable and gets slow and fragile on large files.

:::mistake "Treating status 1 as a failure in a pipeline"
- **Symptom:** a script with `set -e` exits silently even though "no matches" was a perfectly
  normal outcome.
- **Cause:** `grep` returns 1 when nothing matches, and `set -e` treats any non-zero status as fatal.
- **Fix:** use `grep -q … || true`, or put the command in an `if`, or add `|| [ $? -eq 1 ]`. For
  multiple patterns, `grep -e` is clearer than running several greps and combining their statuses.
:::

:::exam "Exam tip — write the output format, not just the option"
Questions often ask *"What does `grep -rni --include='*.log' error /var/log` print?"* Answer with
the shape `path:line:matched text`, name the options (`-r` recursive, `-n` line numbers, `-i`
case-insensitive, `--include` restricts to `.log` files), and state what the exit status would be
if nothing matched (1). If the question asks for lines *not* matching, remember `-v`. If it asks
for only the file names, `-l`.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Which option makes `grep` ignore case, and which prints only the matching part of a line?
2. What is the difference between `-c` and `-l`?
3. What does `grep -L 'pattern' *.log` print?
4. Why does `grep -w cat` not match `concatenate`?
5. Give the three exit statuses of `grep` and what each means.
6. Write a command that searches `.c` and `.h` files under `src` recursively, skipping `.git`,
   for the whole word `main`, showing file names and line numbers.
:::
