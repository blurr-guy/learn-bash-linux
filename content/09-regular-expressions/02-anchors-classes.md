:::why "Where a match sits decides whether it counts"

A regex engine can match **anywhere** in the string. Anchors pin the match to a position; classes say which one character is acceptable.

- `^` start of line (`grep` works line by line); `$` end of line. `^$` matches an empty line.
- `.` any single character except newline. `\.` is a literal dot.
- `[abc]` one of `a`, `b`, `c`; `[a-z]` a range; `[^0-9]` anything except a digit. A `]` first or `^` not first are literal.
- POSIX classes are locale-aware names inside brackets: `[[:digit:]]`, `[[:alpha:]]`, `[[:alnum:]]`, `[[:space:]]`, `[[:upper:]]`, `[[:lower:]]`, `[[:punct:]]`. Use `LC_ALL=C` when byte ranges must be predictable.
- Shorthand escapes such as `\d` and `\w` are **not** portable in `grep -E`; use `[0-9]` and `[[:alnum:]_]`. They do work in Bash `[[ =~ ]]`, Perl and many modern tools.

```transcript
$ printf 'foo\nfoobar\nbarfoo\n' | grep -E '^foo$'
foo
$ printf 'id=42\nid=abc\n' | grep -E '^id=[0-9]+$'
id=42
$ printf 'a.b\naxb\n' | grep -E '^a\.b$'
a.b
```
:::
