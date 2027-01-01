:::why "Control how many times and in what order pieces repeat"

Quantifiers attach to the **single item** before them — one character, one class or one parenthesised group.

| Quantifier | Matches | Example |
|---|---|---|
| `*` | zero or more | `ab*c`: `ac`, `abc`, `abbbc` |
| `+` | one or more | `ab+c`: `abc`, `abbbc` (not `ac`) |
| `?` | zero or one | `colou?r`: `color`, `colour` |
| `{n}` | exactly n | `[0-9]{4}` a four-digit year |
| `{n,}` | n or more | `[0-9]{2,}` two or more digits |
| `{n,m}` | between n and m | `[a-f]{2,4}` |

Parentheses group a sequence so a quantifier applies to all of it: `^(ab)+$` matches `ab`, `abab`, not `aba`. They also form capture groups in tools such as `sed`, `awk` and Bash `=~`, where the matched pieces are available as `\1`/`$1` or `${BASH_REMATCH[1]}`. Alternation `cat|dog` matches either side; wrap it when anchoring: `^(cat|dog)$`.

Greedy quantifiers take as much as possible, then backtrack to let the rest match. `^a.*b$` on `axbxb` matches the whole line. In ERE there is no lazy `*?`; to restrict a match, use a negated class such as `"[^"]*"`.

```transcript
$ printf 'color\ncolour\ncolouur\n' | grep -E '^colou?r$'
color
colour
$ printf 'ab\nabab\naba\n' | grep -E '^(ab)+$'
ab
abab
$ printf '2026-01-15\n26-1-5\n' | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
2026-01-15
```
:::
