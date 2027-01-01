:::why "Use <(cmd) and >(cmd) where a filename is expected"

Process substitution turns a command's input or output into a temporary name (usually `/dev/fd/N`) that can be used wherever a file is expected: `<(command)` yields a readable path for command's stdout, and `>(command)` yields a writable path whose writes feed command's stdin. It is a Bash feature and requires `/dev/fd` (present on Linux and macOS). It avoids temporary files and lets commands that expect file arguments consume streams.

```transcript
$ printf 'b\na\n' > one.txt; printf 'a\nb\n' > two.txt; diff <(LC_ALL=C sort one.txt) <(LC_ALL=C sort two.txt) && echo same
same
$ while IFS= read -r l; do echo "[$l]"; done < <(printf 'x\ny\n')
[x]
[y]
$ cat <(echo from-proc)
from-proc
$ printf 'a\nb\n' > in.txt; cat <(LC_ALL=C sort -r in.txt) | tr a-z A-Z
B
A
```

`done < <(cmd)` keeps a `while` loop in the **current** shell (unlike `cmd | while ...`), so counters and arrays assigned in the loop survive. The space between `<` and `<(` is required in `done < <(...)`; without it Bash parses `<<(` differently. Errors inside `<(cmd)` are not automatically checked by the outer command, and the producer may receive SIGPIPE when the consumer stops early. For file names from `find`, prefer `find -print0` over process substitution unless paths are simple.
:::
