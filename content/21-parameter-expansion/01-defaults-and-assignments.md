:::why "Handle unset and empty values inline without an if statement"

Parameter expansion `${...}` transforms a variable's value (or a missing variable) without running an external command. The most common family supplies defaults and checks. A **colon** means "unset or empty"; without it only an unset variable triggers the action.

| Syntax | If `var` is unset | If `var` is empty | Otherwise |
|---|---|---|---|
| `${var:-word}` | `word` | `word` | `$var` |
| `${var-word}` | `word` | empty | `$var` |
| `${var:=word}` | assign `word`, use it | assign `word`, use it | `$var` |
| `${var=word}` | assign `word`, use it | empty | `$var` |
| `${var:?message}` | error + exit, message | error + exit, message | `$var` |
| `${var:+word}` | empty | empty | `word` |
| `${var+word}` | empty | `word` | `word` |

`word` itself is expanded, so it can contain other variables or command substitutions. `${var:=word}` only works on variables that can be assigned (not positional parameters or special variables).

```transcript
$ unset name; echo "[${name:-anon}][${name-anon}]"
[anon][anon]
$ name=; echo "[${name:-anon}][${name-anon}]"
[anon][]
$ unset port; : "${port:=8080}"; echo "port=$port"
port=8080
$ user=ada; echo "greeting=${user:+hello $user}"
greeting=hello ada
$ unset token; echo "[${token:-missing}][${token:+set}]"
[missing][]
```

`: "${port:=8080}"` is the idiom for "assign a default and discard the value"; the no-op command `:` returns 0. `${var:?custom message}` is useful inside scripts: if `var` is unset or empty, Bash prints `message` to stderr and a non-interactive shell exits.
:::
