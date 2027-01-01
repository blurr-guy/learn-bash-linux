:::why "Auditing is how permissions become a habit instead of a guess"
A single `chmod 777` is easy to type and hard to notice. On a real machine the dangerous files are
the ones nobody looked at: an old backup directory, a world-writable upload folder, a setuid binary
left behind by a package that is no longer used. `find -perm` turns "I hope the permissions are
fine" into a repeatable check. This section collects the audit recipes, the mistakes that produce
the strangest error messages, and the cheat sheet for revision.
:::

## `find -perm`: three different questions

The `-perm` test has three forms, and mixing them up is the classic audit bug:

| Form | Meaning | Example |
|---|---|---|
| `-perm 644` | mode is **exactly** 644 | `find . -type f -perm 644` |
| `-perm -644` | **all** of these bits are set (others may also be set) | `find . -type f -perm -u+w` |
| `-perm /222` | **any** of these bits is set | `find . -type f -perm /222` |

So `-perm -o+w` means "other write is set, regardless of the rest", and `-perm /6000` means "setuid
or setgid is set". `-perm 644` is exact and will miss a `664` file, which is often not what an audit
wants.

```transcript
$ umask 022
$ mkdir -p audit/sub
$ printf 'public\n' > audit/public.txt
$ chmod 666 audit/public.txt
$ printf '#!/bin/sh\n' > audit/tool
$ chmod 4755 audit/tool
$ printf 'private\n' > audit/private.txt
$ chmod 600 audit/private.txt
$ chmod 1777 audit/sub
$ find audit -perm -o+w -printf '%m %p\n' | sort
1777 audit/sub
666 audit/public.txt
$ find audit -perm /6000 -printf '%m %p\n' | sort
4755 audit/tool
```

`-printf` is a GNU find feature; on macOS/BSD use `-exec stat` instead. The portable core is the
`-perm` expression itself, which POSIX defines.

## Audit recipes worth keeping

| Goal | Command |
|---|---|
| world-writable regular files | `find . -type f -perm -o+w` |
| world-writable directories | `find . -type d -perm -o+w` |
| setuid or setgid files | `find . -type f -perm /6000` |
| setuid files only | `find . -type f -perm -4000` |
| sticky directories | `find . -type d -perm -1000` |
| files owned by a user | `find . -user alice` |
| files in a group | `find . -group developers` |
| files with no owner in the user database | `find . -nouser` |
| directories missing execute for owner | `find . -type d ! -perm -u+x` |
| files newer than a reference | `find . -newer reference.txt` |
| apply a fix to matches | `find . -type f -perm -o+w -exec chmod o-w {} +` |

Always print the matches **before** you fix them. `find ... -exec` with `+` batches arguments and
is much faster than `\;`, which runs one command per file. If the list is long, save it:

```bash
find . -type f -perm -o+w -print > world-writable.txt
wc -l world-writable.txt
```

Then review `world-writable.txt` and only afterwards run the repair.

:::warning "Audit the parent directory too"
A file can have a perfect mode and still be unsafe because its directory is world-writable. Check
both: `find . -type d -perm -o+w` finds directories where anyone can create, rename or delete
entries. A world-writable directory without the sticky bit is usually a bigger problem than a
world-writable file.
:::

## Reading a tree quickly

`ls -l` is fine for one directory; for a tree, combine `find` with `stat`:

```bash
find . -maxdepth 2 -exec stat -c '%A %a %U %G %n' {} +
```

`namei -l path` prints the mode of every component of a path, which is exactly what you need when
the final file looks correct but access is denied:

```text
$ namei -l /srv/project/report.txt
f: /srv/project/report.txt
drwxr-xr-x root  root  /
drwxr-xr-x root  root  srv
drwxrws--- devs  devs  project
-rw-r----- devs  devs  report.txt
```

The output above is illustrative (it depends on your machine). The point is the column of modes:
traversal needs `x` on every directory, and the group column shows whether the caller is in the
right group.

## Mistakes that produce confusing errors

| What you typed | What you saw | What to do |
|---|---|---|
| `chmod u+rwx, file` | `chmod: invalid mode: ‘u+rwx,’` | remove the trailing comma |
| `chmod 999 file` | `chmod: invalid mode: ‘999’` | octal digits are 0–7 only |
| `chmod u+x` with no file | `chmod: missing operand after ‘u+x’` | add the path |
| `chmod 644 missing.txt` | `chmod: cannot access 'missing.txt': No such file or directory` | check `pwd` and the spelling |
| `chown alice file` as a normal user | `chown: changing ownership of 'file': Operation not permitted` | only root may give a file away |
| `chmod -R 777 .` | no error, but every file is now executable and world-writable | use separate `find -type d` and `find -type f` rules |
| `find . -perm 644` and missing `664` files | no error, incomplete audit | use `-perm -644` or the exact bits you mean |
| `umask 777` to "open things up" | new files are `000` | umask removes bits; use `022`/`002` |

:::mistake "The recursive chmod that made every README executable"
`chmod -R 755 project` is the most common version of this mistake. It sets execute on data files
because `-R` does not distinguish files from directories. The repair is:

```bash
find project -type d -exec chmod 755 {} +
find project -type f -exec chmod 644 {} +
```

If some files really are programs, add execute back only to those paths. `chmod -R a+rX project`
is a good default when you want directories traversable and files readable without making
everything executable.
:::

:::mistake "`chmod: Operation not permitted` on a file you own"
If you own the file, this usually means the filesystem is mounted read-only, the file has an
immutable attribute (`lsattr file` shows `i`), or you are in a container without the needed
capability. It is not a mode-syntax problem. Check `mount`, `lsattr` and your privileges before
changing the command.
:::

## Cheat sheet

### Modes

| Symbolic | Octal | Use |
|---|---:|---|
| `-rw-------` | `600` | private file |
| `-rw-r--r--` | `644` | ordinary data file |
| `-rwxr-xr-x` | `755` | directory or program for everyone |
| `-rw-rw----` | `660` | group-editable file |
| `drwxrws---` | `2770` | setgid team directory |
| `drwxrwxrwt` | `1777` | sticky shared directory |
| `-rwsr-xr-x` | `4755` | setuid executable (rare, audited) |

### Commands

| Task | Command |
|---|---|
| show mode | `stat -c '%A %a %n' FILE`, `ls -l FILE` |
| set numeric mode | `chmod 640 FILE` |
| add/remove symbolic | `chmod u+x,g-w,o=r FILE` |
| recursive, safely | `chmod -R a+rX DIR` |
| change owner | `chown USER FILE`, `chown USER:GROUP FILE` |
| change group | `chgrp GROUP FILE` |
| show identity | `id`, `id -u`, `id -Gn`, `whoami` |
| show umask | `umask`, `umask -S` |
| set umask | `umask 027` |
| special bits | `chmod 4755 F`, `chmod 2755 F`, `chmod 1777 D` |
| symbolic special bits | `chmod u+s F`, `chmod g+s F`, `chmod o+t D` |
| audit world-writable | `find . -type f -perm -o+w` |
| audit special bits | `find . -type f -perm /6000` |
| path component modes | `namei -l PATH` |
| account fields | `cut -d: -f1,3,4,6,7 /etc/passwd` |
| aging policy | `chage -l USER`, `chage -M 90 -m 1 -W 7 USER` |

### The three-class decision

```text
if effective UID == file owner UID      -> use owner bits
else if effective GID or supplementary group == file group -> use group bits
else                                     -> use other bits
```

First match wins. Root bypasses most checks. Directories need `x` to traverse and `w` to change
entries.

## Checkpoint answers

### Section 01 — Identity and the permission model

1. The **owner (user)** class is checked first. If the effective UID matches the file owner, the
   owner bits decide access and the group/other bits are ignored.
2. `x` on a directory means **traverse**: you may enter it and reach names inside. You can delete a
   file you cannot write because deletion changes the **directory entry**, so it is governed by
   write permission on the directory, not on the file.
3. **No.** You are the owner, so the owner class matches first; `---` gives you no read permission.
   The permissive group/other bits are never consulted for the owner.
4. The **primary group** is recorded in `/etc/passwd` and attached to new files; **supplementary
   groups** are extra memberships from `/etc/group` that grant additional access.
5. `id -u` prints only the numeric UID. Scripts use it to test for root (`[ "$(id -u)" -eq 0 ]`)
   without depending on the username or on parsing a full `id` line.

### Section 02 — Reading modes and chmod

1. `-rw-r-----` is **640**; `750` as a directory is `drwxr-x---`.
2. Nothing changes. `-` removes a permission that is already absent; the mode stays the same.
3. It makes every file and directory world-writable and executable, including data files that
   should never be executable, and it is far broader than most sharing needs. Use separate
   `find -type d`/`find -type f` rules or `chmod -R a+rX`.
4. `chmod +x` assumes `a` but filters the result through the umask; `chmod a+x` grants execute to
   all three classes regardless of the umask.
5. `640` plus other-read gives **644** (`-rw-r--r--`).

### Section 03 — umask and ownership

1. File **640** (`666 & ~027`), directory **750** (`777 & ~027`).
2. **No.** The umask affects only objects created afterwards by that process and its children.
   Existing files must be changed with `chmod`.
3. Giving a file to another user could plant files in that account, evade quotas, or set up a
   later attack. The kernel reserves owner changes for root.
4. It sets **setgid** on the directory: new entries inherit the directory's group, keeping shared
   files in the team's group.
5. `id -Gn` (or `groups`) lists all group names; `id -g` prints only the primary GID.

### Section 04 — Special bits and privilege

1. In the leading octal position, `4` is setuid, `2` is setgid and `1` is the sticky bit. They are
   added to the ordinary three digits, so `4755` is setuid plus `755`.
2. The `s` replaces the owner's `x` and means "setuid is set **and** the owner may execute". A
   capital `S` would mean the setuid bit is set but owner execute is not.
3. On a directory, setgid makes new files and subdirectories inherit the directory's group. It
   keeps a team folder consistently group-owned even when members have different primary groups.
4. The **effective** UID/GID (plus supplementary groups for the group class). Real IDs identify who
   started the process but are not what the file-access check uses.
5. Without the sticky bit, any user who can write the directory could delete or rename anyone
   else's files, because those operations modify directory entries. The sticky bit restricts
   deletion to the entry owner, directory owner or root.

### Section 05 — Accounts and authentication

1. Login name, password placeholder (`x`), UID, primary GID, GECOS/comment, home directory, login
   shell.
2. `/etc/passwd` must be world-readable for name lookups, but a world-readable hash is an offline
   cracking target. `/etc/shadow` restricts hashes and aging data to privileged readers.
3. `chage -M 90` sets the **password's** maximum age to 90 days; `chage -E 2027-01-01` sets an
   **account** expiry date, after which login is refused entirely.
4. `auth` (prove identity), `account` (may this account log in now?), `password` (how may the
   password change and how strong must it be?), `session` (set up and tear down the session).
5. `passwd` changes the password; `chage` changes the aging policy that says when it must change.

### Section 06 — Audits and cheat sheet

1. `find . -type f -perm -o+w` (add `-type d` for directories).
2. `-perm 644` is an exact mode; `-perm -644` requires all three bits to be present but allows
   extra bits; `-perm /222` matches if **any** write bit is set.
3. `find . -type f -perm -4000` for setuid only, or `find . -type f -perm /6000` for setuid or
   setgid.
4. `-exec chmod` lets you target only files or only directories and print the matches first;
   `chmod -R` blindly applies one mode to every entry, usually making data files executable.
5. `namei -l` prints the mode and ownership of every component of a path, so you can see which
   directory is blocking traversal.

## Final drill

Run these in your own scratch directory (never with `sudo`). They create only your own files:

```bash
umask 022
mkdir -p practice/sub
printf 'private\n' > practice/private.txt
printf 'shared\n' > practice/shared.txt
chmod 600 practice/private.txt
chmod 664 practice/shared.txt
chmod 2770 practice/sub
stat -c '%A %a %n' practice practice/private.txt practice/shared.txt practice/sub
find practice -perm -o+w -printf '%m %p\n'
find practice -perm /6000 -printf '%m %p\n'
```

You should see `700` or `755` on `practice` depending on your starting umask, `600` on
`private.txt`, `664` on `shared.txt`, and `2770` on `sub`. The first `find` prints nothing (no
world-writable entries); the second prints nothing unless you deliberately set a special bit.

:::tip "Before you move on"
Explain out loud, without looking: why `chmod 640` is not the same as `chmod g-w`, what `umask 027`
does to a new directory, why `passwd` can update `/etc/shadow`, and which `find -perm` form finds
files with **any** of several bits. If any answer feels shaky, reread that section before starting
the quiz.
:::
