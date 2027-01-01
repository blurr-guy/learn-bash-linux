:::why "read splits a line into variables according to IFS"

`read [options] NAME...` reads one line from standard input (or a file descriptor with `-u FD`), removes the trailing newline, splits the line into fields using `IFS`, and assigns them to the named variables. The last variable receives the rest of the line **including its separators**; extra fields beyond the variable count stay in the last variable. If there are more variables than fields, the extras become empty.

| Option | Effect |
|---|---|
| `-r` | raw: backslash does not escape the next character (almost always use this) |
| `-p PROMPT` | print a prompt on stderr when reading from a terminal |
| `-s` | silent: do not echo input (passwords, only meaningful on a terminal) |
| `-t SECONDS` | time out and return non-zero if no full line arrives |
| `-n N` | read at most N characters (returns when N read or delimiter arrives) |
| `-d DELIM` | use DELIM's first character as line delimiter; `-d ''` means NUL |
| `-a ARRAY` | store the split fields in an indexed array |

`read` exits **0** only if it saw the delimiter (normally newline); at end of file without a newline it returns non-zero even though the partial value is still assigned to the variables. Setting `IFS=` (empty) before `read` disables trimming and splitting, so the whole line goes into the first variable.

```transcript
$ printf 'alice 30 admin\nbob 25 dev\n' | while read -r name age role; do echo "$name|$age|$role"; done
alice|30|admin
bob|25|dev
$ printf 'a b c d\n' | { read -r first rest; echo "first=$first rest=$rest"; }
first=a rest=b c d
$ printf 'x:y:z\n' | { IFS=: read -r a b c; echo "$a-$b-$c"; }
x-y-z
$ printf 'no-newline' | { if IFS= read -r -d '' line; then echo yes; else echo "eof status=$? line=$line"; fi; }
eof status=1 line=no-newline
$ printf '  padded  \n' | { IFS= read -r line; printf '[%s]\n' "$line"; }
[  padded  ]
```
:::
