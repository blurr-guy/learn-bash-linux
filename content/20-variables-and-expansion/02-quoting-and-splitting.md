:::why "Quote expansions unless you explicitly want splitting or globbing"

Bash performs **word splitting** and **pathname expansion (globbing)** on unquoted expansion results. That is useful interactively (`for f in *.txt`), but it is the source of most script bugs: a filename with spaces becomes several words and `*` turns into a list of files.

| Form | Behaviour |
|---|---|
| `'literal $text'` | everything literal, no expansion at all |
| `"double $text"` | expands variables, `$( )` and `$(( ))`; keeps spaces and globs intact |
| `\$text` | backslash escapes one character outside single quotes |
| `$'a\tb\n'` | ANSI-C quoting: backslash escapes are interpreted (`\t`, `\n`, `\x41`) |
| `"$@"` | each positional parameter as a separate word; always quote it |
| `${NAME}` | braces delimit the name: `${NAME}s` is value plus `s` |

```transcript
$ msg='a  b c'; printf '<%s>\n' "$msg"
<a  b c>
$ printf '<%s>\n' $msg
<a>
<b>
<c>
$ printf '<%s>\n' "$msg"
<a  b c>
$ printf '%s\n' "${msg}x" '$msg'"$msg"
a  b cx
$msga  b c
```

Rule of thumb: **double-quote every variable expansion** (`"$name"`, `"${arr[@]}"`, `"$@"`) unless you deliberately want splitting. Note that `$@` inside double quotes is special: it expands to separate words per argument, preserving spaces; `"$*"` joins all arguments into one word using the first character of `IFS` (a space by default). Do not store lists as space-separated strings with the intent to split them later; use arrays for that (module 25).
:::
