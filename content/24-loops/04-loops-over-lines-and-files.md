:::why "while IFS= read -r reads each line unchanged, including the last without a newline"

The standard line-reading loop is:

```bash
while IFS= read -r line || [ -n "$line" ]; do
  printf '%s\n' "$line"
done < "$file"
```

`IFS=` preserves leading and trailing whitespace, `-r` keeps backslashes, and `|| [ -n "$line" ]` runs the body for a final line missing its newline. Never use `for line in $(cat file)`. To read fields from a line use `IFS=, read -r a b c <<< "$line"` (processes one line) or parse with `read -r` inside the loop.

```transcript
$ printf 'alpha\nbeta gamma\n' > sample.txt; while IFS= read -r line || [ -n "$line" ]; do echo "[$line]"; done < sample.txt
[alpha]
[beta gamma]
$ printf 'a\nb\n' | { while IFS= read -r line; do echo "$line"; done; } | wc -l | tr -d ' '
2
$ mkdir -p tree/sub; touch 'tree/a b.txt' tree/sub/c.txt; while IFS= read -r -d '' p; do echo "found:$p"; done < <(find tree -type f -name '*.txt' -print0 | sort -z)
found:tree/a b.txt
found:tree/sub/c.txt
```

A pipeline creates a subshell, so variables changed in `... | while read` vanish afterward. Redirect the file into the loop (`done < "$file"`) or feed the loop with process substitution (`done < <(command)`) so it stays in the current shell. For file names, `find ... -print0` together with `read -r -d ''` handles spaces, tabs and newlines safely. Prefer `while` over`for` whenever the number of items is not known in advance.
:::
