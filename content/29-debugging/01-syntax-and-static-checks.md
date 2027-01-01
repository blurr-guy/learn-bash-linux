:::why "bash -n and ShellCheck catch errors before a script touches data"

A script can fail before it runs a single intended command. `bash -n FILE` parses FILE and reports syntax errors **without executing anything**; it is the quickest first check after editing. `bash -n` does not catch bad variable names, unquoted expansions, wrong commands or logic bugs, so static analysis tools like ShellCheck look for those patterns. ShellCheck reports warnings with codes such as SC2086 (quote to prevent splitting), SC2155 (declare and assign separately) and SC2164 (`cd` may fail); you can disable a single line with `# shellcheck disable=SC2086` when it is intentional.

```transcript
$ printf '#!/usr/bin/env bash\nif [ -f x ]; then\n  echo yes\n' > broken.sh; bash -n broken.sh 2>/dev/null; echo "status=$?"
status=2
$ printf '#!/usr/bin/env bash\nname=${1:-world}\necho "hello $name"\n' > ok.sh; bash -n ok.sh; echo "status=$?"
status=0
$ printf 'for i in 1 2; do echo "$i"; done\n' > loop.sh; bash -n loop.sh && echo syntax-ok
syntax-ok
```

`bash -n` only checks the file named on its command line; it does not follow `source`d files. A zero status means the parser reached the end without complaints, not that the script is correct. Make `bash -n` and ShellCheck part of your edit loop: run them on every script after changes, then test behaviour on success, error and empty inputs. When ShellCheck flags a line, read the explanation at shellcheck.net/wiki/SCxxxx and fix the cause unless the pattern is deliberate and documented with a directive.
:::
