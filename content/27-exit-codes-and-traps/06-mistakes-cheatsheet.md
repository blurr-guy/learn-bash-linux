:::why "Status, traps and strict mode pitfalls that bite real scripts"

Most exit-status bugs are ordering or quoting mistakes.

## Common mistakes

:::mistake "Reading $? after another command"
`cmd; echo something; rc=$?` saves echo's status, not cmd's. Capture immediately: `cmd; rc=$?`.
:::

:::mistake "Expecting set -e to catch everything"
Commands in `if`/`while` conditions, on the left of `&&`/`||`, inside pipelines without pipefail, or functions called in a condition do not trigger errexit the way beginners expect. Handle failures explicitly.
:::

:::mistake "Single quotes vs double quotes in trap"
`trap "rm -f $tmp" EXIT` expands `$tmp` when the trap is **registered** (often empty), while `trap 'rm -f -- "$tmp"' EXIT` expands when the trap fires. Use single quotes (and consider `--` before paths) in trap commands.
:::

:::mistake "Losing the exit status in an EXIT trap"
An EXIT trap that runs commands and then falls off the end may leave a different status. Save `rc=$?` first and finish with `exit "$rc"` if you must preserve it.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Exit with status | `exit 0`, `exit 1`, `exit "$rc"` |
| Last status | `$?` (capture immediately) |
| Strict header | `set -euo pipefail` |
| Trace / disable option | `set -x`, `set +e`, `set +o pipefail` |
| Stage statuses | `${PIPESTATUS[@]}` right after a pipeline |
| Run cleanup at exit | `trap 'rm -rf -- "$tmp"' EXIT` |
| Preserve status in trap | `trap 'rc=$?; cleanup; exit "$rc"' EXIT` |
| Handle signals | `trap 'echo interrupted; exit 130' INT TERM` |
| Error output | `echo "msg" >&2` |
| Redirect stderr for script | `exec 2>err.log` |

## Checkpoint answers

1. Exit status 0 means success; non-zero means failure. A script returns its last command's status or the value passed to `exit`.
2. `set -e` exits on an unchecked failing command; `set -u` errors on unset variable expansion; `set -o pipefail` makes a pipeline fail if any stage fails.
3. `PIPESTATUS` is an array of each pipeline stage's exit status for the most recent pipeline; copy it immediately before another command overwrites it.
4. `trap 'commands' EXIT` runs commands when the shell exits for any reason; use it to remove temporary files and directories.
5. 126 means the file was found but could not be executed; 127 means command not found; 128+N means terminated by signal N.
6. Use single quotes so variables expand when the trap fires, not when it is registered.
7. Save `$?` into a variable first, run cleanup, then `exit "$rc"` so the original status is preserved.

:::
