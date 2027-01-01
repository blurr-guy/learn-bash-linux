:::why "Most loop bugs are subshell state, splitting and missing termination"

Check these before writing another loop.

## Common mistakes

:::mistake "Losing variables after a pipeline"
`printf '...' | while read -r line; do count=$((count+1)); done; echo "$count"` echoes the old count because the loop ran in a subshell. Use `done < file` or `done < <(command)`, or `shopt -s lastpipe` in a script with job control off.
:::

:::mistake "Looping over command output with for"
`for x in $(ls)` splits on spaces, expands globs and drops blank lines. Use a glob `for f in *.txt`, an array, or `while IFS= read -r -d ''` with `find -print0`.
:::

:::mistake "Forgetting IFS= and -r in read loops"
Plain `read line` strips leading/trailing whitespace and eats backslashes; `read -r` without `IFS=` still trims. Use `IFS= read -r line || [ -n "$line" ]`.
:::

:::mistake "Leaving whitespace around assignments"
`n = $((n+1))` runs a command named n; write `n=$((n + 1))`. Inside `(( ))`, spaces are fine and `$` is optional.
:::

:::mistake "Infinite loops and off-by-one counters"
A `while` whose condition never turns false or a `read` loop that does not consume a line hangs the script. Test tiny inputs, watch `continue` statements that skip the increment, and use `for ((i=0; i<n; i++))` for counted loops.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Loop over arguments | `for x in "$@"; do ...; done` |
| C-style counter | `for ((i = 0; i < n; i++)); do ...; done` |
| While condition | `while cmd; do ...; done` |
| Until condition | `until cmd; do ...; done` |
| Skip / stop | `continue`, `continue 2`, `break`, `break 2` |
| Safe line loop | `while IFS= read -r line \|\| [ -n "$line" ]; do ...; done < file` |
| Safe file-name loop | `while IFS= read -r -d '' f; do ...; done < <(find dir -print0)` |
| Current-shell stream | `while ...; done < <(cmd)` |
| Append elements | `out+=("$item")` |

## Checkpoint answers

1. `for x in "$@"` loops over positional parameters safely; omitting `in "$@"` defaults to the same list, but always quote `"$@"` when writing it.
2. `while` repeats while its condition succeeds (status 0); `until` repeats while its condition fails (status non-zero).
3. `break` exits the innermost loop; `continue` skips to the next iteration; an optional number targets outer enclosing loops.
4. Use `while IFS= read -r line || [ -n "$line" ]; do ...; done < file` so whitespace and backslashes survive and a final unterminated line is still processed.
5. A pipeline puts the loop in a subshell, so variable changes disappear. Redirect input into the loop with `< file` or use process substitution `< <(cmd)`.
6. `-print0` emits NUL-terminated paths and `IFS= read -r -d ''` reads up to NUL, handling spaces, globs and newlines in file names safely.
7. A C-style `for ((i=0; i<${#arr[@]}; i++)); do echo "${arr[i]}"; done` iterates indexes; `for x in "${arr[@]}"` iterates values.

:::
