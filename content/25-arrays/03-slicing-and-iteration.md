:::why "Take ranges, inspect indexes and choose between elements and keys"

Array slicing uses `${arr[@]:offset:length}` (offset 0-based, length optional). Omitting the length takes everything from offset to the end; a negative offset counts from the end. `"${!arr[@]}"` expands to the list of assigned indexes (or keys for an associative array), which is how you iterate in index order or access the key and value together.

```transcript
$ a=(one two three four); printf '<%s>\n' "${a[@]:1:2}"
<two>
<three>
$ echo "${a[-1]}"; b=("${a[@]:1:2}"); echo "${#b[@]} ${b[*]}"
four
2 two three
$ for i in "${!a[@]}"; do printf '%d=%s ' "$i" "${a[i]}"; done; echo
0=one 1=two 2=three 3=four 
$ for x in "${a[@]}"; do n=$((n + 1)); done; echo "iterated=$n"
iterated=4
```

To copy an array, write `b=("${a[@]}")`; plain `b=$a` copies only element 0. To remove an element use `unset 'a[1]'`, which leaves a gap in the indexes; rebuild with `a=("${a[@]}")` if you need a dense array. Arithmetic indexes inside `${a[i]}` are evaluated as arithmetic expressions; avoid evaluating untrusted index strings with `eval` or unvalidated arithmetic.
:::
