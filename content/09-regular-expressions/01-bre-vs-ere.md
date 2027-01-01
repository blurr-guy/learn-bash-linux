:::why "The same pattern means different things in grep and grep -E"

Regular expressions describe sets of strings. Unix tools historically use **Basic Regular Expressions (BRE)** — plain `grep`, `sed`, older `vi` — while `grep -E`, `awk`, Perl and Bash `[[ =~ ]]` use **Extended Regular Expressions (ERE)**. The characters are mostly the same; the difference is which metacharacters you must escape.

| Feature | BRE (`grep`, `sed`) | ERE (`grep -E`, `awk`, `[[ =~ ]]`) |
|---|---|---|
| one or more | `\+` | `+` |
| zero or one | `\?` | `?` |
| alternation | `\|` | `\|` (write `|` directly in ERE) |
| grouping | `\( \)` | `( )` |
| interval | `\{2,3\}` | `{2,3}` |
| backreference | `\1` | not portable in ERE tools |

The safe rule: **use `grep -E` and write plain ERE syntax**, then escape `+ ? | ( ) { }` when you mean the literal character. ERE is easier to read and matches what Bash's `=~` expects.

```transcript
$ printf 'cat\ncar\ncot\n' | grep -E 'c(a|o)t'
cat
cot
$ printf 'ab\nabb\nabbb\n' | grep -E '^ab{2,3}$'
abb
abbb
$ printf 'a+b\nab\n' | grep -E 'a\+b'
a+b
```
:::
