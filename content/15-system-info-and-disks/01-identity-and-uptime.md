:::why "Ask the machine what it is before asking it to do work"

A reliable script does not assume the hostname, kernel, user or load. It asks. The core inspection commands print plain text and are safe to run anywhere.

| Command | Shows |
|---|---|
| `uname -s` / `uname -r` / `uname -m` / `uname -a` | kernel name, release, machine architecture, all |
| `hostname` | system host name |
| `whoami` / `id` | effective user name / uid, gid and groups |
| `uptime` / `uptime -p` | current time, uptime, users and load averages |
| `date -u` | UTC date and time (avoid local-time surprises) |
| `cat /etc/os-release` | distribution name and version |

```transcript
$ uname -s
Linux
$ printf ' 14:02:01 up 2 days,  3:04,  1 user,  load average: 0.10, 0.20, 0.30\n' > up.txt
$ awk -F'load average: ' '{ n = split($2, a, ", "); print "load1=" a[1], "load5=" a[2], "load15=" a[3] }' up.txt
load1=0.10 load5=0.20 load15=0.30
```

Load averages are runnable plus uninterruptible-sleep tasks over 1, 5 and 15 minutes; compare them with the CPU count from `nproc` to judge pressure. `hostname -f` gives the fully qualified name and `hostname -I` local addresses when supported.
:::
