:::why "A script is a command: it receives arguments and returns a status"

Inside a script, Bash sets positional parameters: `$0` is the script path as invoked, `$1`..`$9`, `${10}` and so on are the arguments, `$#` is their count, `$@` and `$*` hold them all, and `$?` is the previous command's exit status. Arguments can contain spaces or be empty; quote `"$1"` and `"$@"` whenever you use them.

```transcript
$ printf '%s\n' '#!/usr/bin/env bash' 'if [ "$#" -ne 1 ]; then echo "usage: $0 NAME" >&2; exit 2; fi' 'echo "hello $1"' > greet-one.sh && chmod +x greet-one.sh
$ ./greet-one.sh 2>&1; echo "status=$?"
usage: ./greet-one.sh NAME
status=2
$ ./greet-one.sh Ada; echo "status=$?"
hello Ada
status=0
$ ./greet-one.sh A B 2>&1; echo "status=$?"
usage: ./greet-one.sh NAME
status=2
```

**Exit status** is the script's result: `0` means success, `1`–`125` are general failure codes, `126` cannot execute, `127` command not found, `128+N` killed by signal N. The status of a script is the status of its last command unless you use `exit N`. Check `$#` **before** reading `$1` so a missing argument does not produce an ugly "unbound variable" error. Print error messages to **stderr** (`>&2`) and normal results to stdout, with a distinct status code (commonly 2 for usage errors).
:::
