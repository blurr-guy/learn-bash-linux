:::why "Unquoted tests, cd failures and CRLF line endings cause classic failures"

Most shell bugs are not exotic. **Unquoted expansions** break when a value is empty or contains spaces: `[ $x = y ]` becomes `[ = y ]` and errors with status 2, while `[[ $x = y ]]` handles the empty string and returns status 1 cleanly. **Failed `cd`** does not stop a script unless you check it or run under `set -e`; the following commands then operate on the wrong directory. **CRLF line endings** leave a `\r` at the end of every line: a shebang becomes `#!/bin/bash\r` (the interpreter path is wrong), variable values carry trailing carriage returns, and tests fail mysteriously.

```transcript
$ x=; [ $x = y ] 2>/dev/null; echo "unquoted-status=$?"
unquoted-status=2
$ x=; [[ $x = y ]]; echo "double-bracket-status=$?"
double-bracket-status=1
$ printf 'a,b\r\nc,d\r\n' > crlf.csv; echo "cr-lines=$(grep -c $'\r' crlf.csv)"; tr -d '\r' < crlf.csv | tail -n 1
cr-lines=2
c,d
$ bash -c 'cd /no/such/dir 2>/dev/null; echo "cd-status=$? ran-next=yes"'
cd-status=1 ran-next=yes
```

Other frequent culprits: `read` without `-r` eating backslashes, `[ -f $file ]` failing on paths with spaces, missing `--` before user-supplied file names, `grep` returning 1 under `set -e` when nothing matched, and `$?` overwritten before it is saved. Detect CRLF with `grep -c $'\r' file` or `file`; convert with `tr -d '\r'` or `sed 's/\r$//'`. Guard directory changes: `cd -- "$dir" || exit 1`.
:::
