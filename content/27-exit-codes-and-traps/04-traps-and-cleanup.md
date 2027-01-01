:::why "trap runs commands on signals or shell exit, even when the script fails"

`trap 'COMMANDS' SIGNAL...` registers commands to run when the shell receives a signal (INT, TERM, HUP, ...), on exit (`EXIT`) or on error with `set -E` (`ERR`). The commands are evaluated when the trap fires, so use single quotes if a variable should expand then. A `trap ... EXIT` handler is the standard way to remove temporary files and directories; clearing it with `trap - EXIT` prevents duplicate cleanup. Use `trap -l` or `kill -l` to list signals.

```transcript
$ bash -c 'trap "echo cleanup" EXIT; echo body'
body
cleanup
$ bash -c 'trap "echo bye" EXIT; exit 4'; echo "status=$?"
bye
status=4
$ bash -c 'set -eE; trap "echo failed" ERR; false; echo never'; echo "status=$?"
failed
status=1
$ bash -c 'trap "echo int" INT; kill -INT $$; echo after'
int
after
```

`SIGINT` from Ctrl-C and `SIGTERM` from `kill` terminate a script by default (status 130 and 143). A trap can log, remove temp files and then exit with the intended status, e.g. `trap 'rm -rf -- "$tmpdir"; exit 130' INT`. Do not trap `KILL` (`SIGKILL`) or `STOP`—they cannot be caught. Inside an EXIT trap, `$?` is the status the shell is about to exit with; save it before running commands if you need to preserve it: `trap 'rc=$?; rm -f -- "$tmp"; exit "$rc"' EXIT`. For temporary directories prefer `tmp=$(mktemp -d)` and clean it with a trap rather than a fixed predictable name.
:::
