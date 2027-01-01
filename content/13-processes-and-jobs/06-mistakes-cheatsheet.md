:::why "Most process-control bugs are races, wrong PIDs or missing waits"

Processes are concurrent, so scripts fail differently on fast and slow machines. These are the traps exam questions and real automation hit.

## Common mistakes

:::mistake "Starting a background job and not waiting for it"
`rm bigfile & echo done` may print done while the removal is still running. Capture `pid=$!` and `wait "$pid"` when the result matters, and check its status.
:::

:::mistake "Assuming background jobs ignore terminal close"
`cmd &` still receives SIGHUP when the terminal closes. Use `nohup cmd &` (or `setsid`) for work that must survive logout, and redirect its input/output.
:::

:::mistake "Using kill -9 first"
`SIGKILL` cannot be caught, so handlers and file cleanup never run. Send `TERM`, give the process time, and use `KILL` only when it does not exit.
:::

:::mistake "Killing a PID you did not check"
PIDs are reused. Save `$!` from the job you started and signal that PID (or a process group you created); never trust a PID from an old file.
:::

:::mistake "Expecting a subshell to change the parent"
`(cd /tmp)` or `cmd | while read ...` runs in a child; its `cd` and variable changes vanish when it exits. Use `source`, command substitution or process substitution depending on the goal.
:::

:::mistake "Treating jobs and PIDs as the same namespace"
`%1` is a job number that exists only in the shell that started it; `$!` is a kernel PID. Scripts should use PIDs and `wait "$pid"`.
:::

## Cheat sheet

| Task | Command |
|---|---|
| All processes with full command | `ps -ef` or `ps aux` |
| Choose columns / sort by CPU | `ps -eo pid,ppid,stat,comm --sort=-pcpu` |
| Find by name / full command | `pgrep -a name`, `pgrep -af pattern` |
| Parent/child tree | `pstree -p` |
| Start background and remember | `cmd & pid=$!` |
| Wait for one job | `wait "$pid"`; status in `$?` |
| Job table / foreground / background | `jobs -l`, `fg %1`, `bg %1` |
| Check existence without signal | `kill -0 "$pid"` |
| Terminate politely / force | `kill -TERM "$pid"`, `kill -KILL "$pid"` |
| Survive terminal hangup | `nohup cmd >out.log 2>&1 &` |
| Lower priority / change priority | `nice -n 10 cmd`, `renice -n 5 -p PID` |
| Bound execution time | `timeout 5 cmd` (status 124 on timeout) |
| Run cleanup on exit | `trap 'rm -f "$tmp"' EXIT` |

## Checkpoint answers

1. A program is a passive executable file; a process is a running instance with PID, memory and open files.
2. `fork` clones a process and `exec` replaces the program image in the calling process while keeping its PID; `wait` reaps a child and retrieves its exit status.
3. `TERM` asks politely and can be caught; `KILL` cannot be caught, blocked or ignored.
4. `cmd & pid=$!` starts the background job and records its PID; `wait "$pid"` waits and leaves its exit status in `$?`.
5. `nohup` makes the process ignore SIGHUP and redirects output when needed so logout does not terminate it.
6. `/proc/PID/status`, `/proc/PID/cmdline`, `/proc/PID/exe` and `/proc/PID/fd/`.

:::
