:::why "Debugging traps, trace prefixes and safe idioms to memorise"

Review these before your next debugging session.

## Common mistakes

:::mistake "Debugging on the production copy"
Running `bash -x` is only safe when traced data is not sensitive; set `PS4` and `BASH_XTRACEFD` or disable xtrace around the sensitive block. Copy the script and inputs into a scratch directory before experimenting.
:::

:::mistake "Using echo to print trace lines with set -x"
Debug traces printed with `echo` go to stdout and pollute output that pipelines and tests consume. Trace with `set -x` (stderr) or write diagnostics to stderr; keep stdout for results.
:::

:::mistake "Fixing only the symptom"
Quoting one variable avoids today's crash but the next file with a space fails again. Audit every expansion, use `[[ ]]`, and add `--` to external commands.
:::

:::mistake "Running a CRLF script without checking it"
If a script fails with `\r: command not found` or strange argument errors, check for carriage returns with `grep -c $'\r' script.sh` before chasing other causes.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Parse without executing | `bash -n script.sh` |
| Trace from start | `bash -x script.sh` |
| Trace a region | `set -x; ...; set +x` |
| Trace prefix with line | `PS4='+${LINENO}: '` |
| Trace to a file descriptor | `exec 9>trace.log`, `BASH_XTRACEFD=9` |
| Show input lines as read | `bash -v script.sh` (or `set -v`) |
| Static analysis | `shellcheck script.sh` |
| Show variable exactly | `declare -p var` |
| Show command kind | `type -t name`, `command -v name` |
| ERR trap with line | `set -Ee; trap 'echo "ERR $LINENO $?"' ERR` |
| Detect CRLF | `grep -c $'\r' file` |
| Strip CR | `tr -d '\r' < in > out` |
| Clean environment | `env -i bash --noprofile --norc script.sh` |

## Checkpoint answers

1. `bash -n` parses the script and reports syntax errors without running it; it cannot detect unquoted expansions or logic errors.
2. `set -x` prints each command after expansion to stderr, prefixed by `PS4`.
3. Set `PS4='+${LINENO}: '` so each trace line begins with the source line number.
4. `BASH_XTRACEFD=9` sends xtrace output to descriptor 9; open it with `exec 9>trace.log`.
5. `[ $x = y ]` errors with status 2 when x is empty; `[[ $x = y ]]` safely compares and returns 1.
6. `cd /missing` fails with status 1 but the script continues in the old directory unless checked; use `cd -- "$dir" || exit 1`.
7. CRLF adds a trailing `\r`; detect with `grep -c $'\r' file` and remove with `tr -d '\r'`.
8. `set -u` reports expanding an unset variable, catching typos early.

:::
