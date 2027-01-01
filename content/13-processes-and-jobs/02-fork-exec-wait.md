:::why "Every command starts by copying the shell and replacing the copy"

Unix creates processes with two building blocks. **`fork()`** makes a near-identical child process (new PID, copy of memory) that returns 0 in the child and the child's PID in the parent. **`exec()`** replaces the calling process's program and memory with a new executable while keeping the PID and open descriptors. A shell runs a command by forking, letting the child `exec` the command, and **`wait`**ing for the child to exit.

This is why `cd` and variable assignments must be **builtins**: an external program would run in a child and could not change the shell's own directory or variables. It is also why a script can run other programs and collect their exit status.

```transcript
$ (cd /tmp && pwd) >/dev/null; echo "subshell done"
subshell done
$ x=outer; (x=inner; echo "inside=$x"); echo "outside=$x"
inside=inner
outside=outer
$ wait; echo "no jobs status=$?"
no jobs status=0
```

`/proc/PID/` exposes process metadata as files (for example `cmdline`, `status`, `fd/`). A process that exits becomes a **zombie** until its parent waits for it; its entry stays until reaped.
:::
