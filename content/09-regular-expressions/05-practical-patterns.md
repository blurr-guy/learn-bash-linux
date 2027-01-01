:::why "Build regexes from small tested pieces, not from one giant guess"

Most real patterns are combinations of anchored pieces. Start strict, test on a few positive and negative examples, then relax only what you must.

| Goal | ERE pattern (with `grep -Eo` where extraction is needed) |
|---|---|
| Non-negative integer | `^[0-9]+$` |
| Signed integer | `^-?[0-9]+$` |
| ISO date | `^[0-9]{4}-[0-9]{2}-[0-9]{2}$` |
| Time HH:MM | `^([01][0-9]|2[0-3]):[0-5][0-9]$` |
| Simple email-like token | `[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}` |
| Dotted quad shape | `^([0-9]{1,3}\.){3}[0-9]{1,3}$` |
| key=value | `^[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*$` |
| Log timestamp and level | `^[0-9]{4}-[0-9]{2}-[0-9]{2}[ T][0-9:]{8}[[:space:]]+(INFO\|WARN\|ERROR)` |

A shape regex is not full validation: the dotted-quad pattern accepts `999.1.1.1`, and the email-like pattern is not RFC-compliant. Validate ranges separately when correctness matters.

```transcript
$ printf '12\n-3\n12x\n' | grep -E '^-?[0-9]+$'
12
-3
$ printf 'contact: ops@example.com, sales@example.org.\n' | grep -Eo '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
ops@example.com
sales@example.org
$ printf '09:05\n19:60\n23:59\n' | grep -E '^([01][0-9]|2[0-3]):[0-5][0-9]$'
09:05
23:59
```
:::
