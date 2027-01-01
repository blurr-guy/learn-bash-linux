:::why "Scripts should be safe to rerun and explicit about GNU versus POSIX features"

An **idempotent** script produces the same end state when run twice: use `mkdir -p` instead of `mkdir`, check membership before appending (`grep -qxF -e "$line" -- "$f" || printf '%s\n' "$line" >> "$f"`), use `rm -f`, and avoid appending duplicate content. For mutual exclusion, `mkdir "$lockdir"` is an atomic lock on all filesystems: one process wins, others fail cleanly and can print `busy`. Remove the lock with `rmdir` or a trap.

```transcript
$ d=work; mkdir -p -- "$d"; printf 'line\n' >> "$d/log.txt"; printf 'line\n' >> "$d/log.txt"; grep -cxF -e 'line' -- "$d/log.txt"
2
$ grep -qxF -e 'line' -- "$d/log.txt" || printf 'line\n' >> "$d/log.txt"; grep -cxF -e 'line' -- "$d/log.txt"
2
$ if mkdir "$d/lock" 2>/dev/null; then echo acquired; else echo busy; fi; if mkdir "$d/lock" 2>/dev/null; then echo acquired; else echo busy; fi; rmdir "$d/lock"
acquired
busy
$ bash -c 'x=Hello; printf "%s\n" "$x" | tr "[:upper:]" "[:lower:]"'
hello
$ sh -c 's="Hello World"; case $s in *World) echo posix-case-ok;; esac; printf "%s\n" "${#s}"'
posix-case-ok
11
```

Portability has two axes. If the shebang is `#!/bin/sh`, stay POSIX: `[ ]`, `case`, `$(( ))`, `printf`, and no arrays, `[[ ]]`, `local`-with-assignment quirks, `${var,,}`, `mapfile` or process substitution. If the script targets Bash but must run on macOS's Bash 3.2 as well as Linux, avoid associative arrays, `mapfile`, `${var,,}`, `;&` and namerefs. GNU and BSD/macOS tools also differ: GNU `sed -i 's/a/b/' f` takes no separate backup argument while BSD `sed -i '' 's/a/b/' f` requires one; `stat -c`, `readlink -f`, `date -d`, `grep -P` and `sort -z` are GNU; macOS uses `stat -f`, `date -v` and lacks `grep -P`. When portability matters, write a temp file and `mv` instead of `sed -i`, and use `tr` for case conversion.
:::
