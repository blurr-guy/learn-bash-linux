:::why "for iterates over a fixed list of words or a C-style counter"

`for NAME in WORD...; do BODY; done` assigns each word to NAME and runs the body. If the list is omitted, Bash loops over `"$@"`. The words undergo expansion first, so always quote list expansions you want kept intact (`for a in "$@"; do`). `for ((init; condition; step))` is the arithmetic form, familiar from C.

```transcript
$ for x in a b c; do printf '[%s]' "$x"; done; echo
[a][b][c]
$ for i in 1 2 3; do for j in x y; do printf '%s%s ' "$i" "$j"; done; done; echo
1x 1y 2x 2y 3x 3y 
$ for ((i = 1; i <= 4; i++)); do printf '%d,' "$i"; done; echo
1,2,3,4,
$ printf 'hello world\n' | { read -r a b; for w in "$a" "$b"; do echo "<$w>"; done; }
<hello>
<world>
```

`for f in *.txt` expands the glob before the loop starts; if nothing matches, the literal `*.txt` is used unless `shopt -s nullglob` is set. Brace expansion (`{1..5}`, `{a,b}`) is another way to build lists without external commands. Avoid `for x in $(cat file)`: it splits on every whitespace character and globs the results; read files line by line instead (section 4). The loop body shares the current shell, so variable changes persist after a normal `for` finishes.
:::
