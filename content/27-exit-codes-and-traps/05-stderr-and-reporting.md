:::why "Keep stdout for data, send errors to fd 2 and map failures to statuses"

Scripts are often used in pipelines, so **stdout must contain only data**. Error messages, warnings and progress go to **stderr** (file descriptor 2). `echo "usage: ..." >&2` is the basic idiom. `exec 2>errlog` redirects all stderr for the rest of the script; `command 2>/dev/null` discards an expected diagnostic; `command 2>&1` merges into wherever stdout goes. Never parse human-readable error text to detect failure—use the exit status.

```transcript
$ bash -c 'echo out; echo err >&2' 2>/dev/null
out
$ bash -c 'echo out; echo err >&2' 2>&1 | tr a-z A-Z
OUT
ERR
$ bash -c 'exec 2>/dev/null; echo visible; echo hidden >&2'
visible
$ bash -c 'f() { echo "f: bad input" >&2; return 2; }; if f; then :; else echo "caught $?"; fi' 2>/dev/null
caught 2
```

A small `die` helper improves consistency: `die() { printf '%s: %s\n' "$0" "$*" >&2; exit 1; }` (use exit 2 for usage errors). Because `exit` inside a function exits the whole script, use it only for fatal errors; libraries should `return 1` instead. Write status checks explicitly (`if ! cmd; then die "..."`) rather than crying wolf in logs. Avoid `set -x` in production output—redirect trace to a file or use it only while debugging.
:::
