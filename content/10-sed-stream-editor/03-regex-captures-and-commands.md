:::why "Reuse matched parts and insert, change or transliterate"

sed understands regular expressions (BRE by default, ERE with `-E` or `-r`). In the replacement, `&` is the whole match and `\1`..`\9` are parenthesised captures. Remember the classic Emacs/vi habit in an exam question: `\(` and `\)` group in BRE, while `(` and `)` group under `sed -E`.

| Command | Effect |
|---|---|
| `s/pat/rep/` | substitute first match on line |
| `s/pat/rep/g` | substitute all matches on line |
| `y/abc/xyz/` | transliterate characters a→x, b→y, c→z |
| `a TEXT` / `i TEXT` | append / insert a line (GNU allows same-line text) |
| `c TEXT` | change the whole line |
| `p` / `d` / `q` | print / delete / quit |
| `=` | print current line number |
| `-i[.bak]` | edit files in place, optionally keeping a backup |
| `-e 'cmd1' -e 'cmd2'` | run several editing commands |

```transcript
$ printf '2026-01-15\n' | sed -E 's/^([0-9]{4})-([0-9]{2})-([0-9]{2})$/\3\/\2\/\1/'
15/01/2026
$ printf 'hello world\n' | sed 's/hello/HI/; s/^/>> /'
>> HI world
$ printf 'abc\n' | sed 'y/abc/xyz/'
xyz
$ printf 'keep\nline\n' | sed '2d'
keep
```
:::
