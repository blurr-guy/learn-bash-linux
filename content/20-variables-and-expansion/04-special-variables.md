:::why "The shell maintains read-only bookkeeping variables"

Bash sets several variables you read but never assign: positional parameters (`$1`...`${10}`, `"$@"`, `"$*"`, `$#`), the previous status `$?`, the shell PID `$$`, the last background PID `$!`, the shell/script name `$0`, current option flags `$-`, and the last argument of the previous command `$_`. `set -- A B C` replaces the positional parameters, which is useful in functions and interactive experiments.

**`IFS`** (internal field separator) tells the shell which characters split words during unquoted expansion and `read`. Its default is space, tab and newline. Change it only locally for one `read` or for the duration of a command, never leave it altered globally in a script.

```transcript
$ set -- alpha "beta gamma" delta; echo "count=$#"; printf '[%s]\n' "$@"
count=3
[alpha]
[beta gamma]
[delta]
$ set -- "a b" c; IFS=:; printf '<%s>\n' "$*"; unset IFS
<a b:c>
$ bash -c 'exit 9'; echo "status=$?"
status=9
$ f() { echo "f args=$# first=${1:-none}"; }; f x y
f args=2 first=x
```

`"$@"` expands to each parameter as its own word, which is why `for arg in "$@"` is the correct loop. `"$*"` joins them into one word with the first `IFS` character. `IFS= read -r line` is the standard way to read a whole line unchanged (empty IFS disables leading/trailing trimming). `$?` changes after every command, so save it immediately: `status=$?`.
:::
