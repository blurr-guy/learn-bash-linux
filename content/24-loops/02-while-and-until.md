:::why "Loop while a command succeeds, or until one succeeds"

`while COMMANDS; do BODY; done` runs the body as long as the last command in COMMANDS exits 0. `until COMMANDS; do BODY; done` is the opposite: it runs while the condition fails (exits non-zero). Both can include `&&`, `||`, tests and `read`. The condition is re-evaluated before every iteration.

```transcript
$ n=1; while [ "$n" -le 3 ]; do printf '%d ' "$n"; n=$((n + 1)); done; echo
1 2 3 
$ n=0; until [ "$n" -ge 3 ]; do n=$((n + 1)); done; echo "n=$n"
n=3
$ i=0; while (( i < 3 )); do if (( i > 0 )); then printf ':'; fi; printf '%d' "$i"; i=$((i + 1)); done; echo
0:1:2
$ printf 'a\nb\n' | { n=0; while IFS= read -r line; do n=$((n + 1)); done; echo "lines=$n"; }
lines=2
```

Make sure the condition can become false: forgotten increments, `read` loops that never consume input, or tests comparing the wrong variable create infinite loops. `(( expression ))` is a compact condition that succeeds when the expression is non-zero. `; do` must appear after the condition list (or `do` on its own line), and every loop ends with `done`.
:::
