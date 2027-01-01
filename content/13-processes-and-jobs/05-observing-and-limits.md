:::why "Find what is running, who started it and how much it costs"

You can inspect processes without root, using `/proc` and standard tools.

```transcript
$ printf 'root 1 0 S init\nuser 100 1 S bash\nuser 101 100 R sleep\nuser 102 100 Z child\n' > ps.txt
$ awk '$2 == 100 { print $1, $2, $4, $5 }' ps.txt
user 100 S bash
$ awk '$4 == "Z" { print "zombie", $2 }' ps.txt
zombie 102
$ awk '$5 == "bash" { c++ } END { print "bash=" c + 0 }' ps.txt
bash=1
```

- **`ps -eo pid,ppid,stat,pcpu,pmem,comm --sort=-pcpu`** sorts by CPU; `ps -eo ... | head` shows top consumers once.
- **Priority:** `nice -n 10 command` starts with lower scheduling priority (range -20 highest to +19 lowest; only root can lower the value). `renice -n 5 -p PID` changes a running process.
- **`/proc/PID/status`** has `State`, `PPid`, `Threads`, memory fields; `/proc/PID/cmdline` has NUL-separated arguments; `/proc/PID/exe` is a symlink to the binary.
- **`time command`** reports real, user and sys time (Bash keyword or external binary); `/usr/bin/time -v` adds peak memory.
- **`timeout 5 command`** kills a command after 5 seconds (exit 124 on timeout), and **`ulimit -a`** shows resource limits for the shell.
- **`trap`** lets a shell script catch `EXIT`, `INT` and `TERM`, which is how cleanup survives Ctrl-C or `kill`.

```transcript
$ timeout 0.2 sleep 2; echo "timeout_status=$?"
timeout_status=124
$ bash -c "trap 'echo cleanup' EXIT; echo body"
body
cleanup
```
:::
