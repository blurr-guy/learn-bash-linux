:::why "Print results to stdout; return a status from 0 to 255"

Shell functions do not return strings. They **print output** to stdout, which callers capture with `out=$(func args)`, and they end with an **exit status** that callers inspect with `if func; then`, `func || ...`, or `$?`. `return [N]` exits the function immediately with status N (0–255); `return` with no argument uses the last command's status. Returning outside a function is an error; use `exit` to end a script.

```transcript
$ divide() { if [ "$2" -eq 0 ]; then echo "divide by zero" >&2; return 1; fi; echo $(( $1 / $2 )); }; q=$(divide 9 2); echo "q=$q"
q=4
$ if divide 8 0 2>/dev/null; then echo ok; else echo "failed status=$?"; fi
failed status=1
$ check_positive() { [ "$1" -gt 0 ]; }; check_positive 5 && echo positive; check_positive -3 || echo "not-positive=$?"
positive
not-positive=1
```

Diagnostics and error messages belong on stderr (`>&2`), data results on stdout. Status 0 means success, non-zero failure; use distinct codes (1 general/runtime, 2 usage) and document them. Because `$(...)` runs the function in a subshell, printing is fine but variable changes inside the substitution do not persist. To return a status *and* a value, print the value and return the status; callers capture both with `if out=$(func); then ...`.
:::
