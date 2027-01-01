:::why "Strip path components and extensions using glob patterns"

Parameter expansion can remove the beginning or end of a value. The patterns are **globbing patterns** (like filenames: `*`, `?`, `[abc]`), not regular expressions.

| Syntax | Removes |
|---|---|
| `${var#pattern}` | shortest matching prefix |
| `${var##pattern}` | longest matching prefix |
| `${var%pattern}` | shortest matching suffix |
| `${var%%pattern}` | longest matching suffix |

The classic path idioms: `${path##*/}` is the basename, `${path%/*}` is the directory part, `${name%.*}` strips the last extension, `${name%%.*}` strips from the first dot, `${name##*.}` is the last extension. Remember the pattern is anchored at the edge you choose: `#` only at the start, `%` only at the end.

```transcript
$ f=/var/log/app.tar.gz; echo "${f##*/}|${f%.*}|${f%%.*}|${f##*.}"
app.tar.gz|/var/log/app.tar|/var/log/app|gz
$ p=a/b/c; echo "${p#*/}|${p##*/}|${p%/*}|${p%%/*}"
b/c|c|a/b|a
$ note='  hello  '; echo "[${note#"${note%%[![:space:]]*}"}]"
[hello  ]
$ file=archive.tar.gz; echo "${file#*.}|${file%%.*}"
tar.gz|archive
```

Trimming whitespace has no built-in single operator, but the nested expansion above uses `${note%%[![:space:]]*}` to capture the leading whitespace run as a pattern and then `#` removes it from the front. The mirror image `${note%"${note##*[![:space:]]}"}` removes trailing whitespace. For readability you can wrap these in helper functions later.
:::
