:::why "Wrap commands under a name with its own positional parameters"

A shell function is a named block of commands: `name() { commands; }` (or `function name { ...; }`). Calling `name arg1 arg2` runs the body in the **current shell** with `$1`, `$2`, `$#` and `"$@"` temporarily set to the call's arguments; the caller's positional parameters are restored afterward. Output goes to stdout like any command, and the function's exit status is the status of its last command unless you use `return`.

```transcript
$ greet() { local name=${1:-world}; echo "hello $name"; }; greet; greet Ada
hello world
hello Ada
$ add() { echo $(( $1 + $2 )); }; sum=$(add 3 4); echo "sum=$sum"
sum=7
$ is_even() { (( $1 % 2 == 0 )); }; if is_even 4; then echo even; fi; is_even 5 || echo odd
even
odd
```

Functions are looked up before external commands and after aliases/keywords, so a function named `grep` would shadow the program. Use descriptive verbs (`usage`, `die`, `count_lines`) and lowercase names to avoid collisions. Define functions before calling them: Bash reads a script top to bottom, so a call before its definition fails with `command not found`. Always quote `"$@"` when forwarding arguments to another function.
:::
