:::why "Variable bugs are mostly quoting, spacing and scope"

Most failed variable code in scripts comes from a handful of habits. Check these before adding features.

## Common mistakes

:::mistake "Spaces around the equals sign"
`name = "Ada"` is parsed as running command `name` with arguments `=` and `Ada`. Write `name="Ada"`. Inside `(( ))` spaces are fine because it is an arithmetic context, not an assignment statement.
:::

:::mistake "Unquoted expansion in commands"
`rm $file` fails on spaces and can delete the wrong file if `file` contains wildcards; `echo $msg` squeezes spaces. Write `rm -- "$file"` and `printf '%s\n' "$msg"`.
:::

:::mistake "Expecting exported variables from a script to change the caller"
`./config.sh` runs in a child; its variables vanish on exit. Only `source ./config.sh` modifies the current shell. Child processes can never change their parent's environment.
:::

:::mistake "Using $(( )) for non-integer input"
`$(( 10#$x ))` still fails if `x` contains letters or is empty. Validate with `[[ $x =~ ^[0-9]+$ ]]` before arithmetic, especially for counts and sizes from users.
:::

:::mistake "Leaving IFS changed"
`IFS=,` at the top of a script silently changes how every later unquoted expansion splits. Use `IFS=, read -r a b` for a single read or save/restore `IFS` locally.
:::

:::mistake "Forgetting that command substitution strips newlines"
`x=$(wc -l < file)` returns a number; trailing blank lines in captured output disappear. If whitespace matters, do not round-trip data through `$( )`.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Assign literal / expand | `x=text`, `x="a $y"`, `x='$literal'` |
| Command output | `x=$(command)` |
| Arithmetic | `x=$((a * b + 1))`, `(( x++ ))` |
| Export to children | `export NAME=value` |
| One-command environment | `NAME=value command` |
| Remove variable | `unset NAME` |
| Make read-only | `readonly NAME=value` |
| All positional arguments | `"$@"` (list) / `"$*"` (joined by IFS) |
| Argument count / first / status | `$#` / `$1` / `$?` |
| Show all shell variables | `set` (or `declare -p NAME`) |
| Base-10 parse / length | `$((10#$x))` / `${#x}` |

## Checkpoint answers

1. No spaces are allowed: `NAME=value` is an assignment, while `NAME = value` tries to execute a command.
2. Quoting prevents word splitting and pathname expansion, so spaces stay inside one argument and `*` stays literal.
3. Shell variables exist only in the current shell; exported variables are copied into the environment of child processes. Children never affect the parent.
4. `$(command)` captures stdout (minus trailing newlines) in a subshell; `$((expression))` evaluates arithmetic and returns a value.
5. `"$@"` expands each positional parameter as a separate word preserving spaces; `"$*"` joins them into a single word separated by the first character of `IFS`.
6. `IFS` is the input field separator used for unquoted word splitting and `read`; default is space, tab and newline.
7. `010` is octal (8 in decimal); use `10#$x` to force base 10.

:::
