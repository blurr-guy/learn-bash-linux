:::why "Help goes to stdout and exit 0; usage errors go to stderr and exit 2"

A well-behaved script accepts `-h`/`--help`, validates everything before doing work, and uses consistent exit codes: `0` success (including help), `2` usage/option errors, `1` runtime failure (missing file, failed check). `getopts` handles short options; to also accept long options such as `--verbose` or `--output=FILE`, write a single manual loop over `"$@"`:

```bash
while [ "$#" -gt 0 ]; do
  case $1 in
    -v|--verbose) verbose=1; shift ;;
    -h|--help) usage; exit 0 ;;
    --) shift; break ;;
    -*) printf 'tool: unknown option: %s\n' "$1" >&2; exit 2 ;;
    *) break ;;
  esac
done
```

`usage()` should show the exact invocation. Print it to **stdout** when the user asked for help (`-h`), and to **stderr** when the script is rejecting bad input, then exit 2. Do not mix diagnostics into stdout: data output stays parseable. Validate numbers and files before creating or modifying anything, and support `--` so a filename like `-v` can still be passed.

```transcript
$ printf '%s\n' '#!/usr/bin/env bash' 'usage() { echo "usage: tool.sh [-v] FILE"; }' 'verbose=0' 'while [ "$#" -gt 0 ]; do case $1 in -v|--verbose) verbose=1; shift;; -h|--help) usage; exit 0;; --) shift; break;; -*) echo "tool: unknown option: $1" >&2; exit 2;; *) break;; esac; done' 'echo "verbose=$verbose file=${1:-none}"' > tool.sh
$ bash tool.sh --help; echo "status=$?"
usage: tool.sh [-v] FILE
status=0
$ bash tool.sh --verbose data.txt
verbose=1 file=data.txt
$ bash tool.sh --bad 2>&1; echo "status=$?"
tool: unknown option: --bad
status=2
$ bash tool.sh -- -v
verbose=0 file=-v
```

If you need options mixed after operands, say so in the help and either support it explicitly (GNU-style) or stop at the first operand and document that; `getopts` chooses the latter. Never use `eval` to parse arguments: a manual loop or `getopts` is safer and clearer.
:::
