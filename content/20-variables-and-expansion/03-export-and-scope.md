:::why "Each process has its own copy of variables"

Assignments live in the current shell. When the shell starts a child program it builds the child's **environment** from exported variables. A subshell — created by `( ... )`, a pipeline stage, command substitution `$( )`, or running `bash script.sh` — is a child copy of the shell: it inherits exported variables and all variables present before it forked, but changes inside it never flow back to the parent.

```transcript
$ A=one; export B=two
$ bash -c 'echo "A=${A:-unset} B=$B"'
A=unset B=two
$ (A=changed; echo "inside=$A"); echo "outside=$A"
inside=changed
outside=one
$ export B=three; bash -c 'echo "$B"'
three
$ read () { :; }
$ readonly R=1; (R=2 2>/dev/null) || echo "readonly blocks change"
readonly blocks change
$ unset B; bash -c 'echo "B=${B:-unset}"'
B=unset
```

- `export NAME=value` marks the variable exported; later assignments (`NAME=new`) keep the export attribute.
- `NAME=value command` exports NAME only for that command; `env NAME=value command` does the same through `env`.
- `unset NAME` removes a shell variable or array element; `unset -v` / `unset -f` disambiguate variable vs function; `unset -n NAME` removes the name reference.
- `readonly NAME=value` prevents reassignment and `unset` (the shell reports an error and keeps the old value). `declare -r` does the same. `readonly -p` prints them.
- Functions and scripts run in the same process only with `source`; otherwise they get a copy. `export -f func` passes a function to child bash shells (rarely needed).
:::
