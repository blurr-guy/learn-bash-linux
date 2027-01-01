:::why "break leaves the loop; continue skips to the next iteration"

Inside a loop, `break` exits the innermost loop immediately and execution continues after `done`. `continue` skips the rest of the current iteration and jumps to the next one. Both accept a numeric argument `break N` / `continue N` to target N enclosing loops. In a `while` loop, `continue` still re-evaluates the condition; in a C-style `for`, it still runs the step expression.

```transcript
$ for x in 1 2 3 4 5; do if [ "$x" -eq 4 ]; then break; fi; printf '%d ' "$x"; done; echo
1 2 3 
$ for x in 1 2 3 4 5; do if [ "$x" -eq 3 ]; then continue; fi; printf '%d ' "$x"; done; echo
1 2 4 5 
$ for i in a b; do for j in 1 2 3; do if [ "$j" -eq 2 ]; then continue 2; fi; printf '%s%s ' "$i" "$j"; done; done; echo
a1 b1 
$ for x in a b c; do case $x in b) continue ;; esac; echo "$x"; done
a
c
```

A loop's exit status is the status of the last command executed in its body, or 0 if the body never ran. That matters under `set -e`: a loop ending with a failing test like `[ -n "$x" ] && ...` can make the whole loop report failure. Use an explicit `if` or add `|| true` when a failed check is expected. `break` is also useful to stop after the first match when scanning a sorted or prioritized list.
:::
