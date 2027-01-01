:::why "Defaults, checks, quoting and -- prevent the bug from returning"

Once a bug is understood, fix the class of bug, not just one line. Use `[[ ]]` and quote every expansion that might contain spaces or be empty; provide defaults for optional values (`${UNSET:-fallback}`) so `set -u` is comfortable; check commands with `command -v` before relying on them; guard `cd`; and put `--` before user-supplied paths so names beginning with `-` are treated as operands. Validate arguments once at the start and print usage errors to stderr with a distinct exit status (2).

```transcript
$ bash -c 'set -u; v=${UNSET:-fallback}; printf "[%s]\n" "$v"'
[fallback]
$ if command -v bash >/dev/null; then echo has-bash; fi
has-bash
$ d='my files'; mkdir -p -- "$d"; printf x > "$d/a b.txt"; for f in "$d"/*; do printf '[%s]\n' "$f"; done; wc -c < "$d/a b.txt" | tr -d ' '
[my files/a b.txt]
1
$ bash -c 'cd /no/such/dir 2>/dev/null || { echo "cd failed" >&2; exit 1; }; echo unreachable' 2>&1; echo "status=$?"
cd failed
status=1
```

`command -v name >/dev/null` returns 0 when name exists (builtin, function or executable) and prints nothing. Quoting `"$d"/*` expands the glob safely while keeping the directory prefix; `for f in "$d"/*` iterates the matching file names. Use `printf '%s\n'` rather than `echo` for arbitrary values. After fixing, add a test case that reproduces the original failure (empty variable, space in name, missing directory, CRLF file) so the bug cannot silently return.
:::
