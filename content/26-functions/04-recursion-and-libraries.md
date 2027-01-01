:::why "Functions can call themselves and be reused by sourcing a file"

A recursive function calls itself with smaller arguments and stops at a **base case**. Because each call has its own positional parameters and `local` variables, recursion works naturally in Bash, though deep recursion is slow and uses the call stack. Keep recursion for naturally recursive problems (tree walks, Euclidean algorithm, divide and conquer).

```transcript
$ fact() { local n=$1; if [ "$n" -le 1 ]; then echo 1; else local sub; sub=$(fact $((n - 1))); echo $((n * sub)); fi; }; fact 5
120
$ gcd() { local a=$1 b=$2; if [ "$b" -eq 0 ]; then echo "$a"; else gcd "$b" $((a % b)); fi; }; gcd 48 18
6
$ printf '%s\n' 'greet() { echo "hello $1"; }' > lib.sh; source ./lib.sh; greet Lab
hello Lab
```

`source file` (or `. file`) runs a file in the current shell, making its functions and variables available; `bash file` runs it in a child where those disappear. A reusable library usually has no executable work (only function definitions), and scripts `source` it relative to their own location, e.g. `source "$(dirname "$0")/lib.sh"`. Avoid naming variables with leading underscores unless intentional, and never source an untrusted file: it runs arbitrary commands with your permissions.
:::
