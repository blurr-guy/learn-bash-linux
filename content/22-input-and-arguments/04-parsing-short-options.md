:::why "getopts loops through -a -b value options using OPTIND and OPTARG"

`getopts OPTSTRING NAME [ARGS]` is a Bash builtin that parses short options (`-v`, `-n 3`, clustered `-vq`) one per iteration. On each call it sets variable `NAME` to the option letter, `OPTARG` to the option's argument when it takes one, and `OPTIND` to the index of the next argument to process. The loop ends when `getopts` returns non-zero, and then `shift $((OPTIND - 1))` removes the processed options.

**OPTSTRING** lists valid option letters. A letter followed by `:` requires an argument (`n:`); a leading `:` puts `getopts` into silent error mode:

| Problem | Without leading `:` | With leading `:` |
|---|---|---|
| invalid option `-x` | prints its own message; `opt` = `?`, `OPTARG` unset | no message; `opt` = `?`, `OPTARG` = `x` |
| missing argument for `n:` | prints its own message; `opt` = `?` | `opt` = `:`, `OPTARG` = `n` |

Always reset `OPTIND=1` before parsing again (and make it `local` inside functions). `getopts` stops at the first non-option operand and does **not** understand long options such as `--verbose`; handle those with a manual `while`/`case` loop when needed. `--` ends option parsing.

```transcript
$ parse() { local OPTIND=1; while getopts ':u:n:h' opt; do case $opt in u) echo "user=$OPTARG" ;; n) echo "num=$OPTARG" ;; h) echo help ;; :) echo "missing $OPTARG" ;; \?) echo "bad $OPTARG" ;; esac; done; shift $((OPTIND - 1)); echo "rest=$*"; }
$ parse -u alice -n 3 file1 file2
user=alice
num=3
rest=file1 file2
$ parse -u
missing u
rest=
$ parse -x
bad x
rest=
$ parse -u alice -- -n
user=alice
rest=-n
```
:::
