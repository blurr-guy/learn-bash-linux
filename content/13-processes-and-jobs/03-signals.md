:::why "Signals are software interrupts delivered to a process"

A **signal** is an asynchronous notification. Common ones: `SIGTERM` (15, polite terminate), `SIGINT` (2, Ctrl-C), `SIGHUP` (1, hangup; many daemons reload on it), `SIGKILL` (9, cannot be caught or ignored), `SIGSTOP`/`SIGCONT` (stop/continue), `SIGTSTP` (20, Ctrl-Z).

```transcript
$ kill -l 9
KILL
$ kill -l 2
INT
$ bash -c 'exit 130'; echo "exit=$?"
exit=130
```

- **`kill PID`** sends `TERM` by default. **`kill -s NAME PID`** or **`kill -NAME PID`** sends another.
- **`kill -0 PID`** sends no signal but checks whether the process exists (permission permitting); exit 0 means yes, non-zero means no/not permitted.
- **`kill %1`** targets a job by job number (see next section). `kill -- -PGID` targets a process group.
- **Numbers are fixed, names are portable.** Prefer `kill -TERM "$pid"` and check `kill -l`.
- A process can **catch** signals with a handler (shell `trap`, C `sigaction`) and clean up; `KILL` and `STOP` are the exceptions the kernel handles directly. Always try `TERM`, wait, then `KILL` only as a last resort.
:::
