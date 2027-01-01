:::why "Trace expanded commands to stderr, customise PS4 and trace only the region you care about"

`set -x` (or running `bash -x script`) enables **xtrace**: before each simple command, Bash writes the expanded command to **stderr**, prefixed by the value of `PS4` (default `+ `). Because the trace goes to stderr, stdout stays clean for pipelines and tests. `set +x` turns tracing off. `bash -x` traces from the very start, while `set -x` inside the script lets you trace only a suspicious block. `PS4` can include `$LINENO` and other variables, expanded at trace time.

```transcript
$ bash -x -c 'x=2; echo $((x + 3))' 2>&1
+ x=2
+ echo 5
5
$ printf 'echo start\nname=Ada\necho "hi $name"\n' > trace.sh; PS4='@${LINENO}: ' bash -x trace.sh 2>&1
@1: echo start
start
@2: name=Ada
@3: echo 'hi Ada'
hi Ada
$ bash -c 'set -x; a=1; set +x; b=2; echo "$a$b"' 2>&1
+ a=1
+ set +x
12
$ bash -c 't=$(mktemp); exec 9>"$t"; BASH_XTRACEFD=9; PS4="> "; set -x; n=2; set +x; unset BASH_XTRACEFD; exec 9>&-; cat "$t"; rm -f -- "$t"' 2>&1
> n=2
> set +x
```

Setting `BASH_XTRACEFD=9` after `exec 9>file` redirects the trace to descriptor 9 instead of stderr; unset it and close the descriptor when done. `PS4='+${BASH_SOURCE##*/}:$LINENO: '` shows file and line. Remember that `set -x` traces *expanded* words, so it reveals the actual values variables held—priceless for quoting bugs. Do not leave `set -x` enabled in production output: trace output is noisy and may expose secrets. `bash -v` is different: it prints each input line as Bash reads it, before expansion.
:::
