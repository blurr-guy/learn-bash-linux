:::why "Three bits explain most privilege-escalation stories"
The nine permission bits decide who may read, write or execute a file. Three extra bits decide
something stranger: whether a program runs with **someone else's identity**, whether a directory
forces its group onto new files, and whether users may delete each other's files in a shared
directory. These are the bits behind `passwd`, shared project folders and `/tmp` — and behind many
real security incidents when they are set on the wrong file.
:::

## The fourth octal digit

The mode has a fourth group of bits, written before the usual three digits:

| Bit | Octal | Name | On a regular file | On a directory |
|---|---:|---|---|---|
| setuid | `4000` | SUID | run with the file owner's effective UID | ignored on Linux |
| setgid | `2000` | SGID | run with the file group's effective GID | new entries inherit the directory's group |
| sticky | `1000` | sticky | historically "keep in memory"; now ignored | only the entry owner, directory owner or root may delete/rename |

So `4755` is setuid plus `755`, `2755` is setgid plus `755`, and `1777` is sticky plus `777`. The
leading digit is not a separate "level"; it is three more bits in the same number.

In symbolic listings the special bits replace the `x` position they sit in:

| Octal | Symbolic | Where the marker appears |
|---:|---|---|
| `4755` | `-rwsr-xr-x` | owner execute becomes `s` |
| `4644` | `-rwSr--r--` | owner execute is absent, so setuid shows as capital `S` |
| `2755` | `-rwxr-sr-x` | group execute becomes `s` |
| `2644` | `-rw-r-Sr--` | group execute absent, so setgid shows as capital `S` |
| `1777` | `drwxrwxrwt` | other execute becomes `t` |
| `1666` | `drw-rw-rwT` | other execute absent, so sticky shows as capital `T` |

The lowercase letter means "special bit set **and** the corresponding execute bit is set". The
capital letter means "special bit set, execute bit missing". A capital `S` on a program is usually
a bug: the program cannot be executed by that class anyway, so the setuid/setgid bit does nothing
useful.

## Setting the bits

Both notations work:

```bash
chmod 4755 helper          # numeric: setuid + rwxr-xr-x
chmod u+s helper           # symbolic: add setuid
chmod 2755 helper          # setgid + rwxr-xr-x
chmod g+s helper           # symbolic: add setgid
chmod 1777 shared          # sticky + rwxrwxrwx
chmod o+t shared           # symbolic: add sticky
chmod u-s,g-s helper       # remove both special bits
```

```transcript
$ umask 022
$ printf '#!/bin/sh\necho helper\n' > helper
$ chmod 4755 helper
$ stat -c '%A %a' helper
-rwsr-xr-x 4755
$ chmod u-s helper
$ stat -c '%A %a' helper
-rwxr-xr-x 755
$ chmod g+s helper
$ stat -c '%A %a' helper
-rwxr-sr-x 2755
$ mkdir shared
$ chmod 1777 shared
$ stat -c '%A %a' shared
drwxrwxrwt 1777
```

## Setuid: running as the file's owner

When you execute a setuid program, the kernel sets the process's **effective UID** to the file
owner's UID for the duration of the program. The classic example is `/usr/bin/passwd`: an ordinary
user must be able to update `/etc/shadow`, which is not writable by ordinary users. `passwd` is
owned by root and marked setuid, so it runs with effective UID 0, performs the one privileged
update it needs, and exits. The user never gets a root shell.

That is also the danger. A setuid-root program that trusts its input, its environment, its
configuration file or a helper it launches can be tricked into doing something else as root. The
defensive rules are:

- Keep setuid programs few, small and well audited.
- Never set setuid on a script. Linux ignores the setuid bit on interpreted scripts for exactly
  this reason; the interpreter would run with the script author's privileges, which is a recipe
  for disaster. Use a compiled helper with a narrow job, or a `sudo` rule.
- Clear the bit when it is not needed: `chmod u-s file`.
- Remember that editing a file often replaces it, and the replacement loses setuid/setgid. That is
  a feature for safety and a surprise during deployment.

:::warning "Setuid is not a shortcut for 'make it work'"
If a program fails because it cannot read a file, the fix is to give it the access it needs
(group ownership, a narrower path, a service account), not to run the whole program as root.
`chmod 4755` on a shell script is both ineffective on Linux and a red flag in a security review.
:::

## Setgid: group identity and group inheritance

On an **executable**, setgid makes the process run with the file group's effective GID. On a
**directory**, it does something more useful day to day: new files and subdirectories inherit the
directory's group instead of the creator's primary group. That is how a team folder keeps every
file in the `developers` group even when members have different primary groups.

```bash
mkdir project
chgrp developers project
chmod 2770 project
```

Now every member of `developers` can create files in `project`, and those files are group-owned by
`developers`. Combine this with `umask 002` (or a default ACL) so the files are also group-writable;
setgid fixes the group, not the write bit.

## Sticky bit: shared writable directories

A directory with `1777` lets everyone create files, but only the file's owner (or the directory's
owner, or root) may delete or rename an existing entry. `/tmp` is the standard example. Without the
sticky bit, any user who can write the directory could delete anyone else's file, because deletion
is a write operation on the directory entry.

```bash
mkdir dropbox
chmod 1777 dropbox
```

Use the sticky bit on shared drop boxes. Do not use it as a substitute for correct group
ownership: it protects against deletion, not against reading or writing the files themselves.

## Real versus effective IDs

Every process has four credentials that matter here:

| Credential | Meaning |
|---|---|
| **real UID/GID** | who started the process; used for accounting and signals |
| **effective UID/GID** | what the kernel checks for file access |
| **saved set-user-ID** | lets a program drop and later regain its privileged effective ID |
| **supplementary groups** | extra group memberships used in the group class check |

Normally real and effective IDs are equal. `sudo` and setuid programs make them differ. `id`
reports the effective identity by default; GNU `id -r` asks for the real ID, and `id -e` for the
effective one. Inside a program, `getuid()` returns the real UID and `geteuid()` the effective UID
(module 38 covers the C calls).

<!-- verify: skip depends on your account and the processes running on your machine -->
```transcript
$ id -un
student
$ id -rn
student
$ id -u
1001
$ id -ru
1001
```

When the two differ, the process is running with borrowed privilege. That is exactly what `sudo`
does for one command: it authenticates you, checks the policy, then executes the command with
effective UID 0 while your real UID remains yours.

## sudo and least privilege

`sudo` ("substitute user do") runs a command as another identity, root by default, according to a
policy in `/etc/sudoers` and `/etc/sudoers.d/`. Important properties:

- It authenticates **you**, not the target account.
- It authorizes a **specific command** (or command pattern), not blanket root access, when the
  policy is written well.
- It logs the request, usually to the system log.
- It can run a command as another ordinary user with `sudo -u alice command`.

Useful commands:

```bash
sudo -l                 # what may I run through sudo?
sudo -v                 # refresh the timestamp without running anything
sudo -u alice whoami    # run one command as alice
sudo -k                 # forget the cached credential
```

Edit policy with `visudo` (or `visudo -f /etc/sudoers.d/NAME`), never with a plain editor: `visudo`
checks syntax before saving, and a broken sudoers file can lock everyone out of administration.
A least-privilege rule grants one job, for example restarting one service, instead of `ALL=(ALL)
NOPASSWD: ALL`.

:::note "Root is not a magic permission bit"
Root's power comes from the kernel's rule that UID 0 bypasses most permission checks. It still
cannot read a file on an unmounted disk or override an immutable attribute without the right
capability, and it can still be stopped by SELinux or AppArmor. "Root can do anything" is a useful
first approximation, not a complete security model.
:::

:::mistake "`chmod 4755 script.sh` does not make a script setuid"
On Linux the kernel ignores setuid on scripts interpreted by a shebang. `ls -l` will happily show
the `s`, but the script still runs as you. If you need elevated behaviour, write a small compiled
program, use `sudo` with a narrow rule, or move the privileged operation into a service. Do not
"fix" it by making the script world-writable.
:::

:::mistake "`Operation not permitted` when changing an owner"
`chown alice file` as an ordinary user fails with `chown: changing ownership of 'file': Operation
not permitted`. Only root may give a file away. Changing the **group** to one you belong to is
allowed on Linux; changing it to an unrelated group is not. Use `sudo` only if you genuinely
administer the machine, and never in this lab.
:::

:::exam "Exam tip — special bits and privilege"
Expect *"Explain setuid, setgid and the sticky bit with one use of each"*, *"Differentiate real and
effective UID"*, *"How does sudo provide controlled administrative access?"*, and *"Why is setuid a
security risk?"*. Answer with the mechanism (effective ID changes), the legitimate use (`passwd`,
shared project directory, `/tmp`), and the risk (a bug in a privileged program becomes a root
bug). Mention that the leading octal digit is `4` for setuid, `2` for setgid and `1` for the
sticky bit, and that the same bits are set symbolically with `u+s`, `g+s` and `o+t`.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. What do the octal digits `4`, `2` and `1` mean in the leading position of a mode?
2. Why does `-rwsr-xr-x` have an `s` where an `x` usually sits?
3. What does setgid do on a directory, and why is that useful for a team folder?
4. Which identity does the kernel use for file-access checks: real or effective UID?
5. Why is the sticky bit needed on a world-writable directory such as `/tmp`?
:::
