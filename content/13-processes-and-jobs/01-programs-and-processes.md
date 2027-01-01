:::why "A program is a file; a process is that program running with its own identity"

A **program** is an executable file on disk. A **process** is a running instance with its own memory, open files, security identity and **PID** (process ID). The same program can run as many processes at once; each has a unique PID and a **PPID** (parent PID).

The kernel tracks each process's state: `R` running or runnable, `S` interruptible sleep, `D` uninterruptible sleep (usually I/O), `T` stopped, `Z` zombie (finished but not yet reaped). `ps` prints snapshots.

| Command | Shows |
|---|---|
| `ps` | your processes on this terminal |
| `ps -ef` / `ps aux` | all processes (System V / BSD styles) |
| `ps -o pid,ppid,stat,comm -p PID` | chosen columns for chosen PIDs |
| `pgrep name` / `pgrep -af pattern` | PIDs (and full command lines) matching a name |
| `pstree -p` | parent/child tree with PIDs |
| `top` | live view, `q` to quit |

```transcript
$ bash -c 'exit 7'; echo "status=$?"
status=7
$ kill -l 15
TERM
$ ps -o stat= -p $$
S
```

`$$` is the current shell's PID, `$!` the most recent background PID, `$?` the last exit status. A process ends with an exit status 0–255 that its parent can `wait` for.
:::
