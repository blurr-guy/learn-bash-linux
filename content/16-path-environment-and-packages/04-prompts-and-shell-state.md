:::why "PS1 is a template; $- and set -o describe the shell"

`PS1` is the **primary prompt** string, expanded each time Bash is ready for a command. It is not a normal double-quoted string at assignment time: prompt escapes are decoded at display time.

| Escape | Expands to |
|---|---|
| `\u` / `\h` / `\H` | user name / short host name / full host name |
| `\w` / `\W` | current working directory with `~` / basename only |
| `\$` | `#` for root, `$` otherwise |
| `\d` / `\t` / `\T` / `\@` | date / 24h time with seconds / 12h time / 12h time with AM-PM |
| `\n` / `\\` | new line / literal backslash |
| `\[` ... `\]` | wrap non-printing colour codes so line editing stays aligned |

`PS2` is the continuation prompt (for unfinished quotes or `for` loops), `PS0` is shown after reading a command, and `PROMPT_COMMAND` is a command executed before each prompt. Colours go through `tput` or ANSI escapes wrapped in `\[ \]`.

```transcript
$ printf '%s\n' 'PS1="\u@\h:\w"' "alias ll='ls -l'" > bashrc-sample
$ bash --noprofile --norc -c 'source bashrc-sample; printf "prompt=%s\n" "$PS1"; alias ll'
prompt=\u@\h:\w
alias ll='ls -l'
$ bash -c 'case $- in *i*) echo interactive ;; *) echo non-interactive ;; esac'
non-interactive
$ bash -i -c 'case $- in *i*) echo interactive ;; *) echo non-interactive ;; esac' 2>/dev/null
interactive
```

- `$-` holds current option letters (`i` interactive, `x` trace, `e` errexit, `u` nounset).
- `shopt` toggles Bash-specific options (`shopt -s nullglob`, `globstar`, `expand_aliases`); `set -o` shows or sets Bourne-style options (`set -o pipefail`).
- Configuration belongs in a file you can `source`; unsetting `PROMPT_COMMAND` and keeping prompts simple makes pasted examples easier to read.
:::
