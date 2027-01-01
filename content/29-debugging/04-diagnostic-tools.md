:::why "declare -p, type -t and ERR traps show state and locate failures"

When the trace is not enough, inspect the exact state. `declare -p name` prints a variable or array with its attributes and quoting, which exposes stray spaces, CR characters and array boundaries. `type -t name` says whether a name is a `builtin`, `function`, `file`, `alias` or `keyword`, explaining why a function shadows a command. An **ERR trap** runs when a command fails under `set -E` (errtrace), and `$LINENO` inside the trap identifies the failing line; `set -u` catches misspelled variable names early.

```transcript
$ a=(one "two words"); declare -p a
declare -a a=([0]="one" [1]="two words")
$ type -t printf; type -t ls; f() { :; }; type -t f
builtin
file
function
$ printf 'echo start\nfalse\necho end\n' > err.sh; bash -c "set -Ee; trap 'echo \"ERR line=\$LINENO status=\$?\"' ERR; source ./err.sh" 2>&1; echo "rc=$?"
start
ERR line=2 status=1
rc=1
$ f() { local x=1; }; x=outer; f; echo "$x"
outer
```

The ERR trap above fires at line 2 of `err.sh`, reports status 1, and because `set -e` is active the shell stops with that status. Clear traps after use (`trap - ERR`) so they do not surprise later code. `set -u` is best enabled at the top of a script: it turns an unset variable into an error, revealing typos such as `$flie` instead of `$file`. For a suspected environment problem, reproduce the bug in a clean shell with `env -i bash --noprofile --norc script.sh`.
:::
