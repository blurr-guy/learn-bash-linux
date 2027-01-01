:::why "df looks at mounted filesystems; du looks at files inside one"

**`df`** reports space per **mounted filesystem**; **`du`** reports space used by **files and directories**. They answer different questions and can disagree because of deleted-but-open files, reserved blocks, sparse files and mount boundaries.

| Command | Shows |
|---|---|
| `df -h` | human-readable size/used/available/use% per mount |
| `df -Pk /path` | POSIX format, 1024-byte blocks, the filesystem holding /path |
| `du -sh dir` | total human-readable size of dir |
| `du -h --max-depth=1 dir` | one level of subdirectory totals |
| `du -ah dir \| sort -h \| tail` | largest files/directories under dir |
| `du -sb dir` | apparent total bytes (`-b` implies `--apparent-size` and bytes) |

```transcript
$ printf 'Filesystem 1024-blocks Used Available Capacity Mounted on\n/dev/sda1 100000 70000 30000 70%% /\n/dev/sdb1 200000 180000 20000 90%% /data\n' > df.txt
$ awk 'NR > 1 { gsub(/%/, "", $5); print $6, $5 }' df.txt
/ 70
/data 90
$ awk 'NR > 1 && $5 + 0 >= 80 { print "ALERT", $6, $5 }' df.txt
ALERT /data 90%
```

`df -i` shows inode usage — a filesystem can be full of inodes while bytes remain free. `du` follows directories recursively but not symlinks by default; `-L` follows symlinks (dangerous for loops). Mounted filesystem totals in `df` are more trustworthy for free-space decisions; `du` is for finding what uses space.
:::
