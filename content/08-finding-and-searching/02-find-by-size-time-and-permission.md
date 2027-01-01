:::why "Names are only the beginning"
A file's name is a label, not a description. The backup you need is the one that is larger than a
few kilobytes, older than yesterday, and readable only by its owner. The leaked credential is the
one in a world-writable file. The stale artefact is the `.tmp` file nobody has touched in a month.
`find` can express all of those conditions, and once the selection is right you can hand each match
to another command — safely — with `-exec`, `-print0` or `-delete`.
:::

## Size: bytes, blocks and units

`-size` compares the size of a file with a number and a unit suffix. The comparison is exact unless
you add `+` (greater than) or `-` (less than).

| Form | Meaning | Example |
|---|---|---|
| `-size 10c` | exactly 10 bytes | tiny marker files |
| `-size +1k` | more than 1 KiB (1024 bytes) | find logs worth reading |
| `-size -1M` | less than 1 MiB | find suspiciously small images |
| `-size +0` | more than zero 512-byte blocks | non-empty files |
| `-size 0` | exactly zero blocks | empty files |

GNU `find` rounds up to the next whole unit, which is why `-size 1k` can match a 600-byte file.
When exact bytes matter, use the `c` suffix and remember the rounding rule. The transcript below
uses `c` so the numbers are easy to verify.

```transcript
$ mkdir -p tree/a tree/b tree/keep tree/skip
$ printf '1234567890' > tree/a/ten.txt
$ printf '12345\n' > tree/a/five.txt
$ printf 'x\n' > tree/b/one.txt
$ printf 'keep\n' > tree/keep/keep.txt
$ printf 'cache\n' > tree/skip/cache.tmp
$ find tree -type f -size +5c | sort
tree/a/five.txt
tree/a/ten.txt
tree/skip/cache.tmp
$ find tree -type f -size -5c | sort
tree/b/one.txt
$ find tree -type f -size 10c | sort
tree/a/ten.txt
$ touch -d '2026-12-10 00:00:00' marker
$ touch -d '2026-12-01 00:00:00' tree/a/ten.txt
$ touch -d '2026-12-15 00:00:00' tree/a/five.txt
$ find tree -type f -newer marker | sort
tree/a/five.txt
tree/b/one.txt
tree/keep/keep.txt
tree/skip/cache.tmp
$ find tree -type f -mmin -1 | sort
tree/b/one.txt
tree/keep/keep.txt
tree/skip/cache.tmp
$ chmod 644 tree/a/ten.txt tree/b/one.txt tree/keep/keep.txt tree/skip/cache.tmp
$ chmod 755 tree/a/five.txt
$ find tree -type f -perm -u+x | sort
tree/a/five.txt
$ find tree -type f -perm 644 | sort
tree/a/ten.txt
tree/b/one.txt
tree/keep/keep.txt
tree/skip/cache.tmp
$ find tree -type f -perm /111 | sort
tree/a/five.txt
$ find tree -type f -name '*.txt' -exec basename {} \; | sort
five.txt
keep.txt
one.txt
ten.txt
$ find tree -type f -name '*.txt' -exec cat {} + | wc -c
23
$ find tree -type f -name '*.txt' -exec printf '%s\n' {} + | sort
tree/a/five.txt
tree/a/ten.txt
tree/b/one.txt
tree/keep/keep.txt
$ find tree -path 'tree/skip' -prune -o -type f -print | sort
tree/a/five.txt
tree/a/ten.txt
tree/b/one.txt
tree/keep/keep.txt
$ find tree -name '*.tmp' -print
tree/skip/cache.tmp
$ find tree -name '*.tmp' -delete
$ find tree -name '*.tmp' | wc -l
0
```

:::warning "Directories have sizes too"
Without `-type f`, `-size` also tests directories, whose size is an implementation detail of the
file system (often 4096 bytes). A command that "works" on your laptop can select different
directories on another machine. Always combine size with `-type f` unless you genuinely mean
"anything".
:::

## Age: -mtime, -mmin and -newer

Time tests compare a file's timestamp with **now**, measured in 24-hour periods (`-mtime`) or
minutes (`-mmin`):

| Test | True when | Typical use |
|---|---|---|
| `-mtime -1` | modified less than 24 hours ago | today's logs |
| `-mtime +7` | modified more than 7 days ago | stale files |
| `-mmin -30` | modified less than 30 minutes ago | live debugging |
| `-mmin +120` | modified more than 120 minutes ago | stuck jobs |
| `-newer FILE` | modified more recently than FILE | compare against a marker |
| `-newermt 'DATE'` | modified after a date (GNU) | fixed audit windows |

`-mtime` is the one students misread. `-mtime 0` means "less than 24 hours ago", not "today since
midnight"; `-mtime -1` is the same range in practice, while `-mtime 1` means "between 24 and 48
hours ago". Use `-mmin` when you need precision, and `-newer` when you need a **fixed, reproducible**
reference instead of the clock.

The transcript above shows `-newer marker` selecting everything modified after the marker, and
`-mmin -1` selecting only the files created moments ago. The files created by the transcript are only seconds old, so `-mmin -1` sees them; `ten.txt` was
deliberately stamped 1 December and is excluded. In a real audit, replace the relative tests with
`-newermt '2026-12-01'` (GNU) or compare against a marker file with `-newer`, so the result does not
depend on the moment the script runs.

:::gnu "GNU vs BSD: date-based tests"
GNU `find` offers `-newermt 'YYYY-MM-DD'`, which parses a date directly. BSD `find` (macOS) offers
the `-newerXY` family, for example `-newermt` is not universally available; `-newer marker` works
everywhere. If a script must be portable, create the marker with `touch -d` (GNU) or `touch -t`
(POSIX) and compare with `-newer`.
:::

## Permissions: -perm

`-perm` tests the mode bits. There are three subtly different forms:

| Form | Meaning | Example |
|---|---|---|
| `-perm 644` | mode is **exactly** 644 | audit a known layout |
| `-perm -644` | all of these bits are set (others may be too) | files readable by everyone |
| `-perm /111` | any of these bits is set (GNU) | something is executable |

`-perm -u+x` reads naturally as "the owner execute bit is set"; `-perm 755` would also require the
exact group and other bits, which is rarely what a security audit wants. GNU uses `/` for "any";
BSD uses `+` for the same idea, so a portable script should stick to `-mode` and `mode`.

## Acting on matches: -exec, {} and +

Printing is the safe default. When you are ready to run a command per match, `-exec` has two
terminators with very different performance:

```text
find … -exec CMD {} \;    # run CMD once per file (the ; must be escaped)
find … -exec CMD {} +     # pass as many files as possible to each CMD run
```

`{}` is replaced by the current path. `\;` ends one invocation; `+` batches arguments, like
`xargs`. `+` is much faster for commands that accept many file names, but it requires the command
to be placed at the end of the expression and it cannot be combined with every action.

Use `\;` when the command must run in a particular directory or needs one file at a time; use `+`
when you are feeding a filter such as `wc`, `grep` or `file`. Never put `{}` inside a quoted string
and expect `find` to substitute it — `find` only replaces a standalone `{}` argument.

:::mistake "The semicolon that the shell eats"
- **Symptom:** `find: missing argument to -exec` or the command runs once with no file.
- **Cause:** `-exec rm {} ;` — the shell treats `;` as a command separator before `find` sees it.
- **Fix:** escape it (`\;`) or quote it (`';'`). The same applies to parentheses in `\( … \)`.
:::

## Skipping a directory: -prune

Descending into a huge directory and then filtering its contents is wasteful. `-prune` tells
`find` not to descend. The idiom is always `-path … -prune -o … -print`, because `-prune` is an
action that returns true and would otherwise suppress the default print:

The transcript's prune command leaves out `tree/skip/cache.tmp` even though it is a regular file.
Read it as: "if the path is `tree/skip`, prune it; **otherwise** test for a regular file and print
it." For a directory name that can appear at any depth, use `-path '*/skip' -prune`. To skip
several names, group them: `\( -path '*/.git' -o -path '*/node_modules' \) -prune`.

## Deleting with care

`-delete` removes each match. It is fast, quiet and unforgiving. It also implies `-depth`, so it
visits children before parents, and it refuses to delete a non-empty directory.

In the transcript, the `-print` step shows exactly one candidate (`tree/skip/cache.tmp`), then
`-delete` removes it and the final count is `0`. The safe pattern is always the same:

1. Run the command with `-print` and read the list.
2. Narrow the tests until the list is exactly what you intend.
3. Replace `-print` with `-delete`.
4. Never run `find / -name … -delete`; a typo in the starting point can erase a system.

:::warning "There is no undo"
`find … -delete` does not use the trash, does not ask for confirmation and does not print what it
removed unless you add `-print` before it. On a shared machine, a wrong starting point or an
unquoted pattern can delete files belonging to other people. Prefer moving candidates to a
quarantine directory first when the stakes are high.
:::

:::exam "Exam tip — read the time test aloud"
Questions love the difference between `-mtime`, `-mmin` and `-newer`. Answer in words first:
"`-mtime -1` selects files modified within the last 24 hours; `-mmin -60` selects files modified
within the last 60 minutes; `-newer marker` selects files modified after the marker file." Then
write the command. If a question asks for "files larger than 1 MB", write `-size +1M` and add
"capital M means mebibytes in GNU find; use `c` for exact bytes."
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What is the difference between `-size 10c` and `-size +10c`?
2. Why is `-mtime 0` not the same as "since midnight"?
3. Which form finds a file that is executable by its owner: `-perm 755`, `-perm -u+x` or `-perm /u+x`?
4. When would you use `-exec … \;` instead of `-exec … +`?
5. Rewrite `find tree -name '*.tmp' -delete` as a safer two-step procedure.
6. What does `-path '*/skip' -prune -o -type f -print` do?
:::
