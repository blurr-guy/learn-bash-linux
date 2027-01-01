:::why "Real filenames refuse to be simple"
On a Unix filesystem a filename can contain almost any byte except `/` and NUL: spaces, tabs, newlines, quotes, leading dashes, glob characters, even backslashes. Homemade scripts break on these names because they rely on whitespace splitting (`for f in $(ls)`), forget `--` before an option-like name, or print names one per line when newlines are legal. The safe patterns are few and worth memorising: quote, use `--`, glob directly, and use NUL-delimited `find` pipelines.
:::

## Names with spaces and leading dashes

```transcript
$ mkdir nasty && cd nasty && touch -- 'file with spaces.txt' -dash.txt
$ printf '%s\n' *.txt
-dash.txt
file with spaces.txt
$ for f in *.txt; do printf '[%s]\n' "$f"; done
[-dash.txt]
[file with spaces.txt]
$ rm -- -dash.txt
$ printf '%s\n' *.txt
file with spaces.txt
```

- **Quote the loop variable** every time it is used. Globbing in `for f in *.txt` is safe: the shell produces each filename as one word regardless of spaces (the glob happens after splitting).
- **`--` ends options:** `rm -- -dash.txt`, `grep -- -pattern file`, `mv -- "$f" dest`. A file named `-rf` must never be passed to `rm` without `--`.
- Never do `for f in $(ls)` or `for f in $files`: `ls` output is split on whitespace and globbed again.

## NUL-delimited pipelines with find

Newlines are legal in filenames, so a pipeline that separates names with newlines is ambiguous. `find -print0` outputs `name\0` and `read -d ''` reads until NUL:

```transcript
$ mkdir -p tree && cd tree && touch -- 'line one.txt' $'two\nlines.txt'
$ find . -maxdepth 1 -type f -print0 | while IFS= read -r -d '' f; do printf '[%s]\n' "$f"; done
[./line one.txt]
[./two
lines.txt]
```

`read -r` prevents backslash interpretation, `-d ''` sets the delimiter to NUL, and `IFS=` stops trimming leading/trailing whitespace. Combine with `sort -z` when you need deterministic order.

## Rules of thumb

| Hazard | Safe habit |
|---|---|
| Spaces/tabs in names | Quote every expansion: `"$f"` |
| Leading `-` | Use `--` before operands |
| Globs in a variable | Quote it: never let data become a pattern |
| Newlines in names | `find ... -print0` + `read -r -d ''`; avoid parsing `ls` |
| Deleting | Preview with `printf '%s\n'` then use `--` and a validated path |
| Unknown input to `echo` | Use `printf '%s\n' "$var"` |

:::exam "Exam tip — the four-word answer"
If asked why `for f in $(ls)` is wrong, answer with four reasons: word splitting, glob expansion of names, inability to represent newlines, and parsing human output instead of directly globbing or using `find`. The fix is `for f in ./*; do ...` (glob) or `find ... -print0` with `read -d ''`.
:::
