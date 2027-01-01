:::why "Bracket spacing, numeric vs string tests and pattern quoting"

Read these before writing the next condition; almost every confusing branch is caused by one of them.

## Common mistakes

:::mistake "Using [ without spaces or quotes"
`if [$x -eq 1]` fails because `[` is a command that needs spaces, and `[ -n $x ]` breaks when `x` is empty. Write `[[ $x -eq 1 ]]` or `[ "$x" -eq 1 ]`.
:::

:::mistake "Comparing numbers with = or strings with -eq"
`[[ 10 = 2 ]]` is false while `[[ 10 -eq 2 ]]` is false too, but `[[ 09 -eq 9 ]]` fails as invalid octal in `[[ ]]`? Use `(( 10#$a -eq 10#$b ))` for user digits; use `=`/`==` only for strings.
:::

:::mistake "Quoting the right side of a [[ == pattern ]]"
`[[ $f == "*.txt" ]]` compares literally to `*.txt`; `[[ $f == *.txt ]]` matches the pattern. Do the opposite for variables holding literal text: `[[ $s == "$prefix"* ]]`.
:::

:::mistake "Expecting a && list to behave like a boolean value"
`[ -f "$f" ] && echo found` returns non-zero and prints nothing when the file is missing, which may fail `set -e` at the end of a function or script. Use `if [ -f "$f" ]; then ...; fi` and `|| true` only when failure is intentional.
:::

## Cheat sheet

| Task | Bash syntax |
|---|---|
| If / elif / else | `if cmd; then ...; elif cmd2; then ...; else ...; fi` |
| Empty / non-empty string | `[[ -z $s ]]`, `[[ -n $s ]]` |
| String equality | `[[ $a == "$b" ]]` |
| Glob pattern | `[[ $f == *.log ]]` |
| Integer compare | `(( a > b ))`, `[[ $a -lt $b ]]` |
| Regex capture | `[[ $s =~ ^([a-z]+)-([0-9]+)$ ]]` then `${BASH_REMATCH[1]}` |
| Multi-way pattern | `case $x in a|b) ... ;; *) ... ;; esac` |
| Negate / combine | `! cmd`, `cmd1 && cmd2`, `cmd1 || cmd2` |

## Checkpoint answers

1. `0` is true; non-zero is false.
2. `[[ ]]` is a keyword that does not word-split or glob its operands and supports patterns, regex and logical operators; `[ ]` is a command requiring quoted expansions and spaces.
3. `[[ $name == A* ]]` matches values starting with A; quoting `"A*"` would compare literally.
4. `[ -f path ]` tests a regular file, `[ -d path ]` a directory, `[ -L path ]` a symlink, `[ -s path ]` existence and non-zero size.
5. `=~` performs an extended regular-expression match; captures land in `BASH_REMATCH`.
6. `;;` ends a branch; the next pattern is tested from the top. `*)` is the conventional default branch.
7. Prefer `if cmd; then ...; fi`; `&&`/`||` chains return the status of the last command executed and are error-prone as fake booleans.

:::
