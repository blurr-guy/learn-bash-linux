:::why "Map /dev names to partitions, filesystems and mount points"

Linux exposes storage as block devices under `/dev` (`sda`, `nvme0n1`, `vda`, `sr0`). A disk is partitioned into partitions (`sda1`, `nvme0n1p1`), each may hold a filesystem that is mounted onto a directory.

| Command | Shows |
|---|---|
| `lsblk` | tree of disks, partitions, sizes, mountpoints |
| `lsblk -dn -o NAME,SIZE,TYPE` | no headings, selected columns only |
| `lsblk -f` | filesystem type, label, UUID and mountpoint |
| `findmnt` | mounted filesystems as a tree; `findmnt /path` traces a path to its mount |
| `mount` / `mount \| grep ...` | active mounts and options (ro, rw, noexec) |
| `cat /etc/fstab` | configured mounts applied at boot (not active state) |

```transcript
$ printf 'sda 20G disk\nsda1 20G part /\nsr0 1024M rom\n' > lsblk.txt
$ awk '$3 == "disk" { print $1, $2 }' lsblk.txt
sda 20G
$ printf 'UUID=abc / ext4 rw,relatime 0 1\nUUID=def /data xfs ro,noexec 0 0\n' > fstab.txt
$ awk '$4 ~ /(^|,)ro(,|$)/ { print "read-only", $2 }' fstab.txt
read-only /data
```

`/etc/fstab` fields are `device mountpoint fstype options dump pass`; `noexec`, `nosuid` and `nodev` harden mounts. `df` reflects mounted filesystems, `lsblk` the device tree, and `fstab` the intended configuration — always state which one a question means.
:::
