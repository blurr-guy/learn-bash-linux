:::why "The file you redirect to is opened before your command runs"
It is easy to assume the shell runs a command, watches what comes out, and only then writes it to a
file. The opposite is true. The shell opens and truncates the destination **first**, then starts the
program with its stdout pointing at that file. Understanding that order explains why `>` destroys
old content even when the command fails, why `>>` is the safe way to keep a growing log, and why
reading and writing the same file in one command is a classic disaster.
:::

## `>` overwrites, `>>` appends

Both operators redirect **standard output** (fd 1) to a file. If the file does not exist, it is
created. The difference is what happens when it already exists:

| Operator | Open mode | Effect on an existing file | When to use |
|---|---|---|---|
| `>` | write, truncate | **erases all previous content** before the command starts | fresh report, new snapshot |
| `>>` | write, append | keeps the old content, new output is added at the end | logs, accumulating results |
| `>|` | write, truncate | like `>`, but overrides `noclobber` | deliberate overwrite while protected |

```transcript
$ printf 'first line\n' > log.txt
$ printf 'second line\n' >> log.txt
$ cat log.txt
first line
second line
$ printf 'replacement\n' > log.txt
$ cat log.txt
replacement
```

Both operators accept a file descriptor number in front: `1> log.txt` is the same as `> log.txt`.
The space around the operator is optional (`>log.txt` works), but writing `> log.txt` is clearer to
read and avoids surprises such as `printf hi>out` where `>out` looks like part of the text.

A redirection does not need a command's output to create a file:

```transcript
$ > empty.txt
$ wc -c < empty.txt
0
$ printf 'created by redirection\n' > note.txt
$ cat note.txt
created by redirection
```

The bare `> empty.txt` opens and truncates the file and runs no program at all. This is the quickest
way to empty an existing file without deleting it.

## The truncation happens first

Because the shell sets up redirection before launching the command, a command that reads a file and
writes to the same file with `>` will find that file already empty:

```transcript
$ printf 'one\ntwo\nthree\n' > data.txt
$ wc -l < data.txt > data.txt
$ cat data.txt
0
```

Trace what happened: the shell opened `data.txt` for writing and truncated it to zero length. Then
`wc` started, read zero bytes from the now-empty file through `< data.txt`, counted zero lines, and
wrote `0` to the same file. The original three lines were never read. The fix is to write to a
different file and move it afterwards:

```bash
wc -l < data.txt > data.count
mv data.count data.txt
```

The same trap appears in scripts that write temporary results to `result.txt` and then rerun a
command with `> result.txt` by mistake. When in doubt, use a new output name or `>>` with a clear
plan.

## Append only when you mean to accumulate

`>>` is the right tool whenever the file represents a history:

```bash
printf 'starting job %s\n' "backup" >> job.log
printf 'finished at %s\n' "10:30" >> job.log
```

Each run adds lines; old lines stay. If the file does not exist, `>>` creates it, exactly like `>`.
The shell opens it with the append flag, so writes go to the current end of the file. That does not
make a multi-writer log magically atomic at the line level, but it prevents one process from
overwriting another's earlier output.

```transcript
$ printf '2026-12-19 09:00 start\n' >> job.log
$ printf '2026-12-19 09:02 end\n' >> job.log
$ cat job.log
2026-12-19 09:00 start
2026-12-19 09:02 end
$ wc -l < job.log
2
```

## Protecting files with `noclobber`

`>` will happily empty an important file. To make the shell refuse to overwrite an existing regular
file, enable the `noclobber` option:

```bash
set -o noclobber      # or: set -C
```

With it on, `>` fails with a `cannot overwrite existing file` error if the destination exists.
Deliberate overwrites then use `>|`:

```bash
set -o noclobber
printf 'new contents\n' > important.txt    # fails if important.txt exists
printf 'new contents\n' >| important.txt   # succeeds and truncates
```

`noclobber` does not block `>>`; appending to an existing file is still allowed. It is a seat belt
for interactive work, not a security boundary. Shell scripts that run non-interactively usually
leave it off and rely on carefully chosen file names.

:::warning "`>` changes the file even if the command fails"
`cat missing.txt > out.txt` leaves `out.txt` empty and then prints the error to stderr. The shell
did the truncation before `cat` discovered the missing input. If `out.txt` held yesterday's report,
it is gone. Use a temporary file and `mv` when the output matters:

```bash
command > out.txt.new && mv out.txt.new out.txt
```

The `&&` ensures the rename happens only when the command succeeded (module 18 covers exit status
flow).
:::

:::note "Where do the fd numbers come from?"
The shell inserts `1` in front of `>` or `>>` when none is written. `1>` and `>` are identical.
Later sections use `2>` for stderr and `&>` for both. The general syntax is
`[n]>word`, `[n]>>word` and `[n]<word`, where `n` is the descriptor number.
:::

:::mistake "`echo hello > file` and `echo hello >> file` mixed up"
If the first run writes `hello` and the second run shows only `hello` again, check the operator:
`>` replaced the file each time. If the file grows with duplicate lines every run, the operator is
`>>` and should probably be `>` for a one-off report. Read the script's redirection line before
blaming the command.
:::

:::mistake "`bash: reports/day1.txt: No such file or directory`"
If creating the destination fails, the shell reports it before the command runs. A missing parent
directory (`> reports/day1.txt` when `reports/` does not exist) is the usual cause; a directory that
you cannot write is the other. Create the directory first with `mkdir -p reports` or fix the path.
The exact wording of the shell's message varies with the shell and locale, but the cause is the
same: the redirection target itself could not be opened.
:::

:::exam "Exam tip — redirection operators"
Exams ask *"Differentiate `>` and `>>`"*, *"What does `set -o noclobber` do?"*, and *"What happens
when a command reads and writes the same file with redirection?"*. Say that redirection is set up by
the shell before execution, that `>` truncates immediately, that `>>` appends without truncating,
and use the `wc -l < data.txt > data.txt` example to show why reading and writing the same path is
unsafe. Mention the `>|` override.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. What is the difference between `>` and `>>` when the destination already exists?
2. When is the output file truncated: before the command starts or after it finishes?
3. What does `> empty.txt` do on its own?
4. Which option makes `>` refuse to overwrite an existing file, and which operator overrides it?
5. Why does `wc -l < data.txt > data.txt` leave `0` in the file?
:::
