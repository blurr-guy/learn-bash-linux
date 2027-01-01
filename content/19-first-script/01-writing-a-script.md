:::why "Save a command sequence in a file, run it, then make it a program"

Typing commands interactively is ephemeral; a **script** is a text file of commands that Bash reads and executes. The conventional extension is `.sh` but Unix does not care about extensions: what matters is the file's contents and whether it is executable. A script usually starts with a **shebang** (`#!`) naming the interpreter and one optional argument:

```text
#!/usr/bin/env bash
```

`#!/bin/bash` names an absolute interpreter path; `#!/usr/bin/env bash` asks `env` to find `bash` in `PATH`, which is more portable across systems where Bash lives elsewhere. The shebang must be the **very first line** (no leading blank line or spaces). After that, `#` starts a comment that runs to end of line.

```transcript
$ printf '%s\n' '#!/usr/bin/env bash' 'WHO=script' 'echo "ran $WHO"' > hello.sh && chmod +x hello.sh
$ ./hello.sh
ran script
$ bash hello.sh
ran script
$ bash -c 'source ./hello.sh; echo "after=$WHO"'
ran script
after=script
$ bash -c './hello.sh; echo "after=${WHO:-unset}"'
ran script
after=unset
```

The first form runs the file as its own program (the kernel reads the shebang); `bash hello.sh` starts Bash explicitly and ignores the shebang; `source hello.sh` runs the commands in the current shell so variables persist. Remember: the current directory is normally **not** in `PATH`, so run a script in your working directory as `./hello.sh`.
:::
