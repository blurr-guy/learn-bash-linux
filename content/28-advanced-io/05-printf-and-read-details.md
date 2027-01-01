:::why "Format output precisely and control reads with timeouts, counts and prompts"

`printf FORMAT ARG...` is the reliable output builtin. Formats reuse if more arguments remain: `printf '%s\n' a b` prints two lines. `%s %d %x %o %f %c %%` print strings, decimal, hex, octal, float, character and percent; flags and widths include `%5d`, `%-8s`, `%05d`, `%.3f`, and `%q` quotes a string so the shell reads it back as one word (Bash 4.4+). `%b` interprets backslash escapes in the argument. Always use `printf --` or put the format first so arguments starting with `-` are safe.

```transcript
$ printf '%3d|%-5s|%05d|%x\n' 7 hi 42 255
  7|hi   |00042|ff
$ printf '%q\n' "a b'c"
a\ b\'c
$ printf '%s\n' one two three
one
two
three
$ printf '%b' 'a\tb\n'
a	b
```

`read` has useful controls beyond `-r`: `-t SECONDS` times out, `-n N` returns after N characters, `-d DELIM` changes the delimiter (`-d ''` means NUL), `-u FD` reads from a descriptor, `-a ARR` splits fields into an array, `-p PROMPT` only works on terminals, and `-s` hides typed input on terminals. `mapfile -t -n COUNT -O ORIGIN` reads lines into an array with a limit and start index. Use `printf` instead of `echo` whenever input or format may start with `-` or contain backslashes.
:::
