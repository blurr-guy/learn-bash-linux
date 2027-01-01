:::why "mktemp avoids collisions and symlink attacks; same-directory temp plus mv is atomic"

Never hard-code predictable temporary names such as `/tmp/myscript.tmp` or `/tmp/work.$$`: other users can pre-create them as symlinks, concurrent runs collide, and stale files confuse later runs. `mktemp` creates a unique file with restrictive permissions and prints its path; `mktemp -d` creates a private directory. Always quote the path, install an `EXIT` trap to remove it (`rm -f -- "$tmp"`, `rm -rf -- "${tmp:?}"`), and for replacing a file **create the temporary in the same directory** as the target so `mv` is an atomic rename on the same filesystem.

```transcript
$ bash -c 'd=$(mktemp -d); [ -d "$d" ] && echo dir-ok; case $d in */tmp.*) echo pattern-ok;; esac; rm -rf -- "$d"'
dir-ok
pattern-ok
$ d=$(mktemp -d); printf 'new\n' > "$d/.out.tmp"; printf 'old\n' > "$d/out.txt"; mv -f -- "$d/.out.tmp" "$d/out.txt"; cat "$d/out.txt"; ls -A "$d"; rm -rf -- "$d"
new
out.txt
$ tmp=$(mktemp); printf 'data\n' > "$tmp"; wc -l < "$tmp" | tr -d ' '; rm -f -- "$tmp"
1
```

Prefixing the template with a directory puts the temp next to its target: `tmp=$(mktemp "$(dirname -- "$file")/.replace.XXXXXX")`. Then write, check the write succeeded, and `mv -f -- "$tmp" "$target"`. If the script fails midway, the trap removes the leftover without touching the target. Use `trap 'rm -rf -- "${tmp:?}"' EXIT` so an empty or unset variable aborts cleanup instead of running `rm -rf` on an unintended path (note `"${tmp:?}"` also needs `tmp` set). For private data, rely on `mktemp`'s 0600/0700 modes rather than `umask` guesswork.
:::
