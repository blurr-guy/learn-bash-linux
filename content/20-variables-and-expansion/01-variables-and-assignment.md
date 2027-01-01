:::why "Names hold strings; no spaces are allowed around the equals sign"

A shell variable is a named string stored in the current shell. Assign with **`NAME=value`** — no spaces around `=`. `NAME = value` tries to run a command called `NAME` with arguments `=` and `value`. Names are case-sensitive and may contain letters, digits and underscores, not starting with a digit. By convention environment variables and constants are `UPPER_CASE`, ordinary script variables lowercase.

```transcript
$ label="Unix Lab"; echo "$label"
Unix Lab
$ count=3; count=$((count + 2)); echo "$count"
5
$ a=left b=right; echo "$a-$b"
left-right
$ empty=; printf '<%s>\n' "$empty"
<>
```

The right-hand side is expanded **before** assignment, with no word splitting or globbing: `x=$y` keeps the whole value of `y` even if it has spaces. To store literal text, quote it: `msg='hello world'`. To store the output of a command, use command substitution: `now=$(date -u +%Y)`. You can also assign the result of arithmetic expression with `$(( ))`. `declare -p NAME` shows a variable's value and attributes, and `set` with no arguments lists all shell variables (careful, that is long).
:::
