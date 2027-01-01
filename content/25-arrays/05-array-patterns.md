:::why "Track seen values, join safely and use arrays to store command arguments"

Arrays pair naturally with small patterns: a **seen set** uses an associative array; **joining** temporarily sets `IFS` for `"${arr[*]}"`; a **stack or queue** uses `push` (`arr+=("$x")`) and `pop` (`x="${arr[-1]}"; unset 'arr[-1]'`); and **command building** stores each argument in an array and invokes `"${cmd[@]}"` so spaces and empty strings survive.

```transcript
$ a=(b a b c a); declare -A seen=(); out=(); for x in "${a[@]}"; do if [ -z "${seen[$x]+x}" ]; then seen[$x]=1; out+=("$x"); fi; done; echo "${out[*]}"
b a c
$ nums=(1 2 3); saved=${IFS-__unset__}; IFS=,; echo "${nums[*]}"; if [ "$saved" = __unset__ ]; then unset IFS; else IFS=$saved; fi
1,2,3
$ stack=(); for x in one two three; do stack+=("$x"); done; while [ "${#stack[@]}" -gt 0 ]; do printf '%s ' "${stack[-1]}"; unset 'stack[-1]'; done; echo
three two one 
$ cmd=(printf '%s\n' "a b" ""); "${cmd[@]}"
a b

```

Using `"${cmd[@]}"` avoids `eval` and keeps arbitrary arguments intact. Note that arrays cannot be exported to child processes; pass elements as arguments or newline/NUL-separated data instead. For sorting an indexed array in Bash 4.4+, `mapfile -t sorted < <(printf '%s\n' "${arr[@]}" | sort)`, but be careful with elements containing newlines.
:::
