:::why "Processes read fd 0, write fd 1 and report errors on fd 2; you can open more"

Every Unix process starts with three open **file descriptors**: 0 stdin, 1 stdout and 2 stderr. Redirections like `> file` open a file on a descriptor for one command; `exec 3> file` opens descriptor 3 for the rest of the shell, `command >&3` writes to it, `3>&-` closes it, and `exec 3>&-` closes it persistently. `n>&m` duplicates descriptor m onto n. Bash 4.1+ also supports automatic descriptor allocation: `{fd}> file` picks a free number and stores it in `fd`.

```transcript
$ printf 'one\ntwo\n' > data.txt; exec 3< data.txt; while IFS= read -r line <&3; do echo "[$line]"; done; exec 3<&-
[one]
[two]
$ bash -c 'exec 3>out.txt; echo via-fd >&3; exec 3>&-; cat out.txt'
via-fd
$ bash -c 'exec 4>log.txt; echo one >&4; echo two >&4; exec 4>&-; wc -l < log.txt' | tr -d ' '
2
```

Redirections are processed left to right: `cmd >out 2>&1` sends both streams to out, while `cmd 2>&1 >out` sends errors to the original stdout and output to out. Reading from a descriptor inside a loop with `<&3` keeps the loop in the current shell. Always close descriptors you open in long-running shells, and use `--` when passing user file names to commands.
:::
