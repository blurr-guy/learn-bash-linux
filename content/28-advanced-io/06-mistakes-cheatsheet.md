:::why "FD ordering, heredoc quoting and FIFO blocking"

These advanced I/O features are powerful and easy to misquote.

## Common mistakes

:::mistake "Wrong redirection order"
`cmd 2>&1 >out` duplicates the old stdout onto stderr, then points stdout to out; errors still go to the terminal. Use `cmd >out 2>&1`.
:::

:::mistake "Unquoted heredoc delimiter when literal text is needed"
`cat <<EOF` expands `$var` and `$(cmd)` in the body. Use `cat <<'EOF'` for literal bodies such as generated code or config containing dollar signs.
:::

:::mistake "Forgetting the space in < <(cmd)"
`done < <(find ...)` redirects from process substitution; `done <<(find ...)` is a syntax error or here-doc confusion.
:::

:::mistake "FIFO hangs"
Opening a FIFO for reading blocks until a writer appears and vice versa. Start the reader in the background before writing, or ensure both sides are opened; always wrap temp FIFOs in a mktemp directory with cleanup.
:::

## Cheat sheet

| Task | Syntax |
|---|---|
| Save/restore stdout | `exec 3>&1` then `exec 1>file`, restore `exec 1>&3 3>&-` |
| Open descriptor for shell | `exec 3> file`, `exec 3< file`, close `exec 3>&-` |
| Auto allocate fd | `{fd}> file`, write `>&$fd` |
| Merge stderr into stdout | `cmd >out 2>&1` |
| Here-doc literal / expanding | `<<'EOF'` / `<<EOF` |
| Here-string | `cmd <<< "$value"` |
| Process substitution | `diff <(cmd1) <(cmd2)`, `done < <(cmd)` |
| Named pipe | `mkfifo p`, `reader < p &`, `writer > p`, `wait` |
| Formatted output | `printf '%05d %-8s %.2f\n' ...` |
| Shell-quoted argument | `printf '%q\n' "$value"` |
| Read with timeout / count | `read -r -t 5 -n 10 answer` |

## Checkpoint answers

1. Fds 0, 1 and 2 are stdin, stdout and stderr. `exec 3>log` opens fd 3 onto log for the shell, and `exec 3>&-` closes it.
2. `cmd >out 2>&1` sends both stdout and stderr to out; `cmd 2>&1 >out` points stderr at the previous stdout and only stdout at out.
3. `<<'EOF'` disables parameter and command expansion in the here-document body; `<<EOF` expands them.
4. `<(cmd)` presents cmd's stdout as a file-like path for reading; `>(cmd)` presents a path where writes become cmd's stdin.
5. `done < <(cmd)` uses process substitution so the while loop runs in the current shell and variables persist; a pipeline would run it in a subshell.
6. A FIFO blocks when opened for reading until a writer opens it, and blocks writers until a reader opens it; start one side backgrounded and clean up with a trap.
7. `%q` outputs text quoted so the shell re-reads it as a single word, escaping spaces and special characters.

:::
