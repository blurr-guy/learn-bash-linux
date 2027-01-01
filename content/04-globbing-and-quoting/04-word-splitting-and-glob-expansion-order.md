:::why "Order explains the weird results"
Why does `echo *.txt` list files, while `echo "*.txt"` prints the starred word? Why does `$x` sometimes turn into five arguments and sometimes one? Bash applies a fixed sequence of expansions to every command line. Once you know the order — brace, tilde, parameter/command/arithmetic, word splitting, pathname expansion, quote removal — most "unexpected" shell behaviour becomes entirely predictable.
:::

## The expansion pipeline

```text
brace expansion        {a,b} -> a b
tilde expansion        ~ -> /home/you
parameter expansion    $name -> value        ${name:-default}
command substitution   $(cmd) -> output
arithmetic expansion   $((2+3)) -> 5
word splitting         unquoted expansion is split on IFS (space, tab, newline)
pathname expansion     *.txt -> matching filenames
quote removal          remove the quote marks that protected the text
```

## Seeing the order

```transcript
$ mkdir demo && cd demo && touch a.txt b.txt
$ printf '%s\n' *.txt
a.txt
b.txt
$ x='*.txt'
$ printf '%s\n' $x
a.txt
b.txt
$ printf '%s\n' "$x"
*.txt
```

The variable value `*.txt` is expanded, then (because it was unquoted) scanned for globs, so it matches the two files. Quoting the expansion suppresses both word splitting and pathname expansion, so it prints literally.

Word splitting is separate from globbing:

```transcript
$ args="alpha beta"
$ printf '<%s>\n' $args
<alpha>
<beta>
$ printf '<%s>\n' "$args"
<alpha beta>
```

- **Word splitting uses `IFS`** (internal field separators), by default space, tab and newline. It applies only to the **results of unquoted expansions** — never to the literal command line.
- **`"$@"` is special:** within double quotes, `"$@"` expands to each positional parameter as its own word, preserving spaces in each argument. `"$*"` joins them into one word with the first character of `IFS`; unquoted `$@` and `$*` both get split again.

```transcript
$ set -- "one two" "three four"
$ printf '<%s>\n' "$@"
<one two>
<three four>
$ printf '<%s>\n' $@
<one>
<two>
<three>
<four>
$ printf '<%s>\n' "$*"
<one two three four>
```

- **Globs do not apply in redirection targets?** They do, but a target that expands to several words is an error: `echo hi > *.txt` fails with `bash: *.txt: ambiguous redirect` if more than one file matches.

:::exam "Exam tip — why 'noglob' does not stop splitting"
`set -f` disables pathname expansion only; unquoted variables still split on spaces. `IFS=` (empty) stops word splitting but leaves globbing active. Quoting is the only tool that reliably does both. A common exam fragment: `x='a b'; for i in $x; do echo "[$i]"; done` prints two lines `[a]`, `[b]` because splitting happens after parameter expansion.
:::
