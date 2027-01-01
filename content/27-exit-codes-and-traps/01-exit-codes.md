:::why "Every command reports success or failure through a 0–255 status"

Every Unix process ends with an **exit status** from 0 to 255. `0` means success; anything else means failure. A script's status is the status of its last command unless you call `exit N`. `$?` holds the status of the most recently finished command and is overwritten by the next command, so save it immediately (`status=$?`). Shell conventions: `1` general failure, `2` usage/syntax error by convention, `126` found but not executable, `127` command not found, `128+N` terminated by signal N.

```transcript
$ bash -c 'exit 7'; echo "status=$?"
status=7
$ bash -c 'nosuchcommand_xyz' 2>/dev/null; echo "status=$?"
status=127
$ false; s=$?; true; echo "saved=$s now=$?"
saved=1 now=0
$ if grep -q bash /etc/passwd; then echo found; else echo "missing status=$?"; fi
found
```

Design statuses deliberately: 0 success, 1 runtime failure (missing file, no match), 2 wrong usage, 3+ specific errors if useful. Document them in `--help`. `exit` without a number uses `$?`; `exit 0` forces success. Functions use `return N` with the same 0–255 range. Keep `$?` checks immediately after the command you care about—even `local x` resets it.
:::
