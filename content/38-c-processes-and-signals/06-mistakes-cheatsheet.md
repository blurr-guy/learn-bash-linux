:::why "Zombies, unclosed pipe ends, unsafe signal handlers and ignored EINTR are the classic process pitfalls"

Review these habits before writing process-control code.

## Common mistakes

:::mistake "Never reaping children (zombies)"
An exited child whose status is never collected stays a zombie. Call `waitpid` for every child, often in a loop, and check its return value.
:::

:::mistake "Forgetting to close pipe ends"
If parent and child both keep the write end open, the reader never receives EOF. Close every unused end immediately after `fork` and after `dup2`.
:::

:::mistake "Calling printf or malloc inside a signal handler"
Most library functions are not async-signal-safe and can deadlock or corrupt state. Set a `volatile sig_atomic_t` flag and do the work in the main loop; use `write` or `_exit` if the handler must act immediately.
:::

:::mistake "Using a plain int for handler flags"
Without `volatile sig_atomic_t`, the compiler may keep the flag in a register or reorder checks, and the main loop may never notice the signal. Also watch for interrupted blocking calls returning `EINTR`.
:::

:::mistake "Using exit() instead of _exit() in a failed child path"
After `fork`, a child calling `exit()` flushes stdio buffers inherited from the parent, potentially duplicating output. Use `_exit()` after exec failure or in children that do not need stdio cleanup.
:::

## Cheat sheet

| Task | C call / shell tool |
|---|---|
| Current and parent PID | `getpid()`, `getppid()` |
| Create a child | `pid_t pid = fork();` (0 in child, child PID in parent, -1 on error) |
| Replace process image | `execlp("cmd", "cmd", "arg", (char *)NULL);` or `execvp(argv[0], argv)` |
| Stop child immediately | `_exit(status)` |
| Wait for specific child | `waitpid(pid, &status, 0)` |
| Wait for any child | `waitpid(-1, &status, 0)` |
| Decode status | `WIFEXITED`/`WEXITSTATUS`, `WIFSIGNALED`/`WTERMSIG` |
| Send signal | `kill(pid, SIGTERM)` or `raise(sig)` |
| Install handler | zero `struct sigaction`, set `sa_handler`, `sigaction(sig, &sa, NULL)` |
| Handler flag type | `static volatile sig_atomic_t flag;` |
| Create pipe | `int fds[2]; pipe(fds);` read `fds[0]`, write `fds[1]` |
| Redirect in child | `dup2(fds[1], STDOUT_FILENO);` then `execvp(...)` |
| Non-blocking reap | `waitpid(-1, &status, WNOHANG)` |
| Shell exit status | `$?` (0–255 normal, 128+N for signal N) |

## Checkpoint answers

1. `fork()` returns the child's PID in the parent, `0` in the child and `-1` on failure.
2. A zombie is an exited child whose exit status has not yet been collected by its parent with `wait`/`waitpid`; call `waitpid` (or handle `SIGCHLD` with a `WNOHANG` reap loop) to clear it.
3. `execvp` replaces the current process image and never returns on success; if it returns, the call failed and the child should print an error to stderr and call `_exit(127)`.
4. Use `WIFEXITED(status)` then `WEXITSTATUS(status)` for a normal exit, and `WIFSIGNALED(status)` then `WTERMSIG(status)` for signal termination.
5. Install handlers with `sigaction`, zero the struct, set `sa_handler`, initialize the mask with `sigemptyset`, and choose flags such as `SA_RESTART`. `SIGKILL` and `SIGSTOP` cannot be caught.
6. A handler should only set a `volatile sig_atomic_t` flag (or call async-signal-safe functions like `write`/`_exit`); `printf`, `malloc` and most library calls are unsafe inside handlers.
7. `read` on a pipe returns `0` at EOF, which happens only after every process holding a copy of the write end has closed it.
8. `dup2(fds[1], STDOUT_FILENO)` makes descriptor 1 refer to the pipe write end, so the subsequent `execvp` program writes its standard output into the pipe.
9. In the parent before the first `fork`, flush buffered output with `fflush(stdout)`; in children that terminate without exec cleanup, use `_exit()` so inherited stdio buffers are not flushed a second time.
10. Wait for the child with `waitpid`, check `WIFEXITED`/`WIFSIGNALED`, and decide whether the overall operation succeeded; a supervisor must reap every worker to avoid zombies and should close unused pipe ends to observe EOF.

:::
