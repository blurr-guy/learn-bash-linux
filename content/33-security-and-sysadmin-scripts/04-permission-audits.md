:::why "Find world-writable files and special bits without following symlinks or changing anything"

Permission audits should be **read-only**: report what exists, never `chmod` automatically. GNU `find` expresses permission tests compactly: `-perm -0002` matches entries with the world-write bit set (all listed bits must be present), `-perm /6000` matches entries with any of setuid/setgid bits, and `-type f` restricts to regular files so symlinks are not followed. On BSD/macOS `find` lacks `-printf`; use `find ... -print0` and inspect each path with `stat`. GNU `stat -c '%a %n'` prints octal mode and name; macOS uses `stat -f '%Lp %N'`. Remember leading zeros in Bash arithmetic make a number octal: `(( (0$mode & 04000) != 0 ))` tests the setuid bit.

```transcript
$ touch clean.txt writable.txt special.bin; chmod 666 writable.txt; chmod 4755 special.bin; find . -maxdepth 1 -type f -perm -0002 -printf '%m %f\n' | LC_ALL=C sort
666 writable.txt
$ find . -maxdepth 1 -type f -perm /6000 -printf '%m %f\n' | LC_ALL=C sort
4755 special.bin
$ mode=4755; printf 'ww=%d suid=%d sgid=%d\n' "$(( (0$mode & 0002) != 0 ))" "$(( (0$mode & 04000) != 0 ))" "$(( (0$mode & 02000) != 0 ))"
ww=0 suid=1 sgid=0
$ ln -s writable.txt link.txt; find . -maxdepth 1 -type l -printf '%f -> %l\n' | LC_ALL=C sort
link.txt -> writable.txt
$ find . -maxdepth 1 -type f -perm -0002 -print0 | xargs -0 -r stat -c '%a %n' | LC_ALL=C sort
666 ./writable.txt
```

Audit scripts should skip virtual and network filesystems when scanning a whole host (`find / -xdev ...` limits to one filesystem; exclude `/proc`, `/sys`, `/dev` and mount points). Handle unusual names with `-print0` and `read -r -d ''` or `sort -z`, and print paths with a clear prefix. Report symlinks separately instead of following them: following a link outside the audit root can escape the tree or loop. Directories need different rules than files (world-writable directories without the sticky bit let any user delete others' files). For a review report, sort findings in the C locale and summarize counts, then hand the list to a human—do not automatically remove setuid bits or tighten permissions, which can break services.
:::
