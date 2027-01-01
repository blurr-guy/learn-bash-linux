:::why "Arrays hold ordered lists of strings indexed from zero"

Bash variables can be indexed arrays: ordered lists of strings numbered from 0. Create one with `name=(one two "three words")`, assign with `name[2]=x`, append with `name+=(more)`, and read an element with `${name[i]}`. `"${name[@]}"` expands to each element as a separate word and `"${name[*]}"` joins elements with the first character of `IFS`. `${#name[@]}` is the element count and `${#name[i]}` is the length of element i.

```transcript
$ fruits=(apple "banana split" cherry); echo "${#fruits[@]} ${fruits[1]}"
3 banana split
$ fruits+=(date); echo "${fruits[@]}"
apple banana split cherry date
$ fruits[1]=berry; printf '<%s>\n' "${fruits[@]}"
<apple>
<berry>
<cherry>
<date>
$ echo "${#fruits[@]} ${#fruits[2]} last=${fruits[-1]}"
4 6 last=date
```

Indexes need not be contiguous: `a[5]=x` creates a sparse array whose `${#a[@]}` counts only assigned elements. Negative indexes such as `${a[-1]}` count from the end (Bash 4.2+). Assigning without an index (`a=value`) changes element 0 only. Always quote `"${arr[@]}"` when passing all elements around; unquoted, elements with spaces split and glob characters expand.
:::
