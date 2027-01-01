:::why "Unquoted paths, fixed temp names, eval and GNU-only flags break otherwise good scripts"

These are the safety and style mistakes reviewers look for first.

## Common mistakes

:::mistake "Unquoted variables and file names"
`rm -rf $dir/`, `for f in $(ls)` and `cp $src $dst` break on spaces, split globs and can delete the wrong path. Quote every expansion and add `--` before user paths.
:::

:::mistake "Predictable temporary files"
`tmp=/tmp/work.$$` can collide or be pre-created as a symlink to another file. Use `mktemp`/`mktemp -d`, keep the temp in the target directory for atomic `mv`, and clean it in an `EXIT` trap.
:::

:::mistake "eval on input"
`eval "cmd $userinput"` executes shell syntax supplied by the caller. Validate with an allow-list or build an argv array and run `"${cmd[@]}"`.
:::

:::mistake "Ignoring portability"
`sed -i`, `stat -c`, `readlink -f`, `date -d` and `${var,,}` behave differently or do not exist on BSD/macOS or `/bin/sh`. State the target shell and use POSIX constructs for `#!/bin/sh` scripts.
:::

## Cheat sheet

| Task | Safe idiom |
|---|---|
| Strict header | `set -euo pipefail` |
| Script entry point | `main() { ...; }; main "$@"` |
| Temp file / dir | `tmp=$(mktemp)`, `dir=$(mktemp -d)` |
| Cleanup | `trap 'rm -rf -- "${tmp:?}"' EXIT` |
| Atomic replace | temp in same dir, write, `mv -f -- "$tmp" "$target"` |
| Guard variable | `"${var:?message}"` (aborts if unset/empty) |
| End of options | `cp -p -- "$src" "$dst"`, `grep -qxF -e "$line" -- "$file"` |
| Validate number | `[[ $n =~ ^[0-9]+$ ]]` then `$((10#$n))` |
| Idempotent dir / link | `mkdir -p`, `ln -sfn` (or `rm -f` then `ln -s`) |
| Atomic lock | `mkdir "$lockdir"` in an `if` |
| Check command exists | `command -v jq >/dev/null || exit 1` |
| Timestamp label | `date -u +%Y%m%dT%H%M%SZ` |
| POSIX case change | `tr '[:upper:]' '[:lower:]'` |

## Checkpoint answers

1. `-e` exits on an unchecked failing command, `-u` errors on unset variable expansion and `pipefail` makes a pipeline fail if any stage fails.
2. `mktemp` creates a unique file (or directory with `-d`) with private permissions and prints its path; fixed names are predictable and can collide or be attacked via symlinks.
3. If `tmp` is empty, `rm -rf -- "$tmp/"` becomes `rm -rf -- /`; `${tmp:?}` aborts cleanup when `tmp` is unset or empty.
4. `$(ls)` splits names on whitespace, expands glob characters in names and hides dotfiles; use globs, arrays or `find -print0` with `read -d ''`.
5. `mkdir -p` succeeds when the directory already exists, making reruns safe.
6. GNU `sed -i` uses an attached or optional suffix (`sed -i 's/a/b/' f`); BSD/macOS `sed -i` requires an argument (`sed -i '' 's/a/b/' f`). Write a temp file and rename for portable scripts.
7. Validate the label against `^[A-Za-z0-9][A-Za-z0-9._-]*$`, refuse an existing destination, stage in a `mktemp -d` directory under the backup root, copy, verify with `diff -r`, rename into place, and clean the staging directory in an `EXIT` trap.

:::
