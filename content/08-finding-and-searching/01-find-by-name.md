:::why "The file is there — somewhere"
You know a configuration file exists. You know a log is writing errors. But you do not know which
of the thousands of directories under your project contains it, and clicking through a file manager
is not a skill that transfers to a server with no mouse. `find` turns "somewhere in this tree" into
an exact path in one command, and it can filter by far more than a name: type, size, age, owner and
permissions. This module gives you that control, then pairs it with `grep`, which does the same job
for the *contents* of files.
:::

## The shape of a find command

`find` walks a directory tree and evaluates a sequence of **tests** against every file and
directory it meets. Its grammar is different from most commands, so read it slowly:

```text
find STARTING-POINT... TEST... ACTION...
```

| Part | Example | Meaning |
|---|---|---|
| starting point | `find .`, `find /var/log`, `find project src` | where the walk begins; `.` means the current directory |
| test | `-name '*.log'`, `-type f`, `-size +1M` | a question with a true/false answer |
| action | `-print`, `-exec … \;`, `-delete` | what to do when the tests are true |
| operator | `-a`, `-o`, `!`, `\( … \)` | how tests are combined (AND is implicit) |

If you give no action, GNU `find` performs `-print`, so the common case is just a starting point and
one or more tests. `find` descends into subdirectories by default; `-maxdepth` and `-mindepth`
control how far.

:::note "find is older than almost everything else you use"
`find` appeared in Version 7 UNIX in 1979, and its expression language survived because it is
genuinely useful: a whole mini-language for selecting files. The price is that a misplaced `-o` or
an unquoted wildcard can change the meaning of the command completely. Build the command in small
steps: start with `find DIR`, add one test, run it, add the next.
:::

## Search by name

The two name tests are `-name` and `-iname`. `-name` matches the **basename** (the part after the
last slash) with shell wildcards; `-iname` does the same case-insensitively.

```transcript
$ mkdir -p demo/docs demo/src demo/tmp
$ printf 'read me\n' > demo/README.md
$ printf 'int main(void) { return 0; }\n' > demo/src/main.c
$ printf 'old\n' > demo/docs/old.txt
$ printf 'notes\n' > demo/docs/notes.md
$ printf 'cache\n' > demo/tmp/cache.tmp
$ find demo -name '*.txt' | sort
demo/docs/old.txt
$ find demo -iname 'readme*' | sort
demo/README.md
$ find demo -name '*.md' | sort
demo/README.md
demo/docs/notes.md
$ find demo -type d | sort
demo
demo/docs
demo/src
demo/tmp
$ find demo -type f | sort
demo/README.md
demo/docs/notes.md
demo/docs/old.txt
demo/src/main.c
demo/tmp/cache.tmp
$ find demo -maxdepth 1 -type f | sort
demo/README.md
$ find demo -maxdepth 2 -name '*.md' | sort
demo/README.md
demo/docs/notes.md
$ find demo -mindepth 2 -type f | sort
demo/docs/notes.md
demo/docs/old.txt
demo/src/main.c
demo/tmp/cache.tmp
$ find demo -type f \( -name '*.c' -o -name '*.md' \) | sort
demo/README.md
demo/docs/notes.md
demo/src/main.c
$ find demo -type f ! -name '*.tmp' | sort
demo/README.md
demo/docs/notes.md
demo/docs/old.txt
demo/src/main.c
$ find demo -type f -not -path '*/tmp/*' | sort
demo/README.md
demo/docs/notes.md
demo/docs/old.txt
demo/src/main.c
$ find demo -path 'demo/src/*' -type f | sort
demo/src/main.c
$ find demo -path '*/tmp/*' | sort
demo/tmp/cache.tmp
```

The commands above continue with `-type`, depth limits, logical operators and path matching; the
sections below explain each group.

The wildcard must be **quoted** so that the shell does not expand it before `find` sees it. This is
the single most common `find` mistake:

```text
$ find demo -name *.txt
find: paths must precede expression: `old.txt'
find: possible unquoted pattern after predicate `-name'?
```

The shell expanded `*.txt` against the **current** directory before `find` started. If the current
directory happens to contain no `.txt` file, the unquoted pattern survives by accident and the
search appears to work — until you run the same command somewhere else. Single quotes are the habit
to build: `-name '*.txt'`.

:::mistake "Unquoted wildcards and the wrong test"
- **Symptom:** `find: paths must precede expression` or a search that only looks at one file.
- **Cause:** the shell expanded `*.log` before `find` ran.
- **Fix:** quote every pattern: `find . -name '*.log'`.
- **Related trap:** `-name` sees only the basename. `find . -name 'src/*.c'` never matches, because
  no basename contains a slash. Use `-path '*/src/*.c'` when you need to match the whole path.
:::

## Filter by type

`-type` restricts the walk to one kind of object. The letters you will use most:

| Letter | Meaning | Typical use |
|---|---|---|
| `f` | regular file | search documents, logs, source code |
| `d` | directory | find empty or deep directories |
| `l` | symbolic link | audit links before moving a tree |
| `s` | socket | server-side debugging |
| `p` | named pipe (FIFO) | system administration |

`-type f` is not decoration. Without it, a directory whose *name* happens to end in `.log` would be
printed too, and a later `rm` or `grep` would behave differently from what you intended.

## Control the depth

By default `find` goes all the way down. `-maxdepth N` stops after N levels below the starting
point; `-mindepth N` ignores the first N−1 levels. The starting point itself is depth 0, its direct
children are depth 1.

In the transcript above, `-maxdepth 1` shows only `demo/README.md`, while `-mindepth 2` hides the
starting directory and its direct children. `-maxdepth` and `-mindepth` are **global options**, not ordinary tests. Put them before the tests
(or at least before any `-o` group), because their position in the expression matters on some
implementations. A search limited to depth 1 is dramatically faster on a huge tree and avoids
descending into `node_modules`, `.git` or backup directories you do not care about.

:::tip "Find the shallow thing first"
When you are exploring an unfamiliar project, start with
`find . -maxdepth 2 -type f | sort` rather than `find .`. You will see the layout, not a wall of
build artefacts. Add depth only when the shallow view proves the file is deeper.
:::

## Combine tests: AND, OR, NOT

Adjacent tests are joined by an implicit **AND**. `find . -type f -name '*.log'` means "regular
file **and** name ends in .log". The other operators are explicit:

| Operator | Meaning | Example |
|---|---|---|
| `-a` | AND (usually implicit) | `-type f -a -name '*.log'` |
| `-o` | OR | `-name '*.c' -o -name '*.h'` |
| `!` or `-not` | NOT | `! -name '*.tmp'` |
| `\( … \)` | grouping | `\( -name '*.c' -o -name '*.h' \)` |

The parentheses must be escaped or quoted so the **shell** does not treat them as syntax. A group
is essential when OR meets AND, because AND binds more tightly:

Without the parentheses, `find demo -type f -name '*.c' -o -name '*.md'` means
`( -type f -and -name '*.c' ) -or -name '*.md'`: the second branch drops the `-type f` restriction
and would match a *directory* called `notes.md`. That is the classic `-o` bug. Write the group,
even when you think you do not need it.

:::warning "! and -not are not portable in every position"
POSIX `find` defines `!`; GNU and BSD both accept `-not` as a friendlier spelling. In a script that
must run on very old systems, prefer `!`. Always keep a space after `!`, because `!-name` is parsed
as a different token. Inside double quotes, `!` can trigger history expansion in an interactive
Bash session; single quotes avoid that too.
:::

## Match a path, not just a name

`-path` matches the whole path with the same wildcard rules. It is the right tool when the
*directory* is part of the condition:

Remember that `*` in a `find` pattern matches `/` as well, unlike a shell glob. `-path '*/tmp/*'`
therefore matches at any depth. Use `-path` together with `-prune` when you want to skip a
directory entirely rather than filter its contents after descending into it (section 02).

## A mental checklist before pressing Enter

1. **Where** should the walk start? Use the narrowest directory that can contain the answer.
2. **What kind** of object do you want? Add `-type f` or `-type d`.
3. **Which name or path?** Quote the pattern; use `-iname` if case is uncertain.
4. **How deep?** Add `-maxdepth` while exploring.
5. **What action?** Print for now; add `-exec`, `-delete` or `-print0` only after the tests are
   proven correct.

:::exam "Exam tip — describe the expression, not just the command"
A typical exam question is: *"Write a command that finds all regular files under `/var/log`
whose names end in `.log` and that were modified in the last day."* The expected answer is
`find /var/log -type f -name '*.log' -mtime -1`. If the question says "explain", name the parts:
starting point, test for file type, name test, and the time test. Mention that `-mtime -1` means
"modified less than one 24-hour period ago", not "today". When a question includes OR, write the
parenthesised group explicitly and say why: AND binds tighter than OR.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What does `-maxdepth 1` include, and what does it exclude?
2. Why does `find . -name *.txt` often fail while `find . -name '*.txt'` works?
3. Write a command that prints regular files named `*.c` or `*.h` under `src`.
4. What is the difference between `-name` and `-path`?
5. Why is `-type f` worth adding even when the name pattern looks specific?
:::
