:::why "Arrays fail through missing quotes, wrong expansion and unset elements"

Check these before debugging an array.

## Common mistakes

:::mistake "Using $arr instead of ${arr[@]}"
`$arr` is element 0, not the whole array. Use `"${arr[@]}"` to iterate elements and `"${arr[*]}"` only when you deliberately want one joined string.
:::

:::mistake "Forgetting quotes around array expansions"
`for x in ${arr[@]}` splits elements on whitespace and expands globs; `cmd ${args[@]}` breaks arguments with spaces or empties. Write `"${arr[@]}"` every time.
:::

:::mistake "Using mapfile without -t"
Without `-t`, each element keeps its trailing newline, so `printf '%s'` comparisons fail and paths get corrupted. Use `mapfile -t arr` or `readarray -t arr`.
:::

:::mistake "Assuming associative arrays iterate in insertion order"
`${!map[@]}` order is unspecified. Pipe keys through `LC_ALL=C sort` or iterate a known key list when output must be deterministic.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Create / copy | `a=(x "y z")`, `b=("${a[@]}")` |
| Element / append | `${a[i]}`, `a+=(new)` |
| All elements, quoted | `"${a[@]}"` |
| Count / element length | `${#a[@]}`, `${#a[i]}` |
| Indexes or keys | `"${!a[@]}"` |
| Slice | `"${a[@]:1:2}"`, last element `${a[-1]}` |
| Delete element | `unset 'a[i]'` |
| Read lines / split line | `mapfile -t arr`, `IFS=, read -r -a arr` |
| Associative map | `declare -A m=([k]=v)`, `${m[k]}`, `[[ -v m[k] ]]` |
| Join with separator | `IFS=,; s="${a[*]}"` (save/restore IFS) |

## Checkpoint answers

1. `${arr[1]}` is the second element because indexed arrays start at 0.
2. `"${arr[@]}"` expands to each element as its own word; `"${arr[*]}"` joins them using the first character of IFS.
3. `declare -A map=()` creates an associative array; keys are strings and iteration order is unspecified.
4. `mapfile -t lines < file` stores each line from file without the trailing newline into lines.
5. `IFS=, read -r -a fields <<< "$line"` splits the line on commas, preserving empty fields.
6. Use `"${cmd[@]}"` so argument boundaries, spaces and empty arguments are preserved without eval.
7. Unquoted `${arr[@]}` word-splits each element and expands glob characters, just like any unquoted expansion.

:::
