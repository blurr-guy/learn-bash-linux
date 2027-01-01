:::why "Time, session and environment are part of the system state"

`date` formats and parses timestamps. For scripts use explicit formats (`+%Y-%m-%dT%H:%M:%SZ`) and UTC (`-u`); never parse the default human format.

```transcript
$ date -u -d @0 '+%Y-%m-%d %H:%M:%S UTC'
1970-01-01 00:00:00 UTC
$ date -u -d @86400 +%Y-%m-%d
1970-01-02
$ TZ=UTC date -d '2026-01-15 12:00:00' +%s
1768478400
$ date -u -d @86400 +%Y-%m-%dT%H:%M:%SZ
1970-01-02T00:00:00Z
```

- **Epoch:** `date +%s` seconds since 1970-01-01 UTC; `date -d @SECONDS` converts back; `%N` nanoseconds where supported. GNU and BSD `date` differ (`-d` vs `-j -f`), a classic portability trap.
- **Environment:** `env` or `printenv` lists exported variables; `printenv NAME` prints one; `env -i cmd` runs with an empty environment; `NAME=value cmd` sets one for a single command. Shell variables not exported do not appear in child environments.
- **Terminal:** `tty` prints the terminal device or `not a tty`; `stty -a` shows settings; `tty`/`test -t 0` lets scripts detect interactive input.
- **History:** interactive Bash keeps commands in memory and writes `HISTFILE` (`~/.bash_history`) at exit; `history` lists, `fc -l` reprints. Non-interactive scripts have no history and should not depend on it.

```transcript
$ printf 'HOME=/home/lab\nPATH=/usr/bin:/bin\n' > env.txt
$ awk -F= '$1 == "PATH" { print $2 }' env.txt
/usr/bin:/bin
$ env -i HOME=/tmp PATH=/bin bash -c 'echo "$HOME"'
/tmp
```
:::
