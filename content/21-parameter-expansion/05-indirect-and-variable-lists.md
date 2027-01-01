:::why "Read a variable whose name is stored in another variable"

Sometimes the name of a variable is dynamic: you have `name=LAB_HOST` and want the value of `$LAB_HOST`. **Indirect expansion** `${!name}` expands the variable whose name is the value of `name`. A second form lists variable names: `${!prefix*}` or `${!prefix@}` expands to all existing variable names that begin with `prefix`.

```transcript
$ lab_a=1; lab_b=2; name=lab_a; echo "${!name}"
1
$ printf '%s\n' "${!lab_@}" | LC_ALL=C sort
lab_a
lab_b
$ user=ada; var=user; echo "$var -> ${!var}"
user -> ada
```

- `${!name}` performs one level of lookup only; if `name` is unset or the target is unset, it expands to empty (with `set -u` it is an error).
- `${!prefix@}` expands each matching name as a separate word (good for loops); `${!prefix*}` joins them with the first character of `IFS`.
- Do not build variable names from untrusted input and then indirectly expand them unless the name set is restricted; validate names with `[[ $name =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]`.
- For arrays, `${!arr[@]}` gives the **indexes/keys** of the array (module 25); `${#arr[@]}` gives the element count.
- `declare -n ref=other` creates a named reference (Bash 4.3+), a more explicit alternative for passing variables to functions by name.

Avoid clever indirect tricks when a simple `case` or array would be clearer; use `${!name}` mainly for reading defaults like `HTTP_PROXY` variables by constructed name.
:::
