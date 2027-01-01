:::why "Every new file starts with a mode you did not type"
You run `touch report.txt` and it appears as `644`. You run `mkdir project` and it appears as
`755`. Nobody typed those numbers; the **umask** chose them. If you do not understand the umask,
you cannot explain why a file is readable by everyone, why a colleague cannot write to a shared
directory, or why the same script behaves differently under cron. Ownership is the other half of
the story: a file's group decides which team can use it without making it world-readable.
:::

## The umask is a subtraction mask

When a process creates a file or directory, the kernel starts from a **base mode** and removes the
bits set in the process's umask:

| Object | Base mode | Meaning |
|---|---:|---|
| Regular file | `666` | read and write for all three classes; execute is never granted by default |
| Directory | `777` | read, write and execute for all three classes |

The resulting mode is `base & ~umask` — bitwise "base AND NOT umask". A `1` in the umask means
"take that permission away from new objects". It does **not** mean "grant".

| umask | New file | New directory | Typical use |
|---:|---|---|---|
| `022` | `644` (`rw-r--r--`) | `755` (`rwxr-xr-x`) | default on many Linux systems: owner writes, everyone reads |
| `027` | `640` (`rw-r-----`) | `750` (`rwxr-x---`) | group reads, outsiders nothing |
| `077` | `600` (`rw-------`) | `700` (`rwx------`) | private work on a shared machine |
| `002` | `664` (`rw-rw-r--`) | `775` (`rwxrwxr-x`) | collaborative group directory |

```transcript
$ umask 022
$ printf 'x\n' > a.txt
$ mkdir d
$ stat -c '%a %n' a.txt d
644 a.txt
755 d
$ umask 027
$ printf 'x\n' > b.txt
$ mkdir e
$ stat -c '%a %n' b.txt e
640 b.txt
750 e
$ umask 077
$ printf 'x\n' > c.txt
$ mkdir f
$ stat -c '%a %n' c.txt f
600 c.txt
700 f
$ umask
0077
```

`umask` with no argument prints the current mask. `umask -S` prints the permissions that will be
**allowed** in symbolic form, which some people find easier to read:

```transcript
$ umask 022
$ umask -S
u=rwx,g=rx,o=rx
```

Read `u=rwx,g=rx,o=rx` as "new objects may have all owner bits, and read/execute for group and
other". The file base `666` then loses the execute bits it never had, leaving `644`.

## The umask is per process and inherited

A shell sets a umask for itself; every program it starts inherits that value. That is why a script
can create files with different modes from your interactive shell, and why a service started by
`systemd` may have a different default. To see the current value:

```bash
umask          # octal
umask -S       # symbolic "allowed" form
```

To change it for the rest of the current shell session:

```bash
umask 077
```

To change it permanently, put the command in a startup file such as `~/.bashrc` (module 16), or
set it system-wide in `/etc/profile` or `/etc/login.defs`. In a script, set it explicitly near the
top if the files you create must have predictable modes:

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 077          # private files from here on
```

:::warning "The umask does not touch existing files"
Changing the umask affects only objects created **afterwards** in that process and its children.
`umask 077` will not make an existing `644` file private; use `chmod` for that. A common support
question — "I changed the umask but the old logs are still world-readable" — has exactly this
answer.
:::

:::mistake "`umask 777` does not mean 'give everyone everything'"
It is the opposite. A umask of `777` removes read, write and execute from all three classes, so new
files are created as `000` and new directories as `000` (and a directory with no `x` cannot even
be entered). If you want permissive new files, use a **small** mask such as `022` or `002`. The
umask lists what to **remove**, not what to grant.
:::

## Ownership: user and group

Every file has an owner UID and a group GID. The commands that change them are:

| Command | Effect | Example |
|---|---|---|
| `chown USER FILE` | change the owner | `chown student report.txt` |
| `chown USER:GROUP FILE` | change owner and group together | `chown student:students report.txt` |
| `chown :GROUP FILE` | change only the group | `chown :students report.txt` |
| `chgrp GROUP FILE` | change only the group | `chgrp students report.txt` |
| `chown -R USER:GROUP DIR` | recurse through a tree | `chown -R student:students project` |

Changing the **owner** normally requires root: an ordinary user must not be able to hand a file to
someone else (that would let them plant files in another account, or escape disk quotas). Changing
the **group** is more permissive: on Linux the owner may change a file's group to any group they
belong to. Root can do either without restriction.

Because these operations usually need privilege, they are shown here as illustrative commands
rather than live transcripts:

```text
# Run by root, or with sudo, on a real system:
chown student report.txt
chown student:students report.txt
chgrp students report.txt
chown -R student:students project
```

`chown -R` follows the same warning as `chmod -R`: it touches every entry in the tree. A typo in
the path can hand an entire home directory to the wrong account. Check with `ls -ld` and consider
`chown -R --from=olduser:oldgroup` (GNU) when repairing a known mistake.

## Groups are the sharing mechanism

Your primary group is recorded in `/etc/passwd`; supplementary groups come from `/etc/group`. To
see both:

```bash
id -Gn          # all group names
groups          # same idea, friendlier output
id -g           # primary GID only
```

A file's group is useful when a team needs access but the rest of the machine does not. Suppose
`project/` is owned by `student`, group `developers`, and should be writable only by that team:

```bash
chgrp developers project
chmod 2770 project
```

The leading `2` is the **setgid** bit, taught properly in section 04. On a directory it means "new
entries inherit this directory's group" — so files created by any team member stay in the
`developers` group instead of switching to the creator's primary group. Without setgid, a file
created by a member whose primary group is something else would carry that other group, and the
next team member might lose access.

```transcript
$ umask 022
$ mkdir project
$ chmod 2770 project
$ stat -c '%A %a %n' project
drwxrws--- 2770 project
```

The `s` in the group execute position is the visible marker of setgid. The directory is now
owner/group read-write-execute, others nothing, and new files inside inherit the group.

:::note "`newgrp` and the primary group"
`newgrp developers` starts a new shell whose primary group is `developers`. Files created in that
shell get the new primary group by default. It is an old tool; modern practice prefers a
group-owned directory with setgid, which shares files without changing anyone's login session.
:::

## A safe shared-directory recipe

For a team directory where everyone in group `developers` can create and edit files, and nobody
outside can enter:

```bash
mkdir project
chgrp developers project
chmod 2770 project
```

Then each member sets a cooperative umask in their shell (`umask 002`) so new files are
group-writable, or the team agrees to run `chmod g+w` after creating files. Setgid handles the
group; the umask handles the write bit. The two work together.

:::exam "Exam tip — umask and ownership"
Questions usually ask *"What is umask?"*, *"Calculate the permissions of a new file and directory
with umask 027"*, *"Differentiate chown and chgrp"*, and *"How do you configure a shared directory
for a group?"*. Show the arithmetic (`666 & ~027 = 640`, `777 & ~027 = 750`) rather than only the
answer. For the shared directory, mention `chgrp developers`, `chmod 2770`, and the role of the
setgid bit in group inheritance.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. With `umask 027`, what are the modes of a new file and a new directory?
2. Does changing the umask alter files that already exist? Explain.
3. Why does an ordinary user usually need root to change a file's owner?
4. What does the leading `2` in `2770` do on a directory?
5. Which command shows all your group names, and which shows only the primary GID?
:::
