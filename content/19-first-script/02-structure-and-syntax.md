:::why "Small clear sections beat one long line of commands"

A useful script has a predictable shape: shebang, a comment saying what it does and how to call it, strict-mode settings, defaults and validation, then the work, then an exit status. Blank lines and `#` comments do not affect execution; whitespace between words does.

```transcript
$ printf '%s\n' '#!/usr/bin/env bash' '# greet.sh — greet a name' 'name=${1:-world}' 'printf "hello, %s!\n" "$name"' > greet.sh && chmod +x greet.sh
$ ./greet.sh
hello, world!
$ ./greet.sh lab
hello, lab!
$ bash -n greet.sh; echo "syntax=$?"
syntax=0
$ head -n 1 greet.sh
#!/usr/bin/env bash
```

- `bash -n FILE` parses the file without executing it; `bash -v` echoes input lines and `bash -x` traces expanded commands.
- `name=${1:-world}` safely uses the first argument or a default even under `set -u` once validation is in place.
- `printf` is preferred over `echo` for predictable formatting: `echo` may interpret backslashes or treat `-n` specially depending on the shell and `xpg_echo`.
- Avoid extensions in the shebang line, avoid tabs before `#!`, and save files with Unix LF line endings. A CRLF (`\r\n`) line ending turns `bash` into `bash\r` and produces the classic `bad interpreter: No such file or directory` error.
- `bash -n` catches syntax errors only; it cannot see a wrong command name or a logic bug.
:::
