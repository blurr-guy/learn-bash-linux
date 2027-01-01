:::why "Beginner script failures follow a short list"

Almost every "my script doesn't work" question comes from one of the following. Read them before writing your next script.

## Common mistakes

:::mistake "Running ./script.sh without execute permission or shebang"
`bash: ./script.sh: Permission denied` means chmod +x is missing; `cannot execute: required file not found` after a Windows edit usually means CRLF line endings or a bad shebang path. Use `chmod +x` and edit with Unix line endings.
:::

:::mistake "Typing script.sh without ./ and expecting it to run"
The current directory is not in PATH. Use `./script.sh` (or add a bin directory to PATH). `command not found` for a file you can see is usually this.
:::

:::mistake "Forgetting to quote arguments"
`name=$1` followed by `rm $file` breaks on names with spaces and lets glob characters expand. Write `name=$1` only when assigning simple values and quote every expansion: `"$file"`, `"$@"`.
:::

:::mistake "Reading $1 before checking $#"
With `set -u`, `echo "hello $1"` aborts with an unbound variable error when no argument is given. Validate `$#` first and print a usage message with exit 2.
:::

:::mistake "Expecting a child script to change the parent shell"
`./setup.sh` starts a child process: `cd`, variables and functions vanish when it exits. If the script must modify your current shell, `source ./setup.sh` it (and think twice before doing so).
:::

:::mistake "Using echo for arbitrary text"
`echo "$text"` can mangle backslashes, interpret `-n`/`-e`, or misbehave for text starting with `-`. Use `printf '%s\n' "$text"`; reserve `echo` for simple fixed messages.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Portable bash shebang | `#!/usr/bin/env bash` |
| Make executable for owner | `chmod u+x script.sh` |
| Run as a program | `./script.sh args` |
| Run with Bash, ignoring shebang | `bash script.sh args` |
| Run in current shell (variables persist) | `source script.sh` |
| Syntax-check without running | `bash -n script.sh` |
| First argument with default | `${1:-default}` |
| Number of arguments / all arguments | `$#` / `"$@"` |
| Usage error to stderr, status 2 | `echo "usage: ..." >&2; exit 2` |
| Strict mode | `set -euo pipefail` |
| Safe formatted output | `printf '%s\n' "$value"` |

## Checkpoint answers

1. The shebang names the interpreter the kernel should start; `#!/usr/bin/env bash` finds `bash` through `PATH` and is more portable than a fixed path.
2. `bash script.sh` always runs the file with Bash and ignores its shebang; `./script.sh` uses the shebang and requires execute permission.
3. `source script.sh` runs in the current shell so `cd`, variables and functions persist; running `./script.sh` spawns a child whose changes disappear on exit.
4. `$#` is the number of positional arguments; `"$@"` expands each argument as its own word, preserving spaces and empty arguments.
5. A script exits with the status of its last command unless stopped early by `exit N`; check `$?` immediately after running it.
6. Validate `$#` first, print the usage line to stderr and exit with status 2 before touching `$1`.
7. `bash -n` performs a syntax check; it catches parse errors like missing `fi` or `done` but does not execute commands or detect logic errors.

:::
