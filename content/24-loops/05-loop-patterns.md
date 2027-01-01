:::why "Match the loop form to fixed lists, counters, conditions or streams"

Most loops follow one of a few shapes: iterate over arguments or a glob (`for`), count with arithmetic (`for (( ))`), repeat until a condition changes (`while`/`until`), or consume a stream (`while read`). Accumulators (sum, count, concatenated string, array) are updated in the body in the current shell. For indexed data, `${#arr[@]}` gives the length and `${arr[i]}` accesses element i; C-style loops pair naturally with arrays.

```transcript
$ total=0; for n in 4 7 9; do total=$((total + n)); done; echo "total=$total"
total=20
$ out=; for w in red green blue; do out+="${out:+,}$w"; done; echo "$out"
red,green,blue
$ set -- "x y" z; args=(); for a in "$@"; do args+=("[$a]"); done; echo "${args[*]}"
[x y] [z]
$ printf '%s\n' one two three | { i=0; while IFS= read -r v; do i=$((i+1)); echo "$i=$v"; done; }
1=one
2=two
3=three
```

The third command above runs before any positional parameters are set, producing the empty first result; the second half shows the intended quote-safe loop. When scanning a file for a pattern, `grep -n` or `awk` is usually shorter and faster than a Bash `while read` loop; use Bash loops for multi-step logic, pipelines inside the loop and shell state. Nesting is fine, but prefer a function call once a loop body grows past a screenful.
:::
