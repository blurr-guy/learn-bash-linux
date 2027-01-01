:::why "while IFS= read -r is the standard file-reading loop"

The canonical way to process a text file line by line is:

```bash
while IFS= read -r line || [ -n "$line" ]; do
  printf '%s\n' "$line"
done < "$file"
```

`IFS=` preserves leading and trailing whitespace, `-r` preserves backslashes, and the `|| [ -n "$line" ]` condition processes a last line that lacks a trailing newline. Never use `for line in $(cat file)`: it splits on all whitespace, expands globs and loses empty lines. `for line in "$file"` iterates once over the filename, not the file.

```transcript
$ printf 'one\\two\nlast' > data.txt
$ while IFS= read -r line || [ -n "$line" ]; do printf '[%s]\n' "$line"; done < data.txt
[one\two]
[last]
$ printf '1\n2\n3\n' > nums.txt; total=0; while IFS= read -r n; do total=$((total + n)); done < nums.txt; echo "total=$total"
total=6
$ printf 'yes\n' | { read -r -t 1 answer; echo "answer=$answer status=$?"; }
answer=yes status=0
$ printf 'first:second:third\n' | { IFS=: read -r a b c; echo "$c/$b/$a"; }
third/second/first
```

Reading into variables inside a **pipeline** runs the loop in a subshell, so changes vanish. Redirect the file into the loop (`while ...; done < file`) or use process substitution (`done < <(command)`) when the loop must update variables in the current shell. For binary-safe field splitting on a single delimiter, set `IFS` only for the `read` command: `IFS=, read -r a b c`.
:::
