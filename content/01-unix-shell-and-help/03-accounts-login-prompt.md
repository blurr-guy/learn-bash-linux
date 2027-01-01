:::why "UNIX is multiuser — identity is a feature, not paperwork"
On a shared multiuser server, two hundred students can be logged in at once. What stops one
student from deleting another student's project? Not politeness: the kernel attaches a numeric
**user identity** to every process and checks it against every file operation. The prompt, `whoami`,
`id`, `$HOME` and the `$` versus `#` symbol are all windows onto that identity. Understanding them
now makes permissions (module 05) feel obvious instead of arbitrary.
:::

## Every account has seven things

Every UNIX user account is built from the same pieces. Here is the list with a concrete example:

| Attribute | Example | What it is |
|---|---|---|
| **Username** | `student` | the human-friendly login name |
| **UID** (user ID) | `1001` | the number the kernel actually uses; `0` is always root |
| **GID** (group ID) | `1001` | the numeric ID of your **primary group** |
| **Primary group** | `student` | the group attached to files you create |
| **Supplementary groups** | `sudo`, `users` | extra groups that grant additional access (e.g. the right to run `sudo`) |
| **Home directory** | `/home/student` | your personal directory; the `~` in your prompt |
| **Login shell** | `/bin/bash` | the program started for you at login |

On Linux the first ordinary account usually gets UID 1000 and each later account counts up, but the
exact number is an installation choice. The only UID with a fixed, universal meaning is **0 =
root**. Never hard-code "UID 1000 means the admin" in a script; test for `0`.

:::note "How `id` output has grown"
Early `id` output showed only `uid=…` and `gid=…`. Modern `id` output also ends with `groups=…`, listing your
primary group and every supplementary group. That list is environment-dependent — on one machine a
student may belong to `sudo`, on another to `docker` or `users` — so never expect it to look
identical everywhere.
:::

## Login, the session, and the prompt

Logging in is a short chain of events. You should be able to recite the order for the exam:

1. **Username.** You type your login name (in a terminal, at a text login prompt; over the network, to an SSH server).
2. **Authentication.** You prove who you are — a password (checked against a salted hash, never against a plain-text file) or an SSH key.
3. **Environment.** The system sets up your session: `HOME` (your home directory), `USER` / `LOGNAME`, `SHELL` (your login shell), `PATH` (where to find commands) and `TERM` (what kind of terminal you are using).
4. **Startup files.** The shell reads its configuration files, for example `/etc/profile` and `~/.bashrc` (module 16).
5. **Shell starts.** Your login shell takes over the terminal and prints the prompt.
6. **Session.** Every command you run is a child of that shell, running under your UID.
7. **Logout.** When you type `exit` (or press `Ctrl+D` at an empty prompt), the shell ends and the session closes.

Here is what it looks like from inside the session:

<!-- verify: skip depends on your account, host, login shell and open terminals -->
```transcript
$ whoami
student
$ id
uid=1001(student) gid=1001(student) groups=1001(student),27(sudo),100(users)
$ hostname
unix-lab
$ echo "$HOME"
/home/student
$ echo "$SHELL"
/bin/bash
$ tty
/dev/pts/2
$ who
student  tty1         2026-12-19 09:00 (:0)
```

Each command answers a different question:

| Command | Question it answers | Notes |
|---|---|---|
| `whoami` | Which username am I? | prints the effective user name, nothing else — handy in scripts |
| `id` | What are my UID, GID and groups? | `id -u` prints just the number; `id -un` just the name; `id -Gn` just your group names |
| `hostname` | Which machine am I on? | the name in your prompt after `@` |
| `echo "$HOME"` | Where is my home directory? | `$HOME` is an environment variable; always quote it |
| `echo "$SHELL"` | Which shell is my login shell? | set at login; if you later type `bash` inside `sh`, this variable still shows the login shell |
| `tty` | Which terminal device is this? | prints `/dev/pts/N` in a terminal window, `/dev/ttyN` on a text console, or `not a tty` when input is redirected |
| `who` | Who else is logged in? | one line per login session; `w` adds what each person is doing |

:::tip "Reading the prompt like a sentence"
In `student@unix-lab:~$`, the shell is telling you: *you are `student`, on machine `unix-lab`, in
your home directory (`~`), and you are an ordinary user (`$`)*. If you `cd` to `/tmp`, the prompt
becomes `student@unix-lab:/tmp$`. If you were root, the last character would be `#`. When you see
`#` in documentation or on a forum, the command is meant for the administrator — slow down before running
it on a real machine.
:::

## Ordinary user versus root

Compare an ordinary user with the superuser (`root`). The difference is not cosmetic:

| | Ordinary user | Root (superuser) |
|---|---|---|
| UID | any non-zero UID (often 1000+) | always `0` |
| Prompt character | `$` | `#` |
| File permissions | checked against owner, group and "other" bits | bypassed — root can read, write or delete almost anything |
| Home directory | `/home/<name>` | `/root` |
| Typical use | everyday work, running programs, editing your own files | system administration: installing software, managing users, changing protected configuration |
| Risk | mistakes are limited to what you can access | one typo (for example in an `rm` command) can destroy the system |

Two rules follow, and both are exam answers and real-world habits:

- **Work as an ordinary user.** Use `sudo` in front of a *single* administrator command when you genuinely need it (module 05 explains how `sudo` works). Never open a root shell "to save typing".
- **Never use `sudo` in this lab.** Every exercise runs all by itself inside a throw-away scratch directory with fake data. Nothing here needs administrator rights, and a script that needs root to pass is a broken script.

## `exit`, `logout`, and `shutdown` are not the same thing

Beginners use these three words interchangeably. The difference matters, and on a shared server
the distinction is serious:

| Command / action | What it ends | Who should use it |
|---|---|---|
| `exit` (or `Ctrl+D`) | **Your shell session** — you are logged out of that terminal; the machine keeps running | anyone, anytime |
| `logout` | Same idea, but only works in a **login shell**; inside a terminal window that is not a login shell it refuses with "not login shell" | anyone, from a login shell |
| `shutdown -h now` | **The whole machine** — the system warns users and halts | the system administrator, on a machine they own |
| `reboot` | The whole machine, then starts it again | the system administrator |

If you are SSH-ed into a shared lab server and you type `shutdown -h now`, you have just pulled the
plug on every other user on that machine — and you almost certainly did not have permission to do
it anyway. If you simply want to leave, type `exit`. (Module 17 covers shutdown, boot and service
management properly, including the `systemctl` commands used on modern Linux.)

The difference between logout and shutdown is the same idea one level up as the difference
between closing your program and unplugging the computer.

:::story "Why `echo $SHELL` can 'lie'"
The shell's `SHELL` variable is set once, at login, by the login program. If your login shell is
`/bin/bash` and you start `zsh` from it, `$SHELL` still says `/bin/bash` — because it records your
*login shell*, not the program currently reading your keys. To ask what is running right now, look
at `ps -p $$ -o comm=` (module 13) or use `echo "$0"` inside a script (module 19).
:::

:::exam "Exam tip — accounts and login"
Frequently asked: *"Differentiate an ordinary user from root"*, *"Explain the login process"*,
*"What do UID and GID identify?"*, and *"Explain the prompt `student@server:~$`"*. Mention UID 0,
the `$`/`#` convention, the login sequence (username → authentication → environment → shell →
prompt), and that `exit` ends a session while `shutdown` stops the system for every user.
:::

:::checkpoint "Check yourself"
1. Which UID is always root, and which prompt symbol warns you that you are root?
2. What are the six steps of a login session?
3. What is the difference between your primary group and your supplementary groups?
4. You are SSH-ed into a shared server. Which command logs you out safely: `exit`, `logout`, `shutdown -h now` or `reboot`?
5. A prompt reads `priya@lab2:/tmp$`. Who are you, what machine are you on, where are you, and are you root?
:::
