:::why "Short-circuit lists are commands, not values"

Outside `[[ ]]`, `&&` means "run the right side only if the left succeeded" and `||` means "run the right side only if the left failed". Both are **lists with equal precedence and left associativity**, not boolean expressions with values. `cmd1 && cmd2 || cmd3` works as a simple if/else only when `cmd2` cannot fail; in general prefer explicit `if` blocks.

```transcript
$ true && echo yes
yes
$ false && echo skipped || echo fallback
fallback
$ ! false && echo negated
negated
$ if [ -n "x" ] && [ -d . ]; then echo both; fi
both
$ a=1; b=2; if [[ $a -eq 1 || $b -eq 5 ]]; then echo either; fi
either
$ mkdir -p d && touch d/f && [ -s d/f ] || echo "empty-or-missing"
empty-or-missing
```

`! command` negates a command's exit status. Be careful with exit status in tests: `if [ -f "$f" ] && grep -q x "$f"; then` is clear, while `[ -f "$f" ] && ...` as the last line of a script returns non-zero when the file is absent and can surprise callers. For `[ ]` use `-a`/`-o` only rarely; `[[ a && b ]]` or nested `if` is clearer and safer. Use `&&` and `||` deliberately for short one-line checks and always use `if` when multiple commands or side effects are involved.
:::
