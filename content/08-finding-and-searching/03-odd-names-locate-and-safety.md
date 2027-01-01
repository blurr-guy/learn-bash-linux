:::why "Real file names are not tidy"
The examples in tutorials use `report.txt`. Real directories contain `report final v2.txt`, a file
called `-dash`, a name with an apostrophe, a Unicode name and occasionally a name with a newline in
it. A pipeline that works on tidy names can silently split one file into two arguments, overwrite
the wrong file, or skip a match entirely. The fix is not to rename everything by hand; it is to use
NUL-separated data and commands that never re-parse a path.
:::

## What "odd" means to a shell

A shell splits unquoted text on **IFS** characters — space, tab and newline by default. It also
performs pathname expansion on `*`, `?` and `[`. Both behaviours are convenient at a prompt and
dangerous when a file name is data:

| Name | What a naive pipeline sees | What can go wrong |
|---|---|---|
| `a b.txt` | two words | copied as two files, or "not found" |
| `it's.txt` | a quote | an unterminated string in a generated command |
| `-dash.txt` | an option | `rm -dash.txt` tries to remove an option |
| `new⏎line.txt` | two lines | one file becomes two records |
| `café.md` | bytes | locale-dependent matching or sorting |

The rule that solves almost all of it: **keep paths as NUL-separated bytes until the last possible
moment**, and pass them as separate arguments, never as text that a shell will re-split.

## See the problem

```transcript
$ mkdir odd
$ printf 'one\n' > 'odd/a b.txt'
$ printf 'two\n' > "odd/it's.txt"
$ printf 'three\n' > 'odd/-dash.txt'
$ printf 'four\n' > $'odd/new\nline.txt'
$ find odd -type f | sort | wc -l
5
$ find odd -type f | sort
line.txt
odd/-dash.txt
odd/a b.txt
odd/it's.txt
odd/new
$ find odd -type f -print0 | sort -z | xargs -0 -n1 printf '[%s]\n'
[odd/-dash.txt]
[odd/a b.txt]
[odd/it's.txt]
[odd/new
line.txt]
$ find odd -type f -print0 | sort -z | xargs -0 -n1 wc -l
1 odd/-dash.txt
1 odd/a b.txt
1 odd/it's.txt
1 'odd/new'$'\n''line.txt'
$ find odd -type f -print0 | xargs -0 grep -Hn 'two'
odd/it's.txt:1:two
$ ls -- 'odd/-dash.txt'
odd/-dash.txt
$ find odd -type f -name '-dash.txt' -print0 | xargs -0 -n1 printf '%s\n'
odd/-dash.txt
$ mkdir -p links/real
$ printf 'target\n' > links/real/target.txt
$ ln -s real/target.txt links/link.txt
$ find links -type l | sort
links/link.txt
$ find links -type f | sort
links/real/target.txt
$ find -L links -type f | sort
links/link.txt
links/real/target.txt
```

There are **four** files, but `find`'s default output is newline-separated, so `wc -l` counts five
lines. The `new⏎line.txt` file has become two records: `odd/new` and `line.txt`. A loop over that
output would try to open those two names separately and fail on both. The transcript then shows the
NUL-safe version of each step; the remaining sections refer back to it.

:::mistake "The classic word-splitting loop"
- **What people write:** `for f in $(find . -name '*.txt'); do cp "$f" backup/; done`
- **What happens:** `$(...)` is split on spaces and newlines before the loop starts, so
  `a b.txt` becomes two iterations and `new⏎line.txt` becomes two.
- **The fix:** use `find … -exec cp {} backup/ \;` or `find … -print0 | while IFS= read -r -d '' f;
  do cp -- "$f" backup/; done`. The `-d ''` makes `read` consume NUL-delimited records; the `-r`
  stops backslash processing.
:::

## The safe pipeline: -print0 and xargs -0

`-print0` writes each path followed by a NUL byte (`\0`) instead of a newline. NUL cannot appear in
a file name, so it is an unambiguous separator. `xargs -0` reads that format and passes each path
as one argument, without shell parsing.

`sort -z` is the GNU option that sorts NUL-delimited records; without it, `sort` would sort lines
and split the newline name again. On macOS, `sort -z` is not available, so skip the sort or use a
tool that understands NUL. `xargs -0 -n1` runs `printf` once per path with the path as one argument,
which is why the brackets enclose the whole name, including the newline.

The same pipeline works with real commands:

`wc -l` received **one** path for the newline file and counted one line, then quoted the awkward
name in its own output (`'odd/new'$'\n''line.txt'` is GNU's shell-escape quoting) so the line stays
unambiguous. The important part is that `find` and `xargs` passed one argument; the display format
of `wc` is a separate issue. When you need machine-readable output, keep the path in a NUL stream
and format it yourself.

:::tip "Test with a hostile name"
When you write a script that walks a directory, create a file called `a b.txt` and one called
`new⏎line.txt` in a scratch directory and run your script there. If it survives both, it will
survive almost anything a user can create. If it does not, replace the `$(find …)` loop with
`-print0` and `xargs -0`.
:::

## Leading dashes and the end-of-options marker

A path that begins with `-` looks like an option to every command that parses options. `find`'s
`-name` test is safe because the pattern is the argument of `-name`, but `rm`, `cp`, `mv` and `grep`
need help. The POSIX convention is `--`: everything after it is an operand, even if it starts with
a dash.

For `grep`, a pattern that begins with `-` needs `-e` or `--`:
`grep -e '-dash' file` or `grep -- '-dash' file`. For `rm`, use `rm -- "$file"`. When a path comes
from `find`, it usually starts with `./` or a directory name, so it is safe, but a user-supplied
path is not.

## locate: the index, not the tree

`find` walks the file system every time. `locate` reads a pre-built database, so it is almost
instant, but it only knows what was in the database when `updatedb` last ran. A file created five
minutes ago may be invisible; a file deleted yesterday may still appear.

```text
Typical locate output (the exact paths depend on the machine and the index age):

$ locate sshd_config
/etc/ssh/sshd_config
/usr/share/man/man5/sshd_config.5.gz
```

| Tool | Speed | Freshness | Needs root? | Good for |
|---|---|---|---|---|
| `find` | walks the tree | always current | no | exact, scriptable searches |
| `locate` | reads an index | as of last `updatedb` | usually `updatedb` does | "where is that system file?" |
| `mlocate`/`plocate` | indexed | same caveat | same | large systems, interactive use |

`updatedb` is usually run by a timer (cron or systemd) and often requires root to update the
system-wide index. On minimal containers and some macOS setups `locate` is not installed at all.
For those reasons, **do not use `locate` in a checker or a portable script**; use `find` when the
answer must be correct now, and treat `locate` as an interactive convenience.

:::gnu "GNU vs BSD: -print0, xargs -0 and locate"
GNU `find` and BSD `find` both support `-print0`; GNU `xargs` and BSD `xargs` both support `-0`.
GNU `xargs` runs the command once even with empty input unless you add `-r`; BSD `xargs` does not
run it at all by default. GNU `locate` is often `mlocate` or `plocate`; macOS ships `mdfind` for
Spotlight and may not have `locate` until you run `sudo launchctl load -w
/System/Library/LaunchDaemons/com.apple.locate.plist`. Keep `locate` out of scripts.
:::

## Symbolic links: follow or not?

By default `find` does not follow symbolic links; it reports the link itself with `-type l`. Use
`-L` to follow links (and then `-type f` can match the target). Following links can escape the
starting tree or loop forever, so use it deliberately.

The last `find` command in the transcript reports both the link and the target because `-L` follows the link and `-type f`
then tests the target. Without `-L`, the link is `-type l`, not `-type f`.

## A safe search recipe

For any search that will feed another command:

1. **Bound the start:** `find project -maxdepth 4 …`, never `find / …` unless you mean it.
2. **Bound the type:** `-type f` for content, `-type d` for structure.
3. **Prove the list:** run with `-print` first and read it.
4. **Use NUL:** add `-print0` and `xargs -0` (or `-exec … +`) when the names may be odd.
5. **Quote every expansion:** `"$file"`, `-- "$file"`, and no `$(find …)` in a `for` list.

:::exam "Exam tip — why NUL, not newline?"
A frequent short-answer question is: *"Why is `find -print0 | xargs -0` preferred over
`find | xargs`?"* The answer has two parts: a newline is a legal character in a file name, so
newline-separated output is ambiguous; NUL is not a legal character in a file name, so it is an
unambiguous delimiter. Mention that `xargs -0` also avoids re-parsing quotes and spaces, and that
`-exec … +` achieves the same safety without a pipe.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Why does `find . -type f | wc -l` sometimes report more files than exist?
2. What does `-print0` change about find's output?
3. What does `xargs -0` expect, and why is it safer than plain `xargs`?
4. How do you delete a file whose name starts with a dash?
5. Why should a portable script avoid `locate`?
6. What is the difference between `find links -type f` and `find -L links -type f`?
:::
