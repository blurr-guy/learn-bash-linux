:::why "Streams are simple until the order of redirections is wrong"
Most redirection mistakes are quiet: the command succeeds, but the output went to the wrong place, a log was overwritten, or an error message polluted a data file. This closing section lists the mistakes that cost marks, gives you the one-page cheat sheet, and answers the checkpoints from sections 01–05.
:::

## Common mistakes

:::mistake "Silencing stderr in the wrong order"
`cmd 2>&1 > out` sends errors to the **old** stdout (the terminal) and only stdout to `out`, because redirections are applied left to right. Write `cmd > out 2>&1` to send both to `out`, or `cmd 2>&1 | tee log` to pipe both.
:::

:::mistake "Using `>` where `>>` was meant"
`echo "$(date) start" > app.log` replaces the log every run. Use `>>` for logs, or enable `set -C` so `>` refuses to overwrite existing files.
:::

:::mistake "Reading and writing the same file"
`grep foo data.txt > data.txt` empties `data.txt` before `grep` reads it, because the shell truncates the destination first. Write to a new file and `mv` it into place, or use a tool with an in-place option.
:::

:::mistake "Forgetting to quote a heredoc delimiter"
`<<EOF` expands `$HOME`, `$(cmd)` and backslashes; `<<'EOF'` disables all expansion. Quote the delimiter whenever the input must be literal.
:::

:::mistake "Echoing data that starts with a dash or backslash"
Some `echo` builtins interpret `-n`, `-e` or `\n`. Use `printf '%s\n' "$value"` or `printf -- "$value\n"` when the data comes from users or files.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Send stdout to a new/overwritten file | `cmd > file` |
| Append stdout to a file | `cmd >> file` |
| Read stdin from a file | `cmd < file` |
| Send stderr to a file | `cmd 2> err.log` |
| Discard stderr / stdout | `cmd 2>/dev/null` / `cmd >/dev/null` |
| Send both stdout and stderr to one file | `cmd > all.log 2>&1` |
| Pipe both stdout and stderr | `cmd 2>&1 \| tee log` |
| Save and display stdout at once | `cmd \| tee out.txt` |
| Inline multi-line input (expand variables) | `<<EOF ... EOF` |
| Inline multi-line input (literal) | `<<'EOF' ... EOF` |
| Inline single-line input | `<<< "$value"` |
| Exact, portable printing | `printf '%s\n' "$value"` |
| Close a file descriptor for one command | `cmd 0<&-` |
| Open fd 3 for read+write | `exec 3<> file` |

## Checkpoint answers

**Section 01**

1. *File descriptors:* 0 = standard input, 1 = standard output, 2 = standard error.
2. *Where errors go:* stderr (fd 2), which is unbuffered and separate from stdout so data pipes stay clean.
3. *`echo hi >/dev/null`:* `hi` is discarded; exit status is still 0, and nothing appears on the terminal.

**Section 02**

1. *`>` versus `>>`:* `>` creates or truncates; `>>` creates or appends.
2. *The file is opened before the command runs,* so `sort big.txt > big.txt` truncates `big.txt` first and sorts an empty file.
3. *`set -C` (noclobber):* makes `>` fail on an existing file; override with `>|`.
4. *Saving errors while computing:* write stdout to a data file and leave stderr on the terminal: `find dir -name '*.c' > sources.txt`.

**Section 03**

1. *`< file`:* connects the file to stdin instead of the keyboard.
2. *Quoted delimiter:* `<<'EOF'` prevents parameter expansion, command substitution and backslash processing.
3. *Difference:* a here-string `<<< "$s"` appends one newline to `$s`; a here-document can span many lines.
4. *`<<-` only strips leading **tabs** (not spaces) from each line up to the delimiter.*

**Section 04**

1. *`cmd 2>&1 > out`:* fd 2 is duplicated onto the original fd 1 before fd 1 is redirected to `out`, so errors appear on the terminal and stdout goes to `out`.
2. *`cmd > out 2>&1`:* both fd 1 and fd 2 point at `out` (open /dev/null case: `cmd >/dev/null 2>&1` discards both).
3. *`2>/dev/null`:* opens `/dev/null` on fd 2, discarding error text without hiding the exit status.
4. *Exit status is checked separately:* grep finds nothing → status 1, so `if grep -q ...` works; redirecting output does not change it.

**Section 05**

1. *`tee` reads stdin and writes to both stdout and the files named on its command line.* `tee -a` appends.
2. *`cmd | tee file`* saves output that otherwise would not be in a file; `cmd > file` shows nothing on the terminal.
3. *`printf '%s\n' "$name"`:* the format is fixed, so a name like `-n` or `a\nb` is printed literally.
4. *Pipe exit status:* by default a pipeline reports the last command's status; with `set -o pipefail` it reports the rightmost non-zero status.
5. *`printf '%d\n' 42` prints `42`; `printf '%05d\n' 42` pads with zeros to width 5 (`00042`).* 
