:::why "Pipes turn small tools into one big tool"
No single Unix command does everything. Instead, each command does one job well — sort lines, count them, cut a column, translate characters — and a **pipe** connects the standard output of one to the standard input of the next. A pipeline reads like a sentence: take the file, keep the matching lines, sort them, count duplicates, show the top ten. Learning the pipe is the moment the shell stops being a launcher and becomes a text-processing language.
:::

## The `|` operator

`command1 | command2` starts both commands and connects `command1`'s **stdout** to `command2`'s **stdin**. `command1` writes; `command2` reads. Errors (stderr) are **not** piped unless you redirect them with `2>&1`.

```transcript
$ printf 'banana\napple\ncherry\n' > fruits.txt
$ cat fruits.txt | sort
apple
banana
cherry
$ wc -l < fruits.txt
3
$ printf 'one\ntwo\nthree\n' | wc -w
3
$ false | true; echo "status=$?"
status=0
$ set -o pipefail; false | true; echo "status=$?"
status=1
$ set +o pipefail
```

- **Exit status:** by default a pipeline returns the status of its **last** command. Here `true` succeeds, so `false | true` gives status 0. With `set -o pipefail`, the pipeline returns the last **non-zero** status in the pipe (1 here), which is what production scripts usually want.
- **No shared variables:** in Bash, by default each pipeline stage runs in a subshell. `count=0; printf 'a\nb\n' | while read -r line; do count=$((count+1)); done; echo "$count"` prints 0. Use process substitution or `shopt -s lastpipe` when you need the variable to survive.
- **Streams are streaming:** `command1` does not have to finish before `command2` starts. `tail -f app.log | grep ERROR` filters lines as they arrive.
- **Reading the pipe backwards:** when designing a pipeline, start from its goal on the right (`head -n 5`) and work left toward the data.

## When not to use a pipe

- A command can read the file directly: `sort fruits.txt` avoids spawning `cat`. `cat file |` is harmless but known as a useless use of cat.
- If the consumer expects a *filename* argument (for example `diff`, some `grep` modes), `<()` process substitution (module 28) is the right tool instead of a pipe.
- Tiny one-command tasks do not need a pipe at all.

:::exam "Exam tip — pipe versus redirection"
`a | b` connects `a`'s output to `b`'s input; `a > file` sends `a`'s output to a file; `a < file` gives `a` input from a file. In a question asking "list the logged-in users sorted by name", the answer is `who | cut -d' ' -f1 | sort -u` (or similar), not `who > sort`.
:::
