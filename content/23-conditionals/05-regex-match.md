:::why "Pattern on the right is an unquoted extended regular expression"

Inside `[[ STRING =~ REGEX ]]`, Bash matches STRING against an **extended regular expression** and sets `BASH_REMATCH`: `${BASH_REMATCH[0]}` is the whole match and `${BASH_REMATCH[1]}`, `[2]` and so on are parenthesised capture groups. The regex must be unquoted (or stored in a variable and used unquoted) so Bash can see metacharacters; quote only parts that must be literal.

```transcript
$ if [[ "user42" =~ ^user([0-9]+)$ ]]; then echo "id=${BASH_REMATCH[1]}"; else echo no; fi
id=42
$ s="host=192.0.2.10 port=8080"; if [[ $s =~ host=([^ ]+)[[:space:]]+port=([0-9]+) ]]; then echo "${BASH_REMATCH[1]}:${BASH_REMATCH[2]}"; fi
192.0.2.10:8080
$ ok=0; for v in 1.2.3 1.2 1.2.3.4; do [[ $v =~ ^[0-9]+(\.[0-9]+){2}$ ]] && ok=$((ok+1)); done; echo "three-part=$ok"
three-part=1
$ re='[a-z]+-[0-9]+'; val=abc-12; [[ $val =~ $re ]] && echo matched
matched
```

`=~` is not available in `[ ]`, and regex syntax differs from globs: `^`/`$` anchor, `*`/`+`/`?` apply to the previous atom, `.` matches any character. In Bash 3.2 the regex sometimes had to be quoted; assign it to a variable (`re='...'`) for readability on any version. Remember array indexing and `BASH_REMATCH` after the match, not before. For simple fixed patterns prefer `==` globs, and for complex formats consider `grep -E` or `awk`.
:::
