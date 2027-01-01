:::why "Capture output with $( ) and calculate with $(( ))"

**Command substitution** runs a command in a subshell, captures its stdout and substitutes it into the command line, removing all trailing newlines. Prefer `$(command)` over legacy backticks because it nests cleanly and quotes naturally.

```transcript
$ word=$(printf 'bash\n'); echo "word=$word len=${#word}"
word=bash len=4
$ out=$(printf 'a\n\n\n'); printf '<%s> lines=%s\n' "$out" "$(printf '%s\n' "$out" | wc -l)"
<a> lines=1
$ echo "files in current dir: $(printf 'x\ny\n' | wc -l)"
files in current dir: 2
$ n=10; (( n += 5 )); echo "$n"
15
$ echo $(( 6 * 7 )) $(( 2 ** 10 )) $(( 17 % 5 ))
42 1024 2
$ echo $(( 010 + 0 )) $(( 16#ff )) $(( -7 / 2 ))
8 255 -3
```

Arithmetic works on 64-bit signed integers using C-like operators: `+ - * / % **`, `+= -= *= /= %=`, comparisons, `&& || !`, ternary `?:`, bitwise operators, and comma. Numbers with a leading zero are **octal** (`010` is 8) and `base#number` sets a base (`16#ff`, `2#1010`); force base 10 with `10#$var` when reading user digits. `(( expression ))` evaluates and returns status 0 if the result is non-zero, 1 if zero, making it usable directly in `if`. `let` is an older synonym. Variables inside `(( ))` are referenced without `$`, and `$(( ))` can be used inside strings.
:::
