:::why "A variable is local until you give it to children"

A **shell variable** exists only inside the current shell. An **environment variable** is a shell variable marked for export, copied into the environment of every child process the shell starts. The shell itself reads many environment variables (`PATH`, `HOME`, `LANG`, `TERM`, `PWD`, `OLDPWD`, `SHELL`) but only exported ones reach the programs you run.

```transcript
$ FOO=shell; bash -c 'printf "child=%s\n" "${FOO:-unset}"'
child=unset
$ export FOO; bash -c 'printf "child=%s\n" "${FOO:-unset}"'
child=shell
$ FOO=one-shot bash -c 'printf "one=%s\n" "$FOO"'; printf 'after=%s\n' "$FOO"
one=one-shot
after=shell
$ env -i PATH=/usr/bin:/bin bash -c 'printf "only=%s\n" "${HOME:-unset}"'
only=unset
```

- `export NAME` marks an existing shell variable; `export NAME=value` assigns and exports; `export -n NAME` removes the export mark; `unset NAME` removes it entirely.
- `NAME=value command` exports only for that one command, without changing the shell's variable.
- `env` or `printenv` with no arguments lists the exported environment a child would receive; `printenv NAME` prints one variable.
- Child processes **cannot** change their parent's variables: a script run as `bash child.sh` can set `X=1`, but your interactive shell's `X` stays as it was. `source child.sh` runs in the current shell and does change it.
- `readonly NAME=value` (or `readonly NAME` after assigning) prevents later modification or `unset`.
:::
