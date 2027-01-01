:::why "The terminal is only the default destination"
When you run `cat notes.txt`, text appears on your screen. It is tempting to think `cat` prints to
the screen. It does not. It writes to a channel called **standard output**, and your terminal happens
to be attached to that channel by default. Once you see that every command has three separate
channels — input, normal output and errors — you can redirect any of them to a file, another
program, or nowhere at all. That single idea is the foundation of every pipeline you will build in
module 07.
:::

## Three streams every process starts with

When the shell starts a program, the kernel gives it a table of open files. Three entries are
opened for it automatically:

| FD | Name | Default connection | Used for |
|---:|---|---|---|
| `0` | **standard input** (`stdin`) | your keyboard | data the program reads |
| `1` | **standard output** (`stdout`) | your terminal screen | the program's normal results |
| `2` | **standard error** (`stderr`) | your terminal screen | error and diagnostic messages |

`FD` means **file descriptor**: a small non-negative integer that names an open file inside a
process. Streams `0`, `1` and `2` are just the first three descriptors. Everything else a process
opens (`open`, `fopen`, or a shell redirection) gets the next free number.

The important part is that **1 and 2 are separate channels even though both currently point at your
terminal**. They look interleaved on screen because the terminal displays both, not because the
program used one channel.

## Seeing the split with your own eyes

A tiny group command writes one line to each channel. We redirect only stderr and see what stays
on the terminal:

```transcript
$ { printf 'normal\n'; printf 'problem\n' >&2; } 2>err.txt
normal
$ cat err.txt
problem
```

`printf 'problem\n' >&2` sends that line to file descriptor 2. The `2>err.txt` redirect captures
only stderr into `err.txt`; the normal line still reaches the terminal. If the command's output is
piped, the same distinction holds: a pipeline connects **stdout** to the next command's stdin, and
stderr stays on the terminal unless you redirect it explicitly.

## A program that uses stdin

Many classic tools are **filters**: with no file name they read standard input and write standard
output. `cat`, `sort`, `wc`, `grep` and `tr` all behave this way.

```transcript
$ printf 'banana\napple\ncherry\n' > fruits.txt
$ wc -l fruits.txt
3 fruits.txt
$ wc -l < fruits.txt
3
$ sort < fruits.txt
apple
banana
cherry
$ printf 'piped text\n' | cat
piped text
```

`wc -l fruits.txt` opens the file itself and prints its name next to the count. `wc -l < fruits.txt`
uses the shell's input redirection, so `wc` simply reads stdin and does not know a file name. Both
are useful; the second form keeps the output machine-friendly because it contains only the number.

`cat` with no arguments copies stdin to stdout. In `printf … | cat`, the shell connects the left
command's stdout to `cat`'s stdin through a pipe. Module 07 explores pipes in depth; here it is
enough to notice which channel moves the data.

## Reading a line from stdin: `read`

`read` is a Bash builtin that consumes one line from standard input (or from a file descriptor you
name) and splits it into words:

```transcript
$ printf 'Ada Lovelace\n' | { read -r name rest; printf 'name=%s rest=%s\n' "$name" "$rest"; }
name=Ada rest=Lovelace
```

The `-r` option is almost always what you want: without it, `read` treats backslashes as escape
characters and can silently eat them. The `IFS` variable decides which characters split words
(module 19 goes deeper). `read` returns success while it reads a line and a non-zero status at
end-of-file, which is why `while IFS= read -r line; do …; done` is the standard way to process a
stream line by line.

## Why errors go to stderr

Errors deliberately go to a separate stream for three practical reasons:

- **Clean data.** If your program's output is redirected to a file, error messages still appear on
  your screen instead of corrupting the data file.
- **Pipelines.** `generate-data | sort > report.txt` sends only valid data to `sort`. A warning from
  `generate-data` does not become a bogus line in the sorted output.
- **Diagnostics remain visible.** Even when stdout is discarded with `> /dev/null`, stderr still
  reaches the terminal so you can see why something failed.

The convention on UNIX is strict: normal results go to stdout, diagnostics and error messages go to
stderr. Programs that print errors to stdout break pipelines for everyone downstream.

:::tip "Redirect the channel you mean, not the one you see"
When a command prints both results and errors and you want to inspect only the error, write
`command 2>errors.txt` and read `errors.txt`. If you write `command >errors.txt`, you have captured
stdout and left the actual error on the terminal — the file will contain normal output or be empty,
and the message you were chasing is still on screen.
:::

:::mistake "`command > log.txt` does not capture error messages"
A very common first attempt is `cat missing.txt > log.txt`, expecting the error to land in
`log.txt`. It does not: the file is created empty and `No such file or directory` still prints on
the terminal because it went to stderr. Use `cat missing.txt > log.txt 2>&1` to send both channels
to the file (section 04 explains why the order matters).
:::

:::mistake "Trying to pipe stderr with `|` alone"
`command | grep error` gives `grep` only the command's **stdout**. If the message you want to filter
was written to stderr, `grep` never sees it. Use `command 2>&1 | grep error`, or in Bash the shorter
`command |& grep error`, which connects both stdout and stderr to the pipe.
:::

:::note "The shell sets the streams up before the program starts"
The command does not decide which terminal to print to. The shell performs expansions, opens
files and connects file descriptors, then starts the program with descriptors 0, 1 and 2 already
pointing where the redirection requested. That is why redirection works for *any* command, even
one that has never heard of your file names.
:::

:::exam "Exam tip — standard streams"
Likely questions: *"Explain standard input, standard output and standard error"*, *"What are file
descriptors 0, 1 and 2?"*, *"How do you redirect input from a file?"* and *"Why should error messages
be written to stderr?"*. Answer with a table of FD, name, default destination and purpose. Mention
that they are separate channels even when all three point at the terminal, and that pipes connect
stdout to the next command's stdin by default.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. Which file descriptor numbers are stdin, stdout and stderr?
2. Why does `wc -l < file` print only a number while `wc -l file` prints the number and the name?
3. Name two reasons errors belong on stderr rather than stdout.
4. What does `read -r name` read from, and what happens at end-of-file?
5. True or false: in `command | next`, `next` receives both stdout and stderr of `command`.
:::
