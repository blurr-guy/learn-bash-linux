:::why "Permissions protect files; authentication protects the account"
A file mode is only as strong as the identity attached to the process opening it. If anyone can log
in as `root`, `600` means nothing. UNIX therefore keeps account information in a small set of
plain-text databases and delegates the actual login conversation to PAM. Knowing which file holds
what — and which command safely edits it — is the difference between administering a machine and
breaking it at 2 a.m.
:::

## The account databases

Three files do most of the work. All are plain text, which fits the UNIX habit of readable
configuration, but they have very different access rules.

| File | Holds | Typical access |
|---|---|---|
| `/etc/passwd` | public account metadata: name, UID, GID, home, shell | readable by everyone |
| `/etc/group` | group name, GID and member list | readable by everyone |
| `/etc/shadow` | password hashes and aging data | readable only by root (and the shadow group) |

### `/etc/passwd`: seven colon-separated fields

```text
student:x:1001:1001:Student User:/home/student:/bin/bash
   |    |  |    |        |            |           |
   |    |  |    |        |            |           +-- 7 login shell
   |    |  |    |        |            +-------------- 6 home directory
   |    |  |    |        +--------------------------- 5 GECOS/comment (full name, room, phone)
   |    |  |    +------------------------------------ 4 primary GID
   |    |  +----------------------------------------- 3 UID
   |    +-------------------------------------------- 2 password placeholder, normally x
   +------------------------------------------------- 1 login name
```

The `x` in field 2 is a pointer to `/etc/shadow`; the real hash is not in this world-readable file.
A `*` or `!` in the shadow hash field means the account cannot authenticate with a password (locked
or disabled), which is common for service accounts.

```transcript
$ printf 'root:x:0:0:root:/root:/bin/bash\nstudent:x:1001:1001:Student User:/home/student:/bin/bash\n' > passwd.sample
$ cut -d ':' -f 1,3,4,6,7 passwd.sample
root:0:0:/root:/bin/bash
student:1001:1001:/home/student:/bin/bash
```

This is also a useful audit: `cut -d: -f1,3 /etc/passwd` lists every account and its UID. UID 0
entries other than `root` deserve an explanation. Accounts with `/usr/sbin/nologin` or
`/bin/false` as their shell are usually service accounts that should never log in interactively.

### `/etc/group`: four fields

```text
developers:x:2001:student,priya
    |       |  |       |
    |       |  |       +-- 4 supplementary members (comma-separated)
    |       |  +---------- 3 GID
    |       +------------- 2 password placeholder, normally x
    +--------------------- 1 group name
```

A user's **primary** group comes from `/etc/passwd` field 4; membership listed here is
**supplementary**. `id -Gn` merges both views.

```transcript
$ printf 'root:x:0:\nstudents:x:2001:student,priya\n' > group.sample
$ cut -d ':' -f 1,3,4 group.sample
root:0:
students:2001:student,priya
```

### `/etc/shadow`: hashes and aging

A shadow entry has nine fields:

| # | Field | Meaning |
|---:|---|---|
| 1 | login name | which account |
| 2 | hash | salted password hash, or `!`/`*` when locked |
| 3 | last change | days since 1970-01-01 that the password last changed |
| 4 | min age | days before the user may change it again |
| 5 | max age | days after which the password must be changed |
| 6 | warn | days of warning before expiry |
| 7 | inactive | days after expiry before the account is disabled |
| 8 | expire | absolute account-expiry date, in days since the epoch |
| 9 | reserved | unused |

A safe illustration uses a placeholder instead of a hash:

```text
student:!:19800:1:90:7:14::
```

Read it as: password locked (`!`), last changed on day 19800, minimum age 1 day, maximum age 90
days, warn 7 days before expiry, disable 14 days after expiry, no absolute account expiry. Never
copy a real hash into documentation, a ticket or a chat window: a hash is an offline guessing target.

:::warning "Never edit `/etc/shadow` by hand"
One malformed field can lock out every account, including root. Use `passwd` to change a password,
`chage` to change aging, and `usermod`/`useradd` for account metadata. If you must inspect the file,
read it with `sudo` and redact the hash field in anything you share.
:::

## Changing passwords: `passwd`

`passwd` changes a password. An ordinary user may change their own after proving the old one; root
may change anyone's without the old password.

| Command | Effect |
|---|---|
| `passwd` | change your own password interactively |
| `passwd -S` | show status: set, locked, or no password |
| `passwd -l USER` | lock the password (root) |
| `passwd -u USER` | unlock it (root) |
| `passwd -e USER` | expire it now, forcing a change at next login (root) |
| `passwd USER` | set another user's password (root) |

The command talks to PAM, which applies the site's password-quality rules. That is why a weak
password is rejected with a policy message rather than being written.

## Password aging: `chage`

`chage` ("change age") manages the policy fields in `/etc/shadow`:

| Option | Meaning |
|---|---|
| `chage -l USER` | list the current aging information |
| `chage -m DAYS USER` | minimum days between password changes |
| `chage -M DAYS USER` | maximum days a password may be used |
| `chage -W DAYS USER` | warning period before expiry |
| `chage -I DAYS USER` | inactive period after expiry before disabling |
| `chage -E DATE USER` | absolute account-expiry date (`YYYY-MM-DD` or `-1` for none) |
| `chage -d DATE USER` | date of last password change (or `0` to force a change) |

The exam favourite is:

```bash
chage -M 90 -m 1 -W 7 student
```

That sets a maximum age of 90 days, a minimum age of 1 day and a 7-day warning. It does **not**
change the password; it changes when the password must change. Inspecting another user's aging
needs root, so the output is shown here as an illustration rather than a live transcript:

<!-- verify: skip chage -l for another account requires root; output depends on site policy -->
```transcript
$ chage -l student
Last password change                                    : Dec 01, 2026
Password expires                                        : Mar 01, 2027
Password inactive                                       : Mar 15, 2027
Account expires                                         : never
Minimum number of days between password change          : 1
Maximum number of days between password change          : 90
Number of days of warning before password expires       : 7
```

:::note "Password expiry is not account expiry"
`chage -M` expires the **password**: the user is prompted to choose a new one. `chage -E` expires
the **account**: login is refused entirely. `chage -I` disables the account some days after the
password expires. A help-desk ticket that says "the account expired" can mean any of the three, so
check `chage -l` before changing anything.
:::

## PAM: the pluggable authentication modules

Historically every program that wanted a password (`login`, `su`, `passwd`, `ssh`) had its own
authentication code. Modern UNIX-like systems centralise the conversation in **PAM**. A program
calls the PAM library; PAM reads a service file under `/etc/pam.d/` and runs a stack of modules.

The stack is organised into four management groups:

| Group | Question it answers |
|---|---|
| `auth` | Who are you? Prove it. |
| `account` | Is this account allowed to log in now (expiry, time, access rules)? |
| `password` | How may the password be changed, and what quality is required? |
| `session` | What setup/teardown does the session need (limits, home, logging)? |

A line names the module, a control flag (`required`, `requisite`, `sufficient`, `optional`) and
arguments. The control flag decides whether a failure stops the stack immediately or is remembered
for the final result. Typical modules include `pam_unix.so` (classic password check),
`pam_pwquality.so` (password strength), `pam_faillock.so` (lockout after failures) and
`pam_limits.so` (resource limits).

A simplified login sequence:

1. A service (`login`, `sshd`, `sudo`) asks PAM to authenticate the claimed username.
2. PAM runs the `auth` stack: it reads the shadow entry, hashes the supplied password with the
   stored salt and compares.
3. PAM runs the `account` stack: is the account expired, locked, outside allowed hours, or denied
   by an access rule?
4. PAM runs the `session` stack: set limits, mount a home directory, log the session.
5. The service starts the login shell with the account's UID, GID and supplementary groups.

PAM configuration is powerful and easy to break. On Debian/Ubuntu, prefer the distribution's
`pam-auth-update` tool over hand-editing; on any system, keep a root shell open while testing a
change so you can undo it.

:::story "Why the password file is still called `passwd`"
Early UNIX stored the hashed password directly in `/etc/passwd`, which every program could read.
As offline cracking became practical, the hash moved to `/etc/shadow`, readable only by privileged
code. The old filename stayed, and field 2 became the placeholder `x`. The lesson is a recurring
one in security: a design that was reasonable on a 1970s machine needed a new layer, not a
rewrite of every tool.
:::

## Auditing accounts without root

You do not need root to answer most "who exists?" questions, because `/etc/passwd` and
`/etc/group` are world-readable:

```bash
cut -d: -f1,3 /etc/passwd          # every login name and UID
awk -F: '$3 >= 1000 { print $1, $3, $6, $7 }' /etc/passwd   # ordinary accounts
getent passwd student              # one entry through the NSS databases
getent group developers            # group entry and members
```

`getent` is better than reading the file directly when the system uses LDAP, NIS or another name
service: it asks the same database the login process uses. `cut` and `awk` are enough for the local
files, and both are covered properly in module 07 and module 09.

:::mistake "`passwd: Authentication token manipulation error`"
This usually means the password update could not write `/etc/shadow` — often because the file is
immutable, the filesystem is read-only, or the account is managed by a directory service. It is
not a forgotten password. Check the filesystem and the account source before trying again. Do not
"fix" it by making `/etc/shadow` world-writable.
:::

:::mistake "`chage: Permission denied`"
Only root may inspect or change another user's aging information. `chage -l student` as an
ordinary user fails; `chage -l` with no user may show your own entry on some systems. This is a
privilege boundary, not a syntax error.
:::

:::exam "Exam tip — accounts and authentication"
Questions ask *"What information is stored in `/etc/passwd`?"*, *"Why are hashes in `/etc/shadow`?"*,
*"Which command changes a password and which changes aging?"*, *"Explain password aging"*, and
*"Explain the authentication process from login name to session"*. Name the seven passwd fields,
the `x` placeholder, the shadow protections, `passwd` versus `chage`, and PAM's four management
groups. For the login sequence, use the order: username → authentication → account checks →
session setup → shell.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. List the seven fields of `/etc/passwd` in order.
2. Why is the password hash stored in `/etc/shadow` rather than `/etc/passwd`?
3. What is the difference between `chage -M 90` and `chage -E 2027-01-01`?
4. Name PAM's four management groups and the question each answers.
5. Which command changes a password, and which command changes when it must be changed?
:::
