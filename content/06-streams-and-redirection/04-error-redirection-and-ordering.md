:::why "Error messages are data too, and order is everything"
Errors are the most useful output a command produces when something goes wrong. If you redirect only
stdout, errors stay on the terminal and are lost from your log; if you redirect the wrong channel,
your log fills with normal output while the actual problem is still on screen. Worse, the two most
common ways of writing "send everything to the file" look almost identical but behave differently.
This section gives you the exact rules, so you can predict which channel ends up where before you
press Enter.
:::

## Redirecting stderr with `2>`

The descriptor number goes directly before the operator:

| Syntax | Channel redirected | Effect |
|---|---|---|
| `2> err.log` | stderr (fd 2) | overwrite `err.log` |
| `2>> err.log` | stderr (fd 2) | append to `err.log` |
| `1> out.log` | stdout (fd 1) | same as `> out.log` |
| `> out.log 2>&1` | both | stdout to `out.log`, then stderr to the same place |
| `&> out.log` | both | Bash shorthand for `> out.log 2>&1` |
| `&>> out.log` | both | Bash shorthand for `>> out.log 2>&1` |

```transcript
$ cat missing.txt 2> err.log
$ cat err.log
cat: missing.txt: No such file or directory
```

The error no longer appears on screen because stderr was redirected to `err.log`. The command still
failed, but its diagnostic was saved. Appending errors has the same shape:

```transcript
$ printf 'first error\n' > err.log
$ cat also-missing.txt 2>> err.log
$ cat err.log
first error
cat: also-missing.txt: No such file or directory
```

## `2>&1` duplicates the descriptor

`2>&1` means "make fd 2 a copy of whatever fd 1 currently points to". It is a **duplication of the
descriptor**, performed at that moment, not a permanent alias that follows stdout around later.
That single sentence explains the ordering rule.

```transcript
$ { printf 'out\n'; printf 'err\n' >&2; } > both.txt 2>&1
$ cat both.txt
out
err
```

Read the redirections left to right:

1. `> both.txt` — open `both.txt` and point **fd 1** at it.
2. `2>&1` — point **fd 2** at wherever fd 1 points now, which is `both.txt`.

Both channels now write to the file. Notice that `2>&1` must come **after** `> both.txt`.

## The ordering trap

Swap the two redirections and the result changes completely:

```transcript
$ { printf 'out\n'; printf 'err\n' >&2; } 2>&1 > only-out.txt | cat
err
$ cat only-out.txt
out
```

Now trace left to right:

1. `2>&1` — fd 2 becomes a copy of fd 1's **current** destination. At this moment fd 1 is the pipe
   to `cat` (because the command is in a pipeline), so fd 2 now points at the pipe.
2. `> only-out.txt` — fd 1 is redirected to the file. This does **not** move fd 2, which still points
   at the pipe.

Result: `err` travels through the pipe to `cat` and reaches the terminal, while `out` goes to
`only-out.txt`. This is why the two forms are not interchangeable:

| Form | stdout | stderr | Typical result |
|---|---|---|---|
| `command > file 2>&1` | file | file | both in `file` |
| `command 2>&1 > file` | file | original stdout (terminal or pipe) | stdout in `file`, errors on screen/pipe |
| `command &> file` | file | file | Bash shorthand for the first form |
| `command > file 2> file2` | `file` | `file2` | kept separate |
| `command 2> file 1>&2` | file | file | both in `file` (works in the other order too) |

Some people memorise "redirect stdout first, then stderr". Better to remember the mechanism:
**`>&n` copies where descriptor `n` points at that instant**.

:::warning "`2>&1 > file` is almost never what you want"
When you want a log file with both channels and errors still visible? That is not what this form
does either — errors go to the terminal, but stdout goes to the file, which is usually backwards
for a log. If you want a copy of everything on screen **and** in a file, use `2>&1 | tee log.txt`
(section 05). If you want only errors in a file, write `2> err.log`. Choose the form that matches
what you want to read later.
:::

## Sending errors and messages deliberately

Programs write diagnostics to fd 2 with `>&2`. The shell syntax for your own messages is the same:

```transcript
$ { printf 'notice: disk almost full\n' >&2; } 2> msg.txt
$ cat msg.txt
notice: disk almost full
```

`printf 'message\n' >&2` is the standard way for a script to report an error without contaminating
its stdout. It is short, portable, and keeps pipelines clean. The form `1>&2` says the same thing
explicitly: redirect fd 1 to fd 2. `>&2` is the common shorthand.

A useful pattern is to send a message to the terminal even when stdout is redirected:

```bash
printf 'processing %s\n' "$file" >&2
```

The progress line reaches the user's screen while the actual results stay in the redirected stdout.

## `&>` and `&>>` in Bash

Bash provides a compact form for "both streams to the same file":

```transcript
$ { printf 'out\n'; printf 'err\n' >&2; } &> all.txt
$ cat all.txt
out
err
$ { printf 'more out\n'; printf 'more err\n' >&2; } &>> all.txt
$ cat all.txt
out
err
more out
more err
```

`&>` is exactly `> file 2>&1`; `&>>` is `>> file 2>&1`. They are convenient in interactive Bash
and Bash scripts, but they are not POSIX `sh`. The POSIX spelling is
`> file 2>&1`, which also works in Bash and in every other Bourne-family shell, so it is the safer
form for portable scripts.

## `/dev/null`: the bit bucket

`/dev/null` is a special device file that accepts any bytes written to it and discards them; reading
it returns end-of-file. Redirecting to it is the standard way to silence a channel you do not need.

```transcript
$ printf 'throw this away\n' > /dev/null
$ wc -c < /dev/null
0
```

Common uses:

| Goal | Command |
|---|---|
| silence errors | `command 2>/dev/null` |
| silence normal output | `command >/dev/null` |
| silence everything | `command >/dev/null 2>&1` or `command &>/dev/null` |
| test whether a file exists quietly | `ls file 2>/dev/null` |
| read an empty input | `wc -l < /dev/null` |

Silencing errors is fine when a failure is expected and you are testing with `if` or `if !`; it is a
bad idea for commands whose failure you need to debug. Discard output only after you know what it
would have said.

## Piping both streams: `|&`

A normal pipe connects stdout only. Bash's `|&` connects both stdout and stderr to the next
command's stdin, equivalent to `2>&1 |`:

```transcript
$ { printf 'out\n'; printf 'err\n' >&2; } |& cat
out
err
```

The order shown here is the order the program wrote the two lines. When stdout is buffered and
stderr is not, messages can appear out of order in a combined stream; programs that write lots of
diagnostics sometimes flush explicitly or run with line buffering. Keep that in mind when a log's
ordering looks strange.

## Redirecting a whole scope with `exec`

`exec` without a command replaces the current shell process. With only redirections, it changes
the shell's own open file descriptors for everything that follows. This is how a script sends all
of its output to a log:

```bash
exec 3>&1              # save the original stdout on fd 3
exec > run.log 2>&1    # everything from here goes to run.log
printf 'starting work\n'
# ... all normal output and errors are logged ...
exec 1>&3 3>&-         # restore stdout and close the saved descriptor
printf 'done\n'        # visible on the original stdout again
```

The same mechanism lets you open a descriptor on a file and write to it with `>&3`:

```bash
exec 3> audit.log
printf 'audit start\n' >&3
# ... commands ...
printf 'audit end\n' >&3
exec 3>&-
```

The order matters when saving descriptors: save the original **before** redirecting, and restore
afterwards. In the transcript below, all the `exec` steps happen on one command line so the
session's stdout is restored immediately:

```transcript
$ exec 3>&1; exec > captured.txt; printf 'inside capture\n'; exec 1>&3 3>&-
$ cat captured.txt
inside capture
$ printf 'back on the terminal\n'
back on the terminal
```

:::mistake "`command 2>&1 > log.txt` puts errors on the terminal, not in the log"
Because `2>&1` copies fd 1's current target before `> log.txt` changes fd 1, fd 2 still points at
the original stdout. If the command is in a pipeline, that original stdout is the pipe, so errors
go to the next command while stdout goes to the file. Write `> log.txt 2>&1` to put both in the
file.
:::

:::mistake "`command > file 2> file` is not a good way to combine streams"
Opening the same file twice creates two independent open file descriptions with separate offsets.
Writes may overwrite each other, and the last writer can clobber earlier content. Use
`> file 2>&1` so both descriptors share one open file description, or `&> file` in Bash.
:::

:::exam "Exam tip — stderr redirection and ordering"
The exam favourite is *"What is the difference between `cmd > out 2>&1` and `cmd 2>&1 > out`?"*
Answer with the left-to-right rule: `2>&1` duplicates fd 1's destination at the moment it is
processed. In the first form stdout is already `out`, so stderr joins it; in the second form stderr
copies the old stdout (terminal/pipe) and only stdout is redirected afterwards. Also know `&>`,
`2>>`, `>&2`, `/dev/null` and that `|` carries stdout only whereas `|&` carries both.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. What does `2>&1` actually do, and when does it do it?
2. Where does stderr go in `cmd 2>&1 > out.txt` if `cmd` runs in a pipeline?
3. Write the POSIX form and the Bash shorthand for sending both streams to `all.log` with append.
4. How do you send a script's own error message to stderr, and why is that useful?
5. What does `/dev/null` do with bytes written to it, and what does reading it return?
:::
