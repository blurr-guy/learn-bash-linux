:::why "Every command returns a status; if runs a block when that status is zero"

Bash has no boolean values: **every command returns an exit status**, where `0` means success/true and non-zero means failure/false. `if LIST; then BODY; fi` runs `BODY` when the last command in `LIST` succeeds. `elif` tests another condition only when earlier ones failed, and `else` is the fallback. The word `fi` closes the block and `then` is required (on the same line after `;` or on the next line).

```transcript
$ n=7; if [ "$n" -gt 5 ]; then echo big; elif [ "$n" -eq 5 ]; then echo five; else echo small; fi
big
$ for x in 0 1; do if (( x )); then echo "x=$x true"; else echo "x=$x false"; fi; done
x=0 false
x=1 true
$ if echo checked; then echo ok; fi
checked
ok
```

The condition can be any command: `if grep -q root /etc/passwd; then ...` tests grep's status. `true`/`false` are commands that always return 0/1. The arithmetic command `(( x ))` returns success when `x` is non-zero, so it doubles as a numeric condition. Keep conditions simple; if a branch grows long, move it into a function. Every `if` needs its `fi`, and `else if` is written `elif`.
:::
