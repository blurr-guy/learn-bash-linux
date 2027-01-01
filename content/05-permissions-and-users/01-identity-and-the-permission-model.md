:::why "Every file operation is an identity check"
On a shared multiuser server two hundred people can be logged in at once. Nothing stops one
student from reading another student's marks except the kernel, which attaches a numeric identity
to every process and checks that identity against every file it opens. Permissions are not
paperwork around the real work — they are the mechanism that makes a multiuser machine possible.
Once you can read a mode string and know which identity the kernel will compare, `chmod`,
`umask`, `chown` and even `sudo` stop being magic spells.
:::

## Users are numbers with names attached

The kernel does not know the word `student`. It knows numbers:

| Term | Meaning | Example |
|---|---|---|
| **UID** | user identifier: the number attached to a user | `1001` |
| **GID** | group identifier: the number attached to a group | `1001` |
| **Username** | the human-friendly name looked up in `/etc/passwd` | `student` |
| **Group name** | the human-friendly name looked up in `/etc/group` | `students` |

A user has one **primary group** (recorded as the GID in `/etc/passwd`) and any number of
**supplementary groups** (extra memberships that grant additional access). The primary group is
the one attached to new files you create; supplementary groups are additional keys on your
keyring. On Linux, UID `0` is always root. Every other UID is an ordinary user, even if it happens
to be `1000` or `1001` on your machine.

:::note "Names are a convenience; numbers are the truth"
`/etc/passwd` and `/etc/group` translate numbers to names for humans. If a file's numeric owner has
no entry in the user database, `ls -l` shows the number instead of a name. That is why copying a
tar archive between machines can produce files owned by `1001` rather than by `alice`: the number
survived, the name lookup did not.
:::

## What `id` and `whoami` tell you

`whoami` prints your **effective username** — the identity the kernel will use for permission
checks right now. `id` prints the whole picture: real UID, primary GID and every group you belong
to. The exact names and numbers depend on the account, so the following is illustrative:

<!-- verify: skip depends on your account, host and group memberships -->
```transcript
$ whoami
student
$ id
uid=1001(student) gid=1001(student) groups=1001(student),27(sudo),100(users)
$ id -u
1001
$ id -un
student
$ id -g
1001
$ id -Gn
student sudo users
```

Read that output as a sentence: *I am user `student` with UID 1001, my primary group is
`student` with GID 1001, and I am also a member of `sudo` and `users`.* The `-u`, `-g` and `-G`
options print only the numbers; adding `-n` asks for names instead. In scripts, `id -u` is the
portable way to test for root: `[ "$(id -u)" -eq 0 ]`.

## Every file has three permission classes

A file's mode is checked in exactly one of three classes, in this order:

1. **User (owner, `u`)** — if the process's effective UID equals the file's owner UID.
2. **Group (`g`)** — otherwise, if the process's effective GID or any supplementary group equals
   the file's group.
3. **Other (`o`)** — otherwise.

The first matching class wins; the kernel does not combine them. If you own a file with mode
`---rwxrwx`, you get **no** access even though "everyone else" appears to have full access,
because the owner class matched first. This is the single most common misreading of permissions.

Each class carries three bits:

| Bit | Value | On a regular file | On a directory |
|---|---:|---|---|
| `r` | 4 | read the contents | list the names in the directory |
| `w` | 2 | modify the contents | create, delete or rename entries |
| `x` | 1 | execute it as a program | enter the directory and reach names inside it |

The directory meanings surprise people. `r` without `x` lets you list names but not open anything;
`x` without `r` lets you open a known path but not discover names; `w` on a directory lets you
delete a file **even if you cannot write that file**, because deleting is an operation on the
directory entry, not on the file's contents.

:::warning "Directory write permission is powerful"
If you can write a directory, you can remove or rename any entry in it, regardless of the file's
own mode, unless the sticky bit protects it (section 04). That is why `/tmp` is world-writable but
still safe for other users' files.
:::

## The long listing, field by field

`ls -l` packs a lot into one line. Here is a file created for this lesson:

```transcript
$ umask 022
$ printf 'midterm notes\n' > notes.txt
$ chmod 640 notes.txt
$ stat -c '%A %a %n' notes.txt
-rw-r----- 640 notes.txt
```

The first field is the **mode**: one character for the file type, then three triplets.

```text
 -  rwx  r-x  r--
 |   |    |    |
 |   |    |    +-- other: read only
 |   |    +------- group: read and execute
 |   +------------ owner: read, write and execute
 +---------------- file type: - regular, d directory, l symlink
```

The remaining fields of `ls -l` are the hard-link count, owner, group, size, modification time and
name. `stat` gives the same metadata in a script-friendly form: `stat -c '%A'` is the symbolic
mode, `%a` the octal mode, `%U` the owner name, `%G` the group name and `%n` the file name.

:::tip "Ask for one field at a time"
When you are learning, run `stat -c '%A %a %U %G %n' FILE` and read it left to right. Once the
shape is familiar, `ls -l` becomes just as quick. In scripts prefer `stat -c '%a'` over parsing
`ls`, because `ls` output changes with locale and colour settings.
:::

## Where permissions live

The mode, owner UID and group GID are stored in the file's **inode**, not in its name. That is why
two hard links to the same inode always share permissions: they are two names for one object.
Symbolic links are different — the link itself has a mode, but Linux ignores it and uses the
target's permissions when you open the link. Module 03 covered inodes and links; keep the
connection in mind when `chmod` seems to affect "both files".

:::mistake "`ls -l` is not showing you the whole story"
A directory can look like `drwxr-xr-x` and still deny you access to a file inside it if a parent
directory lacks `x`. Traversal requires execute permission on **every** directory along the path,
not just the last one. Use `namei -l path` to print the mode of each component when a
"permission denied" error does not match the final file's mode.
:::

## Processes carry credentials

A running program is a **process**, and every process carries a real UID/GID (who started it) and
an effective UID/GID (what the kernel checks). Normally they are the same. `sudo` and setuid
programs deliberately make the effective ID different — that is the whole point of section 04.
For now, remember that `whoami` reports the effective name, while `id` shows both the real and
effective picture in its full form.

## The least-privilege habit

Security on a multiuser system is mostly a sequence of small decisions:

- Give a file the narrowest mode that still lets its users do their job. A report that only you
  edit does not need `o+w`.
- Put shared work in a group-owned directory with `770` or `2770`, not in your home directory
  with `777`.
- Use `sudo` for one command at a time, not for a root shell that stays open all afternoon.
- Audit before you widen permissions: find out who actually needs access.

:::exam "Exam tip — identity and the three classes"
Short-answer questions in this area usually ask *"What are UID and GID?"*, *"Explain the three
permission classes"*, *"Differentiate file and directory permissions"*, and *"What information does
`ls -l` show?"*. Answer with the order of checking: owner first, then group, then other, first
match wins. Mention that `r`, `w` and `x` mean different things for directories, and that UID 0 is
root. A labelled table earns marks faster than a paragraph.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. Which permission class does the kernel check first, and what happens if it matches?
2. What does `x` mean on a directory, and why can you delete a file you cannot write?
3. A file is owned by you with mode `---rwxrwx`. Can you read it? Why?
4. What is the difference between your primary group and a supplementary group?
5. Which command prints only your numeric UID, and why is that useful in a script?
:::
