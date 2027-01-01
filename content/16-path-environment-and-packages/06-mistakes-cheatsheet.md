:::why "Most PATH and environment confusion is precedence or export"

The shell is predictable once you check precedence and export status. These are the mistakes exam questions and real scripts exploit.

## Common mistakes

:::mistake "Expecting a shell variable to reach a child process"
`TAG=build ./script.sh` passes `TAG`; `TAG=build` followed by `./script.sh` does not. A plain assignment is not exported; use `export TAG=build` or a command prefix assignment.
:::

:::mistake "Using which to test whether a command exists"
`which` is external and ignores aliases, functions and builtins. In portable scripts test with `command -v NAME >/dev/null 2>&1` or `type -t NAME`.
:::

:::mistake "Relying on current directory being in PATH"
Historically `PATH` included `.` or empty entries; today that lets a file in an untrusted directory run instead of a system command. Write `./prog` explicitly and never add empty PATH entries.
:::

:::mistake "Editing ~/.bashrc and expecting non-interactive scripts to see it"
Scripts run with `bash script.sh` read no startup file. Put shared settings in a file you `source` explicitly, or pass configuration through exported variables.
:::

:::mistake "Forgetting hash after changing PATH"
The shell caches command locations in a hash table. After moving or replacing binaries at the same path run `hash -r`; after adding a new directory earlier in PATH the new lookup happens for commands not yet cached.
:::

:::mistake "Assuming /bin/sh sources your Bash files"
`sh` may be `dash` or another POSIX shell that does not read `~/.bashrc` and lacks arrays, `[[ ]]` and `source` (use `.`). Scripts that need Bash should start with `#!/usr/bin/env bash`.
:::

## Cheat sheet

| Task | Command |
|---|---|
| Show all matches for a name | `type -a NAME` |
| Kind only (alias/builtin/file/...) | `type -t NAME` |
| Path or name scripts can rely on | `command -v NAME` |
| External PATH-only lookup | `which NAME` |
| List environment children inherit | `env` / `printenv` |
| Export a variable | `export NAME=value` |
| One-command environment | `NAME=value command` |
| Clear remembered command paths | `hash -r` |
| Source a file into this shell | `source FILE` or `. FILE` |
| Run in a child shell | `bash FILE` |
| Clear a variable | `unset NAME` |
| Make a variable read-only | `readonly NAME=value` |

## Checkpoint answers

1. Bash searches `PATH` left to right and runs the first executable regular file with that name; builtins, functions and keywords are checked first.
2. `PATH=...` changes only the shell variable; `export PATH` (or changing an exported variable in place, as `PATH=/new:$PATH` does for an already-exported `PATH`) marks it for children.
3. A login shell reads `/etc/profile` then the first existing of `~/.bash_profile`, `~/.bash_login`, `~/.profile`; an interactive non-login shell reads `~/.bashrc` (and possibly `/etc/bash.bashrc`); a script reads neither.
4. `source script.sh` executes in the current shell so variables, functions and `cd` persist; `bash script.sh` runs a child process whose changes disappear on exit.
5. An alias is a text substitution for the first word, expanded only when aliases are enabled and not inherited by scripts; a function receives positional arguments, supports locals and returns an exit status.
6. `dpkg -l` lists installed packages on Debian/Ubuntu, `rpm -qa` on RPM systems, `pacman -Q` on Arch, `apk info` on Alpine and `brew list` on macOS.
:::
