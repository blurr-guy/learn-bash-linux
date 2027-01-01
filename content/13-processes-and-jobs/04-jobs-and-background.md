:::why "Control several commands from one shell"

Appending **`&`** starts a command in the **background** without waiting for it. The shell prints `[job] pid`, records the job in its job table, and sets `$!` to that PID.

```transcript
$ sleep 0.1 & p=$!; wait "$p"; echo "waited=$?"
waited=0
$ bash -c 'exit 4' & p=$!; wait "$p" || echo "child failed $?"
child failed 4
$ jobs -l >/dev/null; echo "jobs checked"
jobs checked
```

| Command | Purpose |
|---|---|
| `cmd &` | run in background; `$!` is its PID |
| `wait` / `wait PID` | wait for all jobs / one PID or job |
| `jobs` / `jobs -l` | list current shell's jobs with status and PIDs |
| `fg %1` / `bg %1` | resume job in foreground / continue in background |
| `disown %1` | remove a job from the shell's job table |
| `nohup cmd &` | ignore SIGHUP and redirect output to `nohup.out` when a terminal closes |
| `Ctrl-Z` | suspend the foreground job (`T` state), then use `bg` or `fg` |

Job control (`jobs`, `fg`, `bg`, `%1`) is **shell-local and interactive**; non-interactive scripts should track PIDs (`$!`) and call `wait "$pid"` instead of relying on job numbers. `wait "$pid"` returns the child's exit status, or 128+signal number if it was killed by a signal.
:::
