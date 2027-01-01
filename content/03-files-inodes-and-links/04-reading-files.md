:::why "The wrong viewer can flood your terminal or miss the line you need"
`cat` is the first command everyone learns and the one most often used on the wrong file. A binary
sent to `cat` can spray control sequences across your screen; a 2 GB log sent to `cat` scrolls for
hours. The tools in this section are the same idea — show me part of a file — with different
trade-offs: `cat` for small text, `less` for paging, `head`/`tail` for ends, `file` for identity
and `stat` for metadata. Choosing the right one is a practical skill the exam tests directly.
:::

## `cat`: concatenate and print

`cat` copies its input files to standard output in order. With one small text file, it prints the
file; with several, it joins them:

```transcript
$ printf 'one\ntwo\nthree\nfour\n' > lines.txt
$ cat lines.txt
one
two
three
four
```

Useful options:

| Option | Effect |
|---|---|
| `-n` | number every output line |
| `-b` | number only non-blank lines |
| `-E` | show a `$` at the end of every line (reveals missing final newline) |
| `-A` | show tabs as `^I` and line ends as `$` (formerly `-vET`) |
| `-s` | squeeze repeated blank lines |

`cat` is the right tool when the file is short and you want it in the scrollback. It is the wrong
tool for binary files and long logs. `cat` does not know what a terminal escape sequence is: a
binary sent to your terminal can change colours, clear the screen or leave it in a strange state.
If that happens, type `reset` (or `stty sane`) and press Enter blind — the shell is still there.

:::warning "`cat > file` overwrites immediately"
`cat > notes.txt` truncates `notes.txt` the moment the redirection is set up, before you type a
single character. If you wanted to append, use `>>`. If you wanted to peek, use `less` or `head`.
For editing, use a real editor; `cat >` is for scripts and small deliberate writes.
:::

## `less`: page through a file

`less` shows one screen of a file and waits for you to move. It does not load the whole file into
memory, so it opens huge logs instantly. It is the standard pager on Linux and macOS (`more` is an
older, more limited pager).

| Key inside `less` | Action |
|---|---|
| `Space` or `Page Down` | next screen |
| `b` or `Page Up` | previous screen |
| `Down` / `Up` arrows or `j` / `k` | one line forward / back |
| `g` / `G` | go to the top / bottom |
| `/pattern` then `Enter` | search forward; `n` next match, `N` previous |
| `?pattern` then `Enter` | search backward |
| `F` | follow the end of a file that is growing (like `tail -f`); `Ctrl+C` stops following |
| `q` | quit back to the shell |

`less` is not usually part of a verified transcript because it needs a terminal. Try it on a real
log: `less /var/log/syslog` (or any large text file in your workspace), search with `/error`, jump
with `n`, and leave with `q`.

:::note "`less` is 'less is more'"
The name is a joke: `less` was written as a backward-compatible replacement for `more` with more
features, so "less is more". `more` can only move forward and is missing most of the keys above.
When a manual or a tutorial says "use a pager", it means `less`.
:::

## `head` and `tail`: the two ends

`head` prints the first part of a file; `tail` prints the last part. Both default to **10 lines**.

```transcript
$ printf 'one\ntwo\nthree\nfour\n' > lines.txt
$ head -n 2 lines.txt
one
two
$ tail -n 2 lines.txt
three
four
$ tail -n +2 lines.txt
two
three
four
```

- `head -n 5 FILE` — first five lines.
- `tail -n 5 FILE` — last five lines.
- `tail -n +2 FILE` — start at line 2 and print to the end (skip the header line, a classic use).
- `head -c 100 FILE` — first 100 **bytes**; `tail -c 100 FILE` — last 100 bytes.
- `tail -f FILE` — follow: keep the file open and print new lines as they are appended. Press
  `Ctrl+C` to stop. This is the standard way to watch a log while a service runs.

On a huge log, `tail -n 50 app.log` is the usual first command: the newest events are at the end.
`head -n 5` is the usual check that a CSV file has the header you expect.

## `wc`: count lines, words and bytes

```transcript
$ printf 'one\ntwo\nthree\nfour\n' > lines.txt
$ wc -l lines.txt
4 lines.txt
```

Without options `wc` prints three numbers (lines, words, bytes) and the filename. The flags pick
one each: `-l` lines, `-w` words, `-c` bytes, `-m` characters. Remember from module 01 that `-l`
counts **newline characters**: a file whose last line has no trailing newline reports one fewer
line than a text editor displays. That matters when you compare `wc -l` with what `less` shows.

## Choosing the right viewer

| Situation | Command |
|---|---|
| short text file (a few screens) | `cat FILE` |
| long text file, need to search or scroll | `less FILE` |
| huge log, newest events matter | `tail -n 50 FILE` |
| CSV header or config start | `head -n 20 FILE` |
| watch a log grow live | `tail -f FILE` |
| count lines / words / bytes | `wc -l`, `wc -w`, `wc -c` |
| identify type before opening | `file FILE` |
| metadata, size, type | `stat FILE` |

:::tip "When `cat` garbles the screen"
If `cat` of a binary file leaves your terminal printing garbage or not echoing what you type, run
`reset` and press Enter. If `reset` is unavailable, `stty sane` followed by `Ctrl+J` usually
restores it. `clear` only scrolls the screen; it does not fix terminal settings. Before opening an
unknown file, run `file NAME` first.
:::

:::mistake "Two habits to drop"
- **`cat FILE | grep word`** — by the time `grep` is introduced, know that `grep word FILE` does
  the same job without the extra process. `cat` as the first stage of a pipe is a common beginner
  reflex; it only makes sense when you are actually combining several files.
- **`head FILE` expecting "the whole file"** — `head` shows only the first 10 lines by default. A
  short config with 25 lines is silently truncated. Use `cat` or `less` when you need everything.
:::

:::gnu "GNU vs BSD `head`, `tail`, `wc`"
The old forms `head -5 FILE` and `tail -5 FILE` work on both GNU and BSD, but the portable spelling
is `head -n 5` and `tail -n 5`. `tail -f` exists on both; Linux also has `tail -F` (retry if the
file is rotated) and `tail --follow=name`. `wc -c` is bytes on both; macOS `wc -m` counts characters
in the current locale.
:::

:::exam "Exam tip — pick the command and the option"
Questions such as "write a command to display the first 15 lines of `data.txt`" expect
`head -n 15 data.txt`. "Display the last 20 lines and keep watching for new lines" expects
`tail -n 20 -f data.txt`. "Count the lines in `access.log`" is `wc -l access.log`. If asked to view
a file safely without printing it all, answer `less file` and mention `q` to quit, `/text` to search
and `tail -f` for live logs. A common wrong answer is `more`, which is the older pager.
:::

:::checkpoint "Check yourself"
1. Why is `cat` dangerous on a binary file or a multi-gigabyte log?
2. Which keys scroll forward, search, and quit in `less`?
3. What is the default number of lines printed by `head` and `tail`?
4. What does `tail -n +2 data.csv` print, and when is it useful?
5. What does `tail -f app.log` do, and how do you stop it?
6. Why might `wc -l` report one line fewer than your editor shows?
7. How are `wc -l`, `wc -w` and `wc -c` different?
:::
