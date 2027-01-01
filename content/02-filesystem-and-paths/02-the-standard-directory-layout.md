:::why "Knowing the map turns random folders into a system you can reason about"
A Linux machine has tens of thousands of directories. You are not expected to memorise them, but you
are expected to know *where to look*: configuration in `/etc`, logs in `/var/log`, temporary files in
`/tmp`, programs in `/usr/bin`. The Filesystem Hierarchy Standard (FHS) is the shared convention
that makes every distribution predictable. It is also a favourite exam question because it tests
whether you understand the system rather than one machine.
:::

## Why a standard layout exists

If every distribution put its configuration in a different place, a script written for one machine
would break on the next. The **Filesystem Hierarchy Standard** fixes the meaning of the top-level
directories so that `/etc` means the same thing on Debian, Fedora, Alpine and a container image.
The FHS does not force every detail — distributions add their own subdirectories — but the
top-level contract is stable enough to rely on.

The layout separates three kinds of data:

| Kind of data | Where it belongs | Example |
|---|---|---|
| **Static, shared, read-only** | `/usr` | programs, libraries, documentation |
| **Host-specific configuration** | `/etc` | network settings, service configuration |
| **Variable data that changes at runtime** | `/var` | logs, mail queues, caches, databases |

That separation is what lets `/usr` be mounted read-only, shared between containers, or replaced
during an upgrade without touching the machine's identity in `/etc` or its logs in `/var`.

## The top-level directories you must know

| Directory | Purpose | Typical contents |
|---|---|---|
| `/` | the root of the whole tree | the directories below |
| `/bin` | essential user commands | `ls`, `cp`, `bash` (usually a link to `/usr/bin`) |
| `/sbin` | essential system/admin commands | `mount`, `fsck`, `ip` (usually a link to `/usr/sbin`) |
| `/lib` | shared libraries needed to boot | the dynamic loader, libc (usually a link to `/usr/lib`) |
| `/etc` | host-specific configuration | `passwd`, `hosts`, `ssh/`, service configs |
| `/home` | ordinary users' home directories | `/home/student`, `/home/priya` |
| `/root` | the root user's home directory | root's private files (not under `/home`) |
| `/tmp` | temporary files | scratch files, sockets; often cleared at boot |
| `/var` | variable data | `log/`, `spool/`, `cache/`, web content |
| `/usr` | the bulk of user-space software | `bin/`, `lib/`, `share/`, `local/` |
| `/usr/local` | software installed by the administrator | locally compiled tools, not from packages |
| `/opt` | optional add-on software | vendor packages with their own tree |
| `/srv` | data served by this system | web or FTP content, depending on policy |
| `/boot` | files needed to boot | kernel image, initramfs, bootloader config |
| `/dev` | device files | `null`, `zero`, `sda`, `tty`, `pts/` |
| `/proc` | process and kernel information (virtual) | `cpuinfo`, `meminfo`, one directory per process |
| `/sys` | kernel device and driver information (virtual) | block devices, power, firmware views |
| `/run` | runtime state since boot | PID files, sockets, lock files |
| `/mnt` | a mount point for temporary mounts | an administrator's manual mount |
| `/media` | mount point for removable media | USB sticks, CD-ROMs, mounted volumes |

You do not need to memorise every row today. Learn the four big ideas — **configuration** in
`/etc`, **variable data** in `/var`, **software** in `/usr`, **users** in `/home` — and the rest
will follow from use.

:::note "The merged-/usr story: /bin → /usr/bin"
Historically `/bin` held the commands needed to boot before `/usr` was mounted, and `/usr/bin` held
the rest. Modern systems mount everything early, so most distributions now make `/bin`, `/sbin` and
`/lib` **symbolic links** into `/usr`. On such a system:

```text
/bin  -> usr/bin
/sbin -> usr/sbin
/lib  -> usr/lib
```

Nothing breaks: `/bin/ls` still resolves to `/usr/bin/ls`. The reason to know this is that `ls -l /`
shows the links, and an exam may ask why `/bin` and `/usr/bin` appear to contain the same programs.
Check your own machine with `ls -ld /bin /usr/bin`; both spellings work either way.
:::

## Three directories beginners misuse

### `/tmp` is temporary — really temporary

`/tmp` is world-writable (every user may create files) and is usually cleaned at boot or by a timer.
It is the right place for a scratch file you will delete in a minute; it is the wrong place for
anything you want to keep. On a shared machine, other users can see the names in `/tmp`, so do not
put secrets there either. The **sticky bit** on `/tmp` (`drwxrwxrwt`) stops users from deleting each
other's files even though the directory is writable by all.

### `/var` grows

Logs, caches, mail queues and databases live in `/var` because they change while the system runs.
A full `/var` is a classic server outage: the root filesystem has space, but `/var/log` has filled
it. This is why log rotation exists (module 13). When someone says "check the logs", they usually
mean `/var/log`.

### `/proc` and `/sys` are not on disk

These directories are **virtual filesystems** produced by the kernel on demand. Reading
`/proc/cpuinfo` gives you live CPU details; there is no `cpuinfo` file stored on a disk. You can
read them, and some can be written to change kernel settings, but do not try to back them up or
copy them as ordinary data.

## Seeing the standard directories

You can visit the root and list a few standard directories by name. `ls -d` lists the directories
themselves instead of their contents — a flag you will meet properly in section 04.

```transcript
$ cd /
$ pwd
/
$ ls -d /etc /var /tmp /usr /home
/etc
/home
/tmp
/usr
/var
```

The output is sorted by name, not by the order you typed the arguments. You can ask about the
standard subdirectories of `/usr` the same way:

```transcript
$ ls -d /usr/bin /usr/lib /usr/share
/usr/bin
/usr/lib
/usr/share
```

The exact contents of `/usr` vary between distributions and even between minimal and desktop
installs, so never memorise one machine's listing. Learn the categories instead: programs in
`/usr/bin`, libraries in `/usr/lib`, shared data and documentation in `/usr/share`.

:::gnu "Linux, macOS and the FHS"
macOS follows the FHS loosely: `/etc` and `/tmp` are symbolic links into `/private`, `/home` is
managed by automount, and Homebrew installs under `/opt/homebrew` or `/usr/local`. Linux
distributions follow the FHS closely. The *ideas* transfer; the exact contents do not. On any
system, `ls -ld /etc /tmp /home` tells you whether a path is a real directory or a link.
:::

:::warning "Do not “clean up” system directories"
Deleting files under `/etc`, `/usr`, `/var/lib` or `/boot` can stop the machine from booting or from
starting services. There is no recycle bin. Treat every command that writes outside your home
directory as an administrative action: read it twice, and prefer a test directory first.
:::

:::exam "Exam tip — what lives where"
Questions usually ask you to match a directory to its purpose, for example "where are configuration
files stored?" (`/etc`) or "where does the system keep log files?" (`/var/log`). Give the directory
and one sentence of justification: `/etc` holds host-specific configuration because it must survive
software upgrades; `/var` holds data that changes at runtime; `/usr` holds read-only program files.
If asked about `/proc`, say it is a virtual filesystem exposing kernel and process state, not
ordinary files on disk.
:::

:::checkpoint "Check yourself"
1. Which directory holds host-specific configuration, and which holds variable data such as logs?
2. Where is the root user's home directory, and why is it not under `/home`?
3. What does the `t` in `drwxrwxrwt` on `/tmp` mean?
4. Why do `/bin` and `/usr/bin` often contain the same programs?
5. Is `/proc/cpuinfo` stored on your disk? Explain.
6. What is the difference between `/mnt` and `/media`?
:::
