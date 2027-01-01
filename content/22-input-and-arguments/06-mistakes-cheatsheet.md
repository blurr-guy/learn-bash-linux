:::why "Lost variables, eaten backslashes and unreset OPTIND"

Reading and argument parsing have classic failure modes. Check these before debugging the rest of the script.

## Common mistakes

:::mistake "Looping in a pipeline and losing updates"
`printf '...' | while read -r line; do total=$((total+1)); done; echo "$total"` prints the old total because the loop runs in a subshell. Use input redirection (`done < file`) or process substitution (`done < <(cmd)`).
:::

:::mistake "Omitting IFS= or -r in read loops"
Plain `read line` trims leading/trailing spaces/tabs and interprets backslashes. Write `IFS= read -r line` and add `|| [ -n "$line" ]` to process a final line without a newline.
:::

:::mistake "Using for over command output"
`for f in $(ls)` or `for line in $(cat file)` splits on all whitespace and expands globs. Use `while IFS= read -r` for lines (files) and globs or `find -print0` for filenames.
:::

:::mistake "Referencing $1 without checking $#"
Under `set -u`, `$1` with no arguments aborts with `unbound variable`; without `set -u` it is empty silently. Check `$#` or use `${1:-default}` deliberately.
:::

:::mistake "Forgetting to reset OPTIND"
A second `getopts` loop in the same shell/function starts at the old `OPTIND` and does nothing. Set `OPTIND=1` (and make it `local OPTIND` in functions) before each parse.
:::

:::mistake "Assuming options can appear anywhere"
`getopts` stops at the first non-option argument: `script file -v` leaves `-v` as an operand. Accept options first or use a manual parser that documents mixed order.
:::

## Cheat sheet

| Task | Code |
|---|---|
| Read a line unchanged | `IFS= read -r line` |
| Read whole file safely | `while IFS= read -r line \|\| [ -n "$line" ]; do ...; done < file` |
| Split on colon | `IFS=: read -r a b c` |
| Read into array | `read -r -a fields <<< "$line"` |
| Timeout a read | `read -r -t 5 answer` |
| NUL-delimited read | `IFS= read -r -d '' item` |
| Argument count / all args | `$#` / `"$@"` |
| Drop first N args | `shift N` |
| Parse short options | `while getopts ':ab:c' opt; do ...; done` |
| Consume parsed options | `shift $((OPTIND - 1))` |
| End of options | `--` |

## Checkpoint answers

1. `-r` stops backslash interpretation, preserving backslashes literally; `IFS=` stops whitespace trimming and word splitting.
2. `|| [ -n "$line" ]` keeps the loop body running for a final line that lacks a trailing newline, because `read` returns non-zero at EOF even after assigning the partial line.
3. `$#` is the argument count, `"$@"` expands each argument separately, and `shift N` drops the first N positional parameters.
4. In `getopts`, `OPTARG` holds an option's argument and `OPTIND` is the index of the next argument to process; reset both with `OPTIND=1`.
5. With a leading `:` in OPTSTRING, missing arguments set `opt` to `:` and `OPTARG` to the option letter; invalid options set `opt` to `?` and `OPTARG` to the invalid character, with no automatic diagnostics.
6. A pipeline stage runs in a subshell, so variable changes inside `cmd | while read ...` are lost. Redirect input into the loop or use process substitution.
7. `--help` is a successful request: print usage to stdout and exit 0. Usage errors go to stderr with a non-zero status (commonly 2).

:::
