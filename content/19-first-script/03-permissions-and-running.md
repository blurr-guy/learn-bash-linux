:::why "chmod +x plus a shebang makes the file a command"

A script can be run without execute permission by naming an interpreter (`bash run.sh`). To run it as `./run.sh`, the kernel needs both the shebang and **execute permission** for your effective user. `chmod +x run.sh` adds execute for everyone allowed by the umask; `chmod u+x run.sh` adds it for the owner only. `chmod -x` removes it.

```transcript
$ printf '%s\n' '#!/usr/bin/env bash' 'echo ok' > run.sh
$ ./run.sh 2>/dev/null || echo "not-executable status=$?"
not-executable status=126
$ chmod u+x run.sh && ./run.sh
ok
$ bash run.sh; echo "status=$?"
ok
status=0
$ ./run.sh arg1 arg2; echo "ignored-args status=$?"
ok
ignored-args status=0
```

A denied execution returns **126**; a command that cannot be found returns **127**. When you type `run.sh` with no slash, the shell searches `PATH` and will not look in the current directory, so `./run.sh` is required unless the directory is on `PATH` (usually a bad idea for `.`). Scripts invoked through an interpreter (`bash run.sh`) do not need execute permission, but they still need read permission for that interpreter.
:::
