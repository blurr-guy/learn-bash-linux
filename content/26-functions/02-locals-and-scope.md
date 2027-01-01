:::why "Variables are global by default; local limits them to the call"

Unless declared otherwise, every assignment inside a function changes a **global** variable. `local name=value` creates a variable visible only inside that function and its callees, restored when the function returns. Use `local` for every scratch variable, counters and loop indexes, and for option parsers use `local OPTIND=1`. `local -a arr=()` and `local -A map=()` declare local arrays, `local -r x=1` makes a read-only local, and `local -n ref=name` creates a name reference (Bash 4.3+).

```transcript
$ f() { local x=inner; echo "in=$x"; }; x=outer; f; echo "out=$x"
in=inner
out=outer
$ count() { local n=0; n=$((n + 1)); echo "$n"; }; count; count
1
1
$ accumulator() { total=$(( ${total:-0} + $1 )); }; accumulator 4; accumulator 6; echo "total=$total"
total=10
$ summarize() { local text="$*"; local words=0; for _ in $text; do words=$((words + 1)); done; printf '%d words\n' "$words"; }; summarize one two three
3 words
```

Bash uses **dynamic scoping**: a function can see local variables of its callers, and a local in one function shadows the same name in a caller. That is convenient for recursion but makes names matter; keep helpers self-contained. Do not write `local out=$(command)` because the assignment hides command's exit status under `set -e` and shellcheck warns (SC2155); write `local out; out=$(command)` instead.
:::
