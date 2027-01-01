:::why "fork plus exec is how Unix starts programs; exec never returns on success and wait collects the result"

`fork()` copies the current program; `exec` replaces it. The `exec` family (`execl`, `execlp`, `execv`, `execvp`, `execve`) loads a new program into the *current* process, replacing code, data, heap and stack while keeping the PID and open file descriptors (unless marked close-on-exec). If `exec` succeeds, it **never returns**: the old program is gone and the new program starts at its `main`. If it returns, it failed, typically because the executable does not exist, is not executable, or the argument list is malformed; the caller must handle the error—commonly printing a message to stderr and calling `_exit(127)`.

The usual pattern is: parent calls `fork()`, child calls `exec...()` to run the command, parent calls `waitpid()` to collect the child's exit status. `execlp`/`execvp` search `PATH` for a bare command name; the `l` variants take a variable argument list ending with `(char *)NULL` (or `NULL` cast appropriately), while the `v` variants take a `char *const argv[]` array where `argv[0]` is conventionally the program name and the last element is `NULL`. The `p` variants use `PATH`; the `e` variants take an explicit environment. In a child after `fork()` there is exactly one process, so using `execvp` directly in the child is safe; the parent's memory is untouched because it is a separate process.

```transcript
$ printf '#include <stdio.h>\n#include <unistd.h>\n#include <sys/wait.h>\nint main(void) {\n    fflush(stdout);\n    pid_t a = fork();\n    if (a == 0) {\n        execlp("echo", "echo", "from-exec", (char *)NULL);\n        _exit(127);\n    }\n    int sa = 0;\n    waitpid(a, &sa, 0);\n    pid_t b = fork();\n    if (b == 0) {\n        execlp("false", "false", (char *)NULL);\n        _exit(127);\n    }\n    int sb = 0;\n    waitpid(b, &sb, 0);\n    printf("first=%%d second=%%d\\n", WEXITSTATUS(sa), WEXITSTATUS(sb));\n    return 0;\n}\n' > runexec.c; gcc -std=c11 -Wall -Wextra -Werror runexec.c -o runexec && ./runexec
from-exec
first=0 second=1
```

A common mistake is calling `exec` without `fork` in a shell-like program: on success the wrapper process itself is replaced and never returns to do cleanup or print a summary. Always fork first when the caller needs to continue. Remember to `fflush(stdout)` before `fork()` if the parent has buffered output, otherwise the child inherits the buffer and may print it (or lose it on `_exit`). Also remember that file descriptors opened without `FD_CLOEXEC`/`O_CLOEXEC` survive `exec`, which is exactly how redirection works: the child duplicates a pipe or file onto stdout/stderr before calling `exec`.
:::
