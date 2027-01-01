:::why "A strict header, small functions and a main entry point make scripts predictable"

A reliable Bash script starts with a portable shebang `#!/usr/bin/env bash`, the strict header `set -euo pipefail`, constants marked `readonly`, lowercase local variables, and a `main` function invoked at the bottom as `main "$@"`. Put user-visible errors on stderr with a `usage` helper, keep functions short and single-purpose, and use `printf` instead of `echo` for arbitrary data. Comments explain *why* (constraints, workarounds), not *what* the next line obviously does.

```transcript
$ bash -c 'set -euo pipefail; f() { local x=${1:-default}; printf "[%s]\n" "$x"; }; f; f value'
[default]
[value]
$ bash -c 'readonly LIMIT=3; echo "$LIMIT"; LIMIT=4' 2>/dev/null; echo "status=$?"
3
status=1
$ bash -c 'set -euo pipefail; main() { local name=$1; printf "hello %s\n" "$name"; }; if [ "$#" -ne 1 ]; then echo "usage: main NAME" >&2; exit 2; fi; main "$@"' 2>&1; echo "status=$?"
usage: main NAME
status=2
$ bash -c 'set -euo pipefail; main() { local name=$1; printf "hello %s\n" "$name"; }; main "$@"' _ Ada
hello Ada
```

The body of a script should be function definitions and a single `main "$@"`; that way nothing executes while functions are defined and you can source the file in tests. `readonly NAME=value` makes accidental reassignment fail under strict mode; use UPPER_CASE for exported or constant names and lowercase for locals. In `main`, validate arguments once, then do the work. Two-space indentation, one command per line, and no parsing of `ls` output make reviews fast. If a script needs a non-obvious option, add `--help` printing the usage to stdout and exit 0.
:::
