:::why "set -euo pipefail turns silent failures into early exits"

`set -e` (errexit) exits the shell when a simple command fails, unless it is part of a condition (`if`, `while`, `until`), part of a `&&`/`||` list except the last command, or negated with `!`. `set -u` (nounset) makes expanding an unset variable an error. `set -o pipefail` makes a pipeline return the status of its last failing stage, not just the last stage. Together `set -euo pipefail` is the usual strict header. `set -x` traces commands, and `set +e`/`set +u` turn options back off locally.

```transcript
$ bash -c 'set -e; false; echo not-reached'; echo "status=$?"
status=1
$ bash -c 'set -u; echo "$MISSING"' 2>/dev/null; echo "status=$?"
status=127
$ bash -c 'set -o pipefail; false | true; echo "status=$?"'
status=1
$ bash -c 'set -e; if false; then :; fi; false || echo recovered'
recovered
```

Strict mode has sharp edges: a failing command inside `$(...)` assigned with `local` may or may not abort as expected, `(( count++ ))` returns failure when the old value is 0, and `grep` returning 1 for "no match" is normal. Handle expected failures explicitly with `if cmd; then ... else ... fi` or `cmd || true`. For user-provided variables use `${VAR:-default}` under `set -u`. Write `set -euo pipefail` immediately after the shebang in every serious script and test error paths.
:::
