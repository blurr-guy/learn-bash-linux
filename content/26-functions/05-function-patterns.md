:::why "Usage helpers, guard clauses, local option parsing and name references"

Good scripts grow a small toolkit of functions: `usage()` prints the invocation; `die()` prints to stderr and exits; `require_arg()` validates; `trim()` transforms a value; a parser function uses `local OPTIND=1` so it can be called repeatedly. Because functions see global and caller locals, pass inputs explicitly as arguments and communicate results by stdout or a clearly named global.

```transcript
$ die() { echo "error: $*" >&2; return 1; }; if die "bad input" 2>&1; then :; else echo "handled"; fi
error: bad input
handled
$ trim() { local s=$1; s=${s#"${s%%[![:space:]]*}"}; s=${s%"${s##*[![:space:]]}"}; printf '%s' "$s"; }; printf '[%s]\n' "$(trim '  hi  ')"
[hi]
$ opts() { local OPTIND=1 opt n=0; while getopts ':n:' opt; do case $opt in n) n=$OPTARG;; *) return 2;; esac; done; echo "n=$n"; }; opts -n 3; opts -n 5
n=3
n=5
```

`local OPTIND=1` is necessary when a function parses options so a second call starts fresh. `local name` without `=value` avoids masking command status when you assign right afterward. `printf '%s'` in transforming functions prevents command substitution from stripping meaningful trailing newlines differently. Keep functions short and single-purpose; if a function needs six parameters, consider passing an options string or reading global configuration explicitly.
:::
