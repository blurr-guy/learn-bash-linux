:::why "Pipes move text, but commands need arguments"
A pipe sends bytes to another program's standard input. Many programs (`grep`, `wc`, `sort`) happily
read standard input, but many do not: `rm`, `cp`, `gcc`, `basename` and `printf` expect their input
as **command-line arguments**. `xargs` is the bridge. It reads items from standard input and builds
commands from them. Used with `find -print0` and `-0`, it is the safe, fast way to process thousands
of files; used carelessly, it is a word-splitting bug waiting to happen.
:::

## From stdin to arguments

By default `xargs` reads whitespace-separated words from standard input and appends them to the
command you give it, running the command as few times as possible.

```transcript
$ printf 'one\ntwo\nthree\n' > list.txt
$ xargs < list.txt
one two three
$ xargs -n1 echo < list.txt
one
two
three
$ xargs -n2 echo < list.txt
one two
three
```

With no command, `xargs` runs `echo`. `-n1` runs the command once per item, `-n2` passes two items
per invocation. When you need to see exactly what `xargs` would run, put `echo` in front of the
real command:

```text
find . -name '*.tmp' -print0 | xargs -0 echo rm --
```

Read the output before removing the `echo`. This "dry run" habit has saved many production
directories.

:::warning "xargs parses quotes and backslashes by default"
Plain `xargs` does not simply split on whitespace; it also interprets single and double quotes and
backslash escapes. That is why an apostrophe in a file name can make plain `xargs` fail with
`unmatched single quote`. Use `-0` whenever the input comes from `find` or from user-controlled
names, and use `-d '\n'` (GNU) only when you know every record is exactly one line.
:::

## -I: a placeholder inside the command

`-I{}` replaces every occurrence of `{}` in the command line with one input item, and implies one
item per invocation (like `-n1`). This is how you put the argument somewhere other than the end:

```transcript
$ printf 'a.txt\nb.txt\n' > files.txt
$ xargs -I{} echo 'backup: {}' < files.txt
backup: a.txt
backup: b.txt
$ printf 'one\ntwo\n' | xargs -I{} sh -c 'echo "item {}"'
item one
item two
```

`-I` is convenient for readable commands, but it is slower for large inputs because each item
starts a new process. `{}` is the conventional placeholder; `-I %` with `%` works too. Be careful
with `sh -c`: if the item contains spaces or quotes, they are re-parsed by the inner shell. Prefer
passing the item as a positional parameter:

```bash
xargs -I{} sh -c 'echo "item $1"' _ '{}'
```

`-I` cannot be combined with `-n` or `-L`; GNU `xargs` warns that `-n` is ignored.

## -0: the only safe delimiter

`-0` (also written `--null`) tells `xargs` that input items are separated by NUL bytes, not
whitespace, and that no quote or backslash processing should happen. Pair it with `find … -print0`
or `grep -lZ` (GNU/BSD `-Z` prints NUL after each matching file name).

```transcript
$ printf 'a b\0c d\0' > names0
$ xargs -0 -n1 printf '[%s]\n' < names0
[a b]
[c d]
$ printf 'a b.txt\nc.txt\n' | xargs -n1 printf '[%s]\n'
[a]
[b.txt]
[c.txt]
```

The first command keeps `a b` as one item. The second has no NUL delimiter, so the space splits
`a b.txt` into two items; `printf` is then called three times. This is exactly what happens with
`find | xargs` in a directory containing names with spaces.

## Missing input: the -r difference

What should `xargs CMD` do when the input is empty — run `CMD` once with no arguments, or not at
all? Traditional BSD/UNIX `xargs` runs it once; GNU `xargs` also does that by default, and adds
`-r` (or `--no-run-if-empty`) to skip empty input. This matters most when the command is `rm` or
`grep`:

```transcript
$ : > empty.txt
$ xargs -r echo done < empty.txt
$ xargs echo done < empty.txt
done
```

With `-r`, nothing runs. Without it, `echo done` runs once, appending all zero arguments. For `rm`
that is usually harmless (it complains about a missing operand), but for a command that reads stdin
or acts on the working directory it can be a nasty surprise. GNU `xargs -r` is accepted on Linux;
on macOS `-r` is accepted for compatibility but is the default.

:::gnu "GNU vs BSD: xargs details"
- `-r` / `--no-run-if-empty`: GNU needs it; BSD/macOS does not run on empty input by default.
- `-d DELIM`: GNU only. BSD has `-0` and `-J` (replace a placeholder with the item, similar to
  `-I`) but not `-d`.
- `-P N`: both support parallel runs; `-P 0` means as many as possible in GNU.
- `-p` prompts before running each command (GNU); BSD has `-p` too. Avoid relying on interactive
  prompts in scripts.
:::

## xargs in a find pipeline

The standard safe pattern is:

```bash
find START -type f -name 'PATTERN' -print0 | xargs -0 -r grep -Hn 'NEEDLE'
```

```transcript
$ mkdir -p d
$ printf 'needle\n' > 'd/a b.txt'
$ printf 'hay\n' > 'd/c.txt'
$ find d -name '*.txt' -print0 | xargs -0 grep -Hn 'needle'
d/a b.txt:1:needle
```

`grep` sees `d/a b.txt` and `d/c.txt` as two arguments, never re-parsed by a shell. `-H` forces the
file name in the output even when only one file matches. `-r` prevents `grep` from running at all
when `find` returns nothing, which would otherwise leave `grep` reading the terminal (in an
interactive shell) or an empty pipe.

`xargs` also has a `-P` option for parallel work:

```text
find photos -type f -name '*.jpg' -print0 | xargs -0 -r -n1 -P4 convert_to_web {}
```

Four jobs run at a time, each receiving one path. Output order is no longer predictable, so use
`-P` only when the command writes to separate files or prints a result you are going to sort
afterwards. Never combine `-P` with commands that append to the same file without locking.

## -exec or xargs?

Both can run a command on every file `find` returns. The trade-offs:

| Situation | Use |
|---|---|
| Command must run once per file, in a specific directory | `-exec sh -c '…' _ {} \;` or `xargs -0 -n1` |
| Command accepts many files at once (`grep`, `wc`, `file`, `rm`) | `-exec … {} +` or `xargs -0` |
| Need `xargs` features such as `-P`, `-I` or `-n` | `find … -print0 \| xargs -0 -r -n1 …` |
| No pipe wanted, simplest portable form | `find … -exec … {} +` |
| File names may contain newlines and quotes | NUL pipeline (`-print0` + `-0`) or `-exec` |

`-exec … +` and `xargs -0` are both safe: neither passes paths through a shell. `xargs -0` adds
batching controls and parallelism; `-exec … +` keeps everything in one command. What is **not**
safe is `find … | xargs` without `-0`, or `for f in $(find …)`.

:::mistake "Five xargs habits that break scripts"
- **Omitting -0:** spaces and quotes split or break items. Pair with `-print0`.
- **Forgetting -r:** an empty match list still runs `CMD` once. Add `-r` on GNU.
- **Using -I with -n:** GNU ignores `-n` and prints a warning to stderr. Choose one.
- **Quoting the placeholder:** `xargs -I{} sh -c 'rm "{}"'` is still vulnerable to quotes in the
  name. Pass `"$1"` as a positional parameter or avoid the inner shell.
- **Expecting order with -P:** parallel jobs finish in arbitrary order. Sort afterwards if order
  matters.
:::

:::exam "Exam tip — explain the delimiter, not just the flag"
If asked *"What is the purpose of `xargs` and why is `-0` important?"*, answer: `xargs` converts
standard-input items into arguments for a command. Normally items are separated by blanks and
newlines, and quotes/backslashes are special, so filenames with spaces split into several
arguments. `-0` switches to NUL-delimited input and disables quote processing; combined with
`find -print0`, every path — including names with spaces, quotes or newlines — arrives as one
intact argument.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What is the difference between `xargs -n1 cmd` and `xargs -I{} cmd {}`?
2. Why is `find . -name '*.txt' | xargs wc -l` unsafe, and what is the safe version?
3. What does `-r` change about `xargs` on empty input?
4. What happens to output order when you use `-P4`, and how should you handle it?
5. When is `find … -exec cmd {} +` preferable to `xargs`? When is `xargs` preferable?
6. Rewrite `find . -name '*.log' -exec grep -Hn error {} \;` as a safe, batched pipeline.
:::
