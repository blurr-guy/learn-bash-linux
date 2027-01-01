:::why "Regex bugs are usually one unescaped character"

Most regex failures are not deep theory: a dot matched everything, a quantifier bound to the wrong character, or shell quoting expanded `$` or `*` before grep saw the pattern. This section lists the traps, a compact reference, and checkpoint answers.

## Common mistakes

:::mistake "Forgetting to quote the pattern"
`grep -E ^[0-9]+$ file` lets the shell interpret the brackets as a glob and may expand it against filenames. Always write `grep -E '^[0-9]+$' file` (single quotes) so the regex reaches grep unchanged.
:::

:::mistake "Using an unescaped dot"
`.` matches any character. `grep -E '192.0.2.10'` would also match `192x0y2z10`; write `grep -F '192.0.2.10'` for fixed strings or escape every dot: `grep -E '192\.0\.2\.10'`.
:::

:::mistake "BRE syntax inside grep -E"
Inside `grep -E`, `\+`, `\?`, `\(` and `\|` mean literal or have surprising effects. In ERE use `+ ? ( |` directly and escape them only to match literally.
:::

:::mistake "Matching a substring when you meant the whole line"
`[0-9]+` matches inside `abc123def`. Anchor with `^...$` or use `grep -x` when the entire line must be numeric.
:::

:::mistake "Expecting [0-9]{4} without -E in plain grep"
Plain `grep` is BRE where intervals require backslashes: `grep '\{4\}'`. Prefer `grep -E` so the ERE pattern works as written.
:::

## Cheat sheet

| Need | Syntax |
|---|---|
| Extended regex | `grep -E 'PATTERN' file` |
| Match whole line / whole word | `grep -x` / `grep -w` |
| Print only matches | `grep -Eo 'PATTERN' file` |
| Count matching lines | `grep -c` |
| Quiet test in an `if` | `if grep -qE 'PATTERN' file; then ...` |
| Match start/end | `^`, `$`, blank line `^$` |
| One of a set / range / not | `[abc]`, `[a-z]`, `[^0-9]` |
| POSIX class | `[[:digit:]]`, `[[:alpha:]]`, `[[:space:]]` |
| Repeat 2 to 4 times | `{2,4}` (ERE) |
| Optional / one or more / zero or more | `?`, `+`, `*` |
| Group and capture in Bash | `[[ $s =~ ^([a-z]+)-([0-9]+)$ ]]` → `${BASH_REMATCH[1]}`, `${BASH_REMATCH[2]}` |
| Literal fixed string | `grep -F 'a.b*c' file` |

## Checkpoint answers

1. ERE `+`, `?`, `( )`, `{ }`, `|` are written with backslashes in BRE: `\+`, `\?`, `\( \)`, `\{ \}`, `\|`.
2. `^` anchors to start of line and `$` to end; `^foo$` matches only a line that is exactly `foo`.
3. `grep -Eo '[0-9]+'` prints each run of digits on its own line instead of the whole matching line.
4. `grep -c` counts matching lines; `grep -n` prints line numbers with the matching lines.
5. Quote patterns in single quotes so the shell does not glob brackets or expand `$`; escape dots to match them literally; anchor with `^`/`$` for whole-line validation.

:::
