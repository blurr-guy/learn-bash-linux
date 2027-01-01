:::why "System info is only useful if you read the right layer"

Information commands are read-only, but the wrong one leads to wrong conclusions. These mistakes cost exam marks and production time.

## Common mistakes

:::mistake "Using df and du as if they measure the same thing"
`du -sh dir` below `df` can happen with deleted-open files, sparse files, compression, snapshots or reserved blocks. `df` reports the filesystem; run `lsof +L1` (if present) to find deleted-open files, not `du`.
:::

:::mistake "Ignoring inode exhaustion"
A filesystem can have free bytes but no free inodes, giving `No space left on device` on file creation. Check `df -i`.
:::

:::mistake "Parsing default date output"
`date` output is locale- and timezone-dependent. In scripts use `date -u '+%Y-%m-%dT%H:%M:%SZ'` or `+%s` and pin `TZ=UTC` where needed.
:::

:::mistake "Editing /etc/fstab and assuming it is mounted"
`fstab` is configuration for boot and `mount -a`; active mounts are shown by `findmnt`/`mount`. Test changes with `mount` before relying on them, and remember a bad fstab can block boot.
:::

:::mistake "Confusing shell variables with environment variables"
`FOO=bar` sets a shell variable that child processes do not inherit until you `export FOO`; `FOO=bar cmd` exports only for cmd; `env` shows what children inherit.
:::

## Cheat sheet

| Need | Command |
|---|---|
| Kernel / architecture / distro | `uname -a`, `cat /etc/os-release` |
| Identity / groups | `whoami`, `id` |
| Uptime and load | `uptime`, `nproc`, `cat /proc/loadavg` |
| Space by filesystem / inodes | `df -h`, `df -i` |
| Space by directory / one level | `du -sh dir`, `du -h --max-depth=1 dir` |
| Memory / swap | `free -h`, `free -m` |
| Block devices / filesystems | `lsblk -f`, `lsblk -dn -o NAME,SIZE,TYPE` |
| Mounts / where a path lives | `findmnt`, `findmnt /path` |
| UTC date / epoch | `date -u '+%FT%TZ'`, `date +%s`, `date -u -d @N` |
| Environment / one variable | `env`, `printenv NAME` |
| Terminal / history | `tty`, `history` |

## Checkpoint answers

1. `df` reports mounted filesystem usage; `du` sums space used by files and directories under a path.
2. `du` can under-report because a deleted file still held open occupies blocks with no directory entry; `df` is authoritative for free space on the mount.
3. `free -m` columns: total, used, free, shared, buff/cache, available. `available` is the useful estimate for new workloads.
4. `lsblk` shows the block-device tree (disks, partitions, sizes, types, mountpoints); `mount`/`findmnt` show active mounted filesystems and options.
5. `date -u -d @0 '+%Y-%m-%d %H:%M:%S UTC'` prints `1970-01-01 00:00:00 UTC`; `date +%s` prints epoch seconds.
6. `export NAME` marks a shell variable for inheritance by child processes; `NAME=value cmd` sets it only for that command's environment.

:::
