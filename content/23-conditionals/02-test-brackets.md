:::why "Use double brackets in Bash: safer splitting, patterns and regex"

`test EXPR` and its synonym `[ EXPR ]` are shell builtins. Bash also offers the keyword `[[ EXPR ]]`, which is almost always the better choice inside scripts. `[[ ]]` does **not** word-split or glob expansions, supports `&&`, `||`, `!` and grouping directly, and adds pattern and regex matching.

| Test | Meaning |
|---|---|
| `[ -e p ]`, `[ -f p ]`, `[ -d p ]`, `[ -L p ]` | exists, regular file, directory, symlink |
| `[ -r p ]`, `[ -w p ]`, `[ -x p ]`, `[ -s p ]` | readable, writable, executable, non-empty |
| `[ -z "$s" ]`, `[ -n "$s" ]` | empty string, non-empty string |
| `[ "$a" = "$b" ]`, `[ "$a" != "$b" ]` | string equality / inequality |
| `[ "$a" -eq "$b" ]`, `-ne -lt -le -gt -ge` | integer comparison |
| `[[ $a == pat* ]]`, `[[ $a != pat* ]]` | glob pattern match (rhs unquoted is a pattern) |

Inside `[ ]` always quote variables and put spaces around every token; `[ -f "$f" ]` is correct while `[-f "$f"]` is a command-not-found error. Use `[[ ]]` when comparing strings that might be empty or contain spaces. `=` and `==` compare strings in `[[ ]]`, never numbers; `(( a > b ))` compares integers arithmetically.

```transcript
$ s=''; if [[ -z $s ]]; then echo empty; fi; if [ -z "$s" ]; then echo also-empty; fi
empty
also-empty
$ f=notes.txt; [[ $f == *.txt ]] && echo text-file
text-file
$ a=9; b=10; if [[ $a -lt $b ]]; then echo "lt=$?"; fi
lt=0
$ [[ -n "hello world" && ! -d ghost ]] && echo nonempty-no-dir
nonempty-no-dir
```
:::
