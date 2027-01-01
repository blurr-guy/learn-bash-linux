:::why "Forgotten locals, captured status and output-versus-return confusion"

These function mistakes appear constantly in reviews and exams.

## Common mistakes

:::mistake "Returning strings with return"
`return hello` is invalid; `return` only accepts a numeric status 0–255. Print the value (`echo hello`) and let the caller capture it with `$(func)`.
:::

:::mistake "Forgetting local on loop counters and scratch variables"
A function that uses `i`, `n` or `name` without `local` overwrites the caller's variable of the same name (including the caller's positional parameter variables via `local`? no, but shell variables yes). Declare every scratch variable local.
:::

:::mistake "Declaring local with command substitution in one command"
`local out=$(cmd)` hides cmd's exit status and can trigger SC2155. Write `local out; out=$(cmd)`.
:::

:::mistake "Expecting variable changes through command substitution"
`out=$(increment)` runs `increment` in a subshell; its global assignments vanish. Only the printed text is captured. Use command substitution for values and ordinary calls when state must change.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Define and call | `f() { ...; }; f arg1 arg2` |
| Function args | `$1`, `$#`, `"$@"` inside the body |
| Local variable / array | `local x=1`, `local -a arr=()` |
| Read-only local | `local -r NAME=value` |
| Name reference | `local -n ref=other` |
| Return status | `return N` (0–255), `if f; then` |
| Print a result | `echo` / `printf`, capture `v=$(f)` |
| Source a library | `source ./lib.sh` or `. ./lib.sh` |
| Local getopts | `local OPTIND=1` before the getopts loop |

## Checkpoint answers

1. A function's `$1`, `$#` and `"$@"` are the arguments passed in its call; the caller's positional parameters are restored when it returns.
2. Variables in functions are global unless declared `local`; `local` variables are visible to the function and callees and restored on return.
3. `return N` sets the function's exit status; output is produced by printing to stdout, e.g. `echo value`, and captured by the caller.
4. `out=$(func)` runs func in a subshell and captures stdout; variable assignments inside func do not persist.
5. `local OPTIND=1` resets the option index so a function's `getopts` loop works every time it is called.
6. `source lib.sh` executes the file in the current shell so its functions become available; `bash lib.sh` runs a child and loses them.
7. Avoid `local out=$(cmd)` because the assignment's status hides a failure from the command; declare local and assign on a separate line.

:::
