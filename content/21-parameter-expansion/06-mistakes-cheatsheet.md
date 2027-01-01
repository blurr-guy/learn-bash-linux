:::why "Colons, spaces and quoting decide what expansion does"

Parameter expansion is compact and easy to misread. These mistakes cover almost every surprising result.

## Common mistakes

:::mistake "Forgetting the colon when empty should also trigger the default"
`${name-default}` uses the default only when `name` is **unset**; if `name=` is set to empty, it expands to empty. Use `${name:-default}` when empty and unset should both fall back.
:::

:::mistake "Writing ${var:-1} when you meant the last character"
`${s:-3}` is "default 3 if s is unset or empty", not a suffix slice. To slice from a negative offset write a space: `${s: -3}`.
:::

:::mistake "Assuming # and % accept regular expressions"
Patterns are shell globs: `*`, `?`, `[...]`. `sed`-style regexes and `+`/`|` do not work there (unless extended globbing is enabled, which is non-portable). `%%.*` strips from the first dot because `*` matches greedily.
:::

:::mistake "Quoting the whole expansion inconsistently"
`${name:-$default}` inside double quotes stays one word. When a pattern itself contains a variable that may contain spaces, quote the nested part: `${note#"${ws}"}`. Use `"${arr[@]}"` for arrays and `"$@"` for parameters.
:::

:::mistake "Forgetting & in Bash 5.2 replacement text"
In Bash 5.2+, `${s/a/&/}` puts the matched `a` back; `${s/a/\&/}` puts a literal ampersand. If portability to older Bash matters, avoid relying on `&` special behaviour (older versions treat it literally).
:::

:::mistake "Using ${var:?} without a helpful message"
`${var:?}` stops the script with Bash's generic "parameter null or not set"; always add a message (`${CONFIG:?CONFIG must be set}`) when the failure is expected to be seen by a user.
:::

## Cheat sheet

| Task | Expansion |
|---|---|
| Default when unset/empty | `${var:-default}` |
| Default and assign | `${var:=default}` / `: "${var:=default}"` |
| Fail with message | `${var:?message}` |
| Alternate when set/non-empty | `${var:+alt}` |
| Length | `${#var}` |
| Substring | `${var:offset:length}`, `${var: -3}` |
| Remove prefix / longest prefix | `${var#pat}` / `${var##pat}` |
| Remove suffix / longest suffix | `${var%pat}` / `${var%%pat}` |
| Basename / extension | `${path##*/}` / `${name##*.}` |
| Replace first / all | `${var/pat/rep}` / `${var//pat/rep}` |
| Start/end anchored replace | `${var/#pat/rep}` / `${var/%pat/rep}` |
| Upper/lower case all | `${var^^}` / `${var,,}` |
| Dynamic variable lookup | `${!name}` |

## Checkpoint answers

1. `${x:-d}` substitutes `d` when `x` is unset or empty; `${x-d}` only when `x` is unset, so `x=` gives empty with the latter.
2. `${#s}` is the character length of `s`.
3. `${s:2:4}` takes four characters starting at index 2 (characters 3 through 6 in human counting).
4. `${path##*/}` gives the basename; `${path%/*}` gives the directory part.
5. `${path%.*}` removes the shortest suffix starting with a dot (last extension); `${path%%.*}` removes the longest such suffix (from the first dot).
6. `${s//foo/bar}` replaces every occurrence, while `${s/foo/bar}` replaces only the first.
7. `${s^^}` converts all characters to upper case; `${s^}` converts only the first character.
8. `${!name}` treats the value of `name` as a variable name and expands that variable (one level).

:::
