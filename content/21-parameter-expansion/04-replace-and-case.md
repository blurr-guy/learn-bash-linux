:::why "Replace text and change case without sed or tr"

Bash can replace substrings and change letter case directly inside `${...}`. The pattern in replacement is a glob pattern, and the replacement is expanded. In Bash 5.2+, `patsub_replacement` is on by default, so an unescaped `&` in the replacement means "the matched text"; escape it as `\&` when you want a literal ampersand.

| Syntax | Result |
|---|---|
| `${var/pat/rep}` | replace the **first** match of `pat` with `rep` |
| `${var//pat/rep}` | replace **all** matches |
| `${var/#pat/rep}` | replace `pat` only at the **start** |
| `${var/%pat/rep}` | replace `pat` only at the **end** |
| `${var/pat}` | delete the first match (replacement empty) |
| `${var^^}` / `${var,,}` | convert all to upper / lower case |
| `${var^}` / `${var,}` | convert the first character to upper / lower |
| `${var^^[a-z]}` / `${var,,[A-Z]}` | convert matching characters only |

```transcript
$ p=a/b/c; echo "${p/\//-} ${p//\//-}"
a-b/c a-b-c
$ p=/usr/bin/x; echo "${p/#\//} ${p/%x/y}"
usr/bin/x /usr/bin/y
$ s="hELLO wORLD"; echo "${s^^}|${s,,}|${s^}|${s,}"
HELLO WORLD|hello world|HELLO wORLD|hELLO wORLD
$ tag='id=10;id=20'; echo "${tag//id/KEY}"
KEY=10;KEY=20
```

In a pattern, characters such as `/` need escaping (`\/`) if you keep `/` as the delimiter, or choose another expansion? Parameter expansion always uses `/` to separate pattern and replacement, so escape literal slashes in the pattern. Case conversion is locale-aware; set `LC_ALL=C` when only ASCII letters should change.
:::
