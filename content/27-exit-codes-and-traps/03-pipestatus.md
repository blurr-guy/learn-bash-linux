:::why "Inspect every stage's status immediately after a pipeline"

Without `pipefail`, a pipeline's status is the status of its **last** command, so `grep pattern bigfile | head -1` hides grep failures. With `set -o pipefail`, the pipeline returns the last non-zero status among its stages (or 0 if all succeed). The array `PIPESTATUS` records every stage's status from the most recent foreground pipeline. Read it immediately—any command resets it.

```transcript
$ set -o pipefail; false | true | false; echo "status=$? pipe=${PIPESTATUS[*]}"
status=1 pipe=1 0 1
$ set +o pipefail; bash -c 'set -o pipefail; false | true'; echo "pf=$?"
pf=1
$ bash -c 'false | true'; echo "nopf=$?"
nopf=0
```

Wait: the last command above runs a child Bash with no pipeline around `PIPESTATUS` in the parent, so it prints whatever the child had last. In real scripts, copy `${PIPESTATUS[@]}` into an array in the same shell right after the pipeline. `set -o pipefail` can make pipelines fail when an upstream stage receives SIGPIPE (for example `yes | head -n 1`), so handle that case deliberately (read a fixed count instead of `head`). Combining `pipefail` with `set -e` means a pipeline with any failing stage aborts the script unless used in a condition.
:::
