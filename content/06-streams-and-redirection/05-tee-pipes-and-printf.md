:::why "`tee` gives you a copy, and `printf` gives you control"
You have probably seen `command | tee file` in installation instructions without being told what the
`T` stands for. It is the plumbing T-junction: data arrives on stdin and leaves along two paths at
once — one to the terminal (stdout) and one to a file. It is the answer to "I want to watch the
output **and** keep a log". Meanwhile `echo` seems harmless until your data begins with `-n`, contains
a backslash, or needs a tab that survives on every machine. `printf` is the predictable alternative.
Pipes tie both ideas together and are the doorway to module 07.
:::

## `tee`: write to stdout and a file at the same time

`tee` reads stdin and copies every byte to its stdout **and** to each file named on its command
line:

```transcript
$ printf 'alpha\nbeta\n' | tee copy.txt
alpha
beta
$ cat copy.txt
alpha
beta
```

The terminal still shows the data because `tee`'s stdout is still connected to the terminal, and
`copy.txt` gets the same bytes. If you only want the file and not the screen, redirect `tee`'s
stdout to `/dev/null`:

```bash
command | tee copy.txt > /dev/null
```

`tee` overwrites its output files by default. With `-a` (append) it adds to them:

```transcript
$ printf 'alpha\nbeta\n' | tee copy.txt > /dev/null
$ printf 'gamma\n' | tee -a copy.txt
gamma
$ cat copy.txt
alpha
beta
gamma
```

`tee` accepts several file names, which is handy for writing the same data to two places:

```transcript
$ printf 'shared line\n' | tee one.txt two.txt
shared line
$ cat one.txt two.txt
shared line
shared line
```

In a pipeline, `tee` is a normal filter: everything it outputs continues to the rest of the pipeline.

```transcript
$ printf 'c\nb\na\n' | tee raw.txt | sort | tee sorted.txt
a
b
c
$ cat sorted.txt
a
b
c
$ wc -l < raw.txt
3
```

That command saves the unsorted input in `raw.txt`, sorts it, prints the sorted result and also
saves it in `sorted.txt`. Use it when you are experimenting with a filter and want to keep the
intermediate result without rerunning the earlier stage.

:::note "Why is it called a T?"
The command is named after a **T-junction pipe** in plumbing: one input, two outputs. It is a
standard utility, not a Bash builtin, and it is available on every UNIX-like system. Its exit
status is non-zero if any file could not be written (for example, `tee: /root/log.txt: Permission
denied`), which is why scripts sometimes check it.
:::

## What a pipeline actually connects

A **pipeline** is a sequence of commands separated by `|`:

```text
command1 | command2 | command3
```

The shell connects:

- `command1`'s **stdout** to `command2`'s **stdin**,
- `command2`'s **stdout** to `command3`'s **stdin**,
- the last command's stdout to the terminal (or wherever you redirected the pipeline),
- every command's **stderr** to its own original destination (the terminal, unless redirected).

The stages run **concurrently**, not one after another. Each command reads as data arrives and
writes as it produces, which is why a pipeline can stream a huge file without storing it all in
memory.

```transcript
$ printf 'b\na\nb\n' | sort | uniq -c
      1 a
      2 b
$ printf 'c\nb\na\n' | sort -r | head -n 2
c
b
```

`printf` writes three lines; `sort` reads them and emits `a b b`; `uniq -c` counts adjacent
duplicates. In the second pipeline, `sort -r` emits `c b a`, and `head -n 2` takes the first two
lines and exits. Module 07 studies these filters in depth; here the goal is to see which channel
crosses each `|`.

### Stderr does not join the pipe by itself

A plain `|` connects stdout only. Errors from any stage still go to the terminal:

```transcript
$ { printf 'data\n'; printf 'noise\n' >&2; } 2>/dev/null | wc -l
1
$ { printf 'data\n'; printf 'noise\n' >&2; } |& wc -l
2
```

In the first pipeline, `2>/dev/null` throws away the `noise` line before the pipe, so only `data`
reaches `wc`, which reports `1`. In the second, Bash's `|&` connects both stdout and stderr to
`wc`, which counts both lines and reports `2`. `|&` is shorthand for `2>&1 |`; use the long form if
the script must run under a plain POSIX shell.

### Exit status: last command wins

By default a pipeline's exit status is the status of its **last** command. That can hide a failure
in an earlier stage:

```transcript
$ false | true; printf 'pipeline status: %s\n' "$?"
pipeline status: 0
```

`false` exited 1, but `true` — the last command — exited 0, so the pipeline reports success. Bash
records each stage's status in the `PIPESTATUS` array:

```transcript
$ false | true; printf 'stages: %s\n' "${PIPESTATUS[*]}"
stages: 1 0
```

Remember that `PIPESTATUS` is overwritten by the next command, including `printf` itself, so read
it immediately. To make the pipeline's status reflect any failed stage, enable `pipefail`:

```transcript
$ set -o pipefail
$ false | true; printf 'pipeline status: %s\n' "$?"
pipeline status: 1
$ set +o pipefail
```

With `pipefail`, the pipeline returns the status of the last stage that failed (or zero if all
succeeded). It is a common best practice near the top of scripts, but be aware of one interaction:
when a downstream command such as `head` closes the pipe early, the upstream command may be killed
by `SIGPIPE`, and `pipefail` can then make an otherwise useful pipeline report failure.

## `printf` versus `echo`

Both write to stdout, but they have different design goals. `echo` simply prints its arguments with
spaces and a newline; it has no formatting language and its handling of backslashes and leading
options differs between shells. `printf` uses a **format string** that controls exactly how each
argument is displayed and never adds a newline unless you ask for one.

```transcript
$ printf '%s\n' one two three
one
two
three
$ printf 'marks: %d%%\n' 92
marks: 92%
$ printf '[%5s][%-5s]\n' hi hi
[   hi][hi   ]
$ printf '%s: %d\n' total 42
total: 42
```

Key facts about `printf`:

- The first argument is the **format**; the remaining arguments are data.
- Format codes begin with `%`: `%s` string, `%d` integer, `%f` floating point, `%%` a literal
  percent sign, `\n` newline, `\t` tab, `\\` backslash.
- If there are more arguments than format codes, the format is reused until all arguments are
  consumed. That is why `printf '%s\n' one two three` prints three lines.
- If there are fewer arguments, missing strings become empty and missing numbers become zero.
- With no format, `printf '%s'` prints its arguments; in Bash it is a builtin and also accepts `-v var`
  to store the result in a variable instead of printing it.

`printf` also handles data that starts with a dash safely:

```transcript
$ printf '%s\n' '-n is just text'
-n is just text
$ printf '%s\n' '-e is just text'
-e is just text
```

The same strings given to `echo` may be interpreted as options (`-n` suppress newline, `-e` enable
backslash escapes), and POSIX leaves that behaviour implementation-defined when the first argument
is `-n` or contains a backslash. In Bash's default mode `echo -n` suppresses the newline and
`echo -e` interprets escapes; in other shells `echo` may interpret escapes without `-e`. If the
output is data rather than a quick human message, use `printf`.

:::tip "A safe default for scripts"
Use `printf '%s\n' "$message"` for plain lines, `printf '%s: %s\n' "$label" "$value"` for labelled
output, and `printf '%s\n' "$var"` to print a variable even if it begins with `-`. Reserve `echo`
for throwaway interactive lines where portability does not matter.
:::

`printf` is a Bash builtin but also exists as an external command. It is POSIX-specified, though
some `%` extensions differ between implementations (for example `%q` is Bash's shell-quoted form).
Stick to `%s`, `%d`, width and precision flags for portable output.

:::mistake "`tee` is not `>` — `command | tee file > file` truncates your copy"
In `command | tee file > file`, the shell opens `file` for stdout **before** `tee` runs, so the
same file is both an output of `tee` and its redirected stdout. Do not name the same file twice.
Write `command | tee file` if you want the copy on screen, or `command | tee file > /dev/null` if
you do not.
:::

:::mistake "`printf: %d: invalid number` or literal `%d` in the output"
`printf` interprets every `%` in its format string. To print a literal percent sign, write `%%`:
`printf 'progress: 50%%\n'`. To print a string that happens to contain `%` from a variable, keep it
out of the format: write `printf '%s\n' "$text"`, never `printf "$text\n"`. Passing data as the
format lets `%` codes and `%n` inside the data be interpreted, which is both a bug and a security
risk.
:::

:::mistake "The pipeline succeeded but nothing happened"
A pipeline's status is its last stage's status, so `grep pattern missing.txt | sort` can report 0
because `sort` succeeded even though `grep` failed (and produced nothing). Check `PIPESTATUS` or
turn on `set -o pipefail`, and remember that stderr from any stage still goes to the terminal.
:::

:::exam "Exam tip — tee, pipelines and printf"
Questions commonly ask *"What is a pipeline?"*, *"Explain the tee command with an example"*, *"How do
you monitor a growing log file and save the output?"* and *"Compare echo and printf"*. For `tee`,
draw the T: stdin enters, stdout and the named file both receive a copy; mention `-a` for append.
For pipelines, say that stdout of one stage becomes stdin of the next, stages run concurrently, and
`|` does not carry stderr. For `printf`, give a format example and mention `%s`, `%d`, `\n` and the
reuse of the format.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. What two destinations receive data in `command | tee log.txt`?
2. How do you append to a file with `tee` instead of overwriting it?
3. In `a | b | c`, which channel of `a` goes to `b`, and whose exit status does `$?` hold?
4. What does `|&` connect, and what is the POSIX equivalent?
5. What does `printf '%s: %d\n' total 42` print, and why is `printf '%s\n' "$text"` safer than
   `printf "$text\n"`?
:::
