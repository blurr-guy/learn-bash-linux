:::why "PATH decides which file runs when you type a name"

When you type a command that is not a builtin, function, alias or keyword, Bash searches the directories listed in the **`PATH`** environment variable from left to right and runs the **first executable regular file** whose name matches. Understanding that order explains "command not found", why installing a tool into `/usr/local/bin` can still lose to an older copy in `/usr/bin`, and why `./script` needs the slash.

| Command | Answers |
|---|---|
| `type NAME` / `type -a NAME` | all matches, in precedence order |
| `type -t NAME` | `alias`, `keyword`, `function`, `builtin` or `file` |
| `command -v NAME` | the name or path the shell would run |
| `command -V NAME` | same with a human description |
| `hash` / `hash -r` | remembered lookup table / forget it after PATH changes |
| `which NAME` | an **external** program that only searches PATH; it does not know aliases or functions |

`PATH` is a colon-separated list; an empty entry means the current directory, which is a security risk, so never rely on it. `type` is a shell builtin and therefore tells the truth about the current shell.

```transcript
$ mkdir -p localbin && printf '#!/usr/bin/env bash\necho hi-from-localbin\n' > localbin/hello && chmod +x localbin/hello
$ PATH="localbin:$PATH" command -v hello
localbin/hello
$ PATH="localbin:$PATH" type -t hello
file
$ type -t echo
builtin
$ type -t if
keyword
```
:::
