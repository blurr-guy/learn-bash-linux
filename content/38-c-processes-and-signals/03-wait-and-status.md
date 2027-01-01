:::why "waitpid returns a packed status word; use the W* macros to distinguish normal exit, signals and stops"

A child can end in more than one way: it can call `exit`/`_exit`/`return` with a numeric code, it can be terminated by a signal it did not catch, or it can be stopped or continued when job control signals are involved. The kernel packs all of that into a single `int status` filled by `wait(&status)` or `waitpid(pid, &status, options)`. Never inspect the bits of `status` directly; the layout is platform-specific. Use the standard macros from `<sys/wait.h>`:

- `WIFEXITED(status)` is true if the child terminated normally; then `WEXITSTATUS(status)` gives the low 8 bits of the exit code (0–255).
- `WIFSIGNALED(status)` is true if the child was terminated by a signal; then `WTERMSIG(status)` gives the signal number (for example 15 for `SIGTERM`).
- `WIFSTOPPED(status)` and `WSTOPSIG(status)` describe a stopped child when using `WUNTRACED`; `WIFCONTINUED(status)` detects continuation with `WCONTINUED`.
- `WCOREDUMP(status)` (available on Linux/glibc) reports whether a core dump was produced.

`waitpid(pid, &status, 0)` waits for a specific child; `waitpid(-1, &status, 0)` waits for any child; passing `WNOHANG` makes the call non-blocking and return `0` when no child has changed state yet. `waitpid` returns the PID of the child that changed state, or `-1` on error (`errno == ECHILD` when there are no unwaited children). It can also fail with `EINTR` if interrupted by a signal; wrap it in a loop `while (waitpid(pid, &status, 0) < 0 && errno == EINTR) { }` unless `SA_RESTART` handles that for you.

```transcript
$ printf '#include <signal.h>\n#include <stdio.h>\n#include <stdlib.h>\n#include <sys/wait.h>\n#include <unistd.h>\nint main(void) {\n    pid_t a = fork();\n    if (a == 0) _exit(3);\n    int sa = 0;\n    waitpid(a, &sa, 0);\n    pid_t b = fork();\n    if (b == 0) { raise(SIGTERM); _exit(99); }\n    int sb = 0;\n    waitpid(b, &sb, 0);\n    pid_t c = fork();\n    if (c == 0) _exit(0);\n    int sc = 0;\n    waitpid(c, &sc, 0);\n    printf("first exited=%%d code=%%d\\n", WIFEXITED(sa), WEXITSTATUS(sa));\n    printf("second signaled=%%d sig=%%d\\n", WIFSIGNALED(sb), WTERMSIG(sb));\n    printf("third exited=%%d code=%%d\\n", WIFEXITED(sc), WEXITSTATUS(sc));\n    return 0;\n}\n' > status.c; gcc -std=c11 -Wall -Wextra -Werror status.c -o status && ./status
first exited=1 code=3
second signaled=1 sig=15
third exited=1 code=0
```

Shells expose only part of this information: `$?` is 0–255 for a normal exit, 128+N for a command killed by signal N, and 127/126 for command-not-found/not-executable conventions used by shells. A C parent sees the richer status through the macros. Always test `WIFEXITED` before calling `WEXITSTATUS`, and test `WIFSIGNALED` before `WTERMSIG`; calling them on the wrong kind of status yields meaningless values. When a program spawns many children, reap them in a loop, check for `waitpid` errors, and never ignore a `-1` return. Remember that `SIGCHLD` is delivered when a child changes state; if you install a handler for it, remember that multiple children may exit before the handler runs, so the handler should set a flag and let the main loop call `waitpid(-1, ..., WNOHANG)` until it returns 0 or -1.
:::
