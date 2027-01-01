:::why "Start strict and small; let failures be visible"

Good scripts are written for the next person (often yourself in six months). The most valuable habit is to write a tiny working script first, then grow it one tested change at a time.

```transcript
$ printf '%s\n' '#!/usr/bin/env bash' 'set -euo pipefail' 'name=${1:-}' 'if [ -z "$name" ]; then echo "name required" >&2; exit 1; fi' 'echo "hi $name"' > safe.sh
$ bash safe.sh 2>&1; echo "status=$?"
name required
status=1
$ bash safe.sh Sam
hi Sam
$ if bash -c 'set -u; echo "$MISSING_VAR"' 2>/dev/null; then echo bad; else echo "unset-fails"; fi
unset-fails
```

- `set -e` exits on an unchecked failing command; `set -u` treats an unset variable as an error; `set -o pipefail` makes a pipeline fail if any stage fails. Together they prevent silent damage; loosen them deliberately around commands whose failure you expect (`cmd || true`, `if cmd; then ...`).
- Quote every variable expansion: `"$name"`, `"$@"`. Unquoted variables undergo word splitting and globbing.
- Validate arguments and inputs at the top, with a usage message showing how to call the script.
- Use meaningful variable names in lowercase or `UPPER_CASE` for constants/environment; do not overwrite `PATH`, `IFS` globally or variables like `$?` (which are managed by the shell).
- Keep each script in one directory with a readable name (`backup.sh`, not `test2.sh`), and run `bash -n` after every edit.
- Add `--help`/`-h` support as soon as a script accepts options, and print usage to stderr on errors, stdout on request.
:::
