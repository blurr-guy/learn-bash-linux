:::why "Most shell bugs are quoting bugs"
When a script fails only on some machines, or deletes the wrong files, the cause is almost always an unquoted expansion or a mistaken assumption about when globs expand. This closing section gathers the mistakes examiners probe, a compact cheat sheet for the whole module and the answers to the checkpoints from sections 01–05.
:::

## Common mistakes

:::mistake "rm $files or rm $(find ...)"
Unquoted variables are split on whitespace and re-globbed. A filename with a space becomes two `rm` arguments; a filename containing `*` can expand to more files. Quote arrays and variables (`"$f"`), or pipe NUL-delimited `find -print0` into `while IFS= read -r -d '' f; do rm -- "$f"; done`.
:::

:::mistake "Using single quotes when you need expansion"
`echo 'Today is $date'` prints the literal text. Use double quotes for expansion: `echo "Today is $date"`. Conversely `echo "Price: $5"` expands variable `$5` (usually empty); escape it as `"\$5"` or use single quotes for text containing literal dollars.
:::

:::mistake "Expecting {a,b} to match files"
Brace expansion is text generation and always produces words, even if no such file exists. `ls *.{jpg,png}` prints an error for each missing extension unless `nullglob` is set; `rm *.{jpg,png}` is worse because the literal pattern itself gets removed or errors. Glob and quote carefully, or enable `nullglob` deliberately.
:::

:::mistake "Forgetting -- with option-like names"
`rm -dash.txt` is parsed as options `-d`, `-a`, … and usually fails or does something unexpected. Use `rm -- -dash.txt` or `rm ./-dash.txt`. The same applies to `cp`, `mv`, `grep` and most tools.
:::

:::mistake "Quoting $@ inside double quotes wrongly"
`"$@"` is correct: it preserves each argument separately and preserves spaces inside arguments. `"$*"` merges all arguments with the first IFS character; unquoted `$@` splits arguments again. Always write `for arg in "$@"` and forward with `"$@"`.
:::

## Cheat sheet

| Task | Pattern or command |
|---|---|
| Match any string in a filename | `*` |
| Match exactly one character | `?` |
| Match one of a set or range | `[abc]`, `[a-z]`, `[!0-9]` |
| Generate words from a list | `{red,green,blue}` |
| Generate a numeric/letter sequence | `{1..10}`, `{01..12}`, `{a..z}`, `{1..9..2}` |
| Make a quick backup name | `cp notes.txt{,.bak}` |
| Match a group of extensions | `shopt -s extglob; *.@(jpg|png)` |
| Literal text, no expansion | `'...'` |
| Expand variables but protect spaces/globs | `"..."` |
| Escape one special character | `\ `, `\$`, `\*`, `\\` |
| Print a literal single quote | `'it'\''s'` |
| Avoid word splitting of variables | `"$var"` |
| Keep arguments separate | `"$@"` |
| Safe recursion over any filename | `find DIR -print0` with `IFS= read -r -d ''` |
| Disable globbing globally | `set -f` (re-enable with `set +f`) |

## Checkpoint answers

**Section 01**

1. `*` matches any run of characters (including none); `?` matches exactly one character; `[...]` matches one character from the listed set or range.
2. `[!0-9]` matches any single character that is not a digit. `[^0-9]` is an equivalent Bash spelling.
3. A leading dot must be matched explicitly; `*` skips `.hidden`, while `.*` would match it.
4. An unmatched pattern is left as-is on the command line, so `*.md` is passed literally. `shopt -s nullglob` makes it disappear; `shopt -s failglob` makes it an error.

**Section 02**

1. Brace expansion is pure text generation performed before command execution; it does not check whether the files exist.
2. `{1..5}` gives `1 2 3 4 5`; `{1..10..2}` gives `1 3 5 7 9`; `{01..12}` zero-pads each number.
3. `cp report.txt{,.bak}` expands to `cp report.txt report.txt.bak`.
4. Turn on extglob with `shopt -s extglob`; `*.@(jpg|png)` matches `.jpg` or `.png`, and `!(pattern)` matches anything that is not the pattern.

**Section 03**

1. Single quotes treat every character literally — no variable, command or arithmetic expansion. Double quotes expand those but still stop splitting and globbing.
2. `hello\ world` is the single word `hello world`.
3. `'it'\''s'` closes the quote, escapes a single quote, and reopens, producing `it's`.
4. `printf '%s\n' "$f"` keeps `my file.txt` as one argument; unquoted it would become two.

**Section 04**

1. Order: brace expansion, tilde expansion, parameter/command/arithmetic expansion, word splitting, pathname expansion, quote removal.
2. Unquoted `$x` splitting and globbing; `"$x"` is a single argument with no globbing.
3. `"$@"` expands each positional parameter as a separate word preserving its content; `"$*"` joins all parameters into one word using the first character of IFS.
4. Bash reports `ambiguous redirect` when a redirection target like `*.txt` expands to more than one word.

**Section 05**

1. `for f in $(ls)` breaks on whitespace splitting, re-expands glob characters in filenames, cannot represent newlines in names and parses human-readable `ls` output. Use `for f in ./*` or `find -print0`.
2. `rm -- "$f"` or `rm "./$f"`.
3. `IFS=` stops `read` trimming whitespace, `-r` stops backslash interpretation and `-d ''` switches the delimiter to NUL; together they read any filename from `find -print0`.
4. `printf '%s\n' "$f"` prints the data literally, avoiding echo's flag and backslash quirks.
