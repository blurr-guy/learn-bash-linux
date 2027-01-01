:::why "Knowing the traps in advance saves an hour of confusion"
Almost every "the terminal is broken" moment in the first week is one of a handful of mistakes:
a capital letter, a missing quote, a space where there should not be one, or a command aimed at the
wrong thing. Read this list once now; when something goes wrong later, come back and scan it again.
The cheat sheet and checkpoint answers at the end are designed for revision before an exam.
:::

## Ten mistakes that catch everyone

| # | What people type | What happens | What to do instead |
|---:|---|---|---|
| 1 | `LS` or `Date` | `LS: command not found` — command names are case-sensitive | Type commands in lowercase: `ls`, `date` |
| 2 | `ls - l` (space after the dash) | `ls` looks for files named `-` and `l` | Remove the space: `ls -l` |
| 3 | `ls- l` | `ls-: command not found` | Keep the command name and its options joined by a space, not a dash: `ls -l` |
| 4 | `date +%A %B` | `date: extra operand '%B'` — the shell split the format at the space | Quote the format: `date '+%A %B'` |
| 5 | Typing the prompt `$ ls` | The shell tries to expand `$` as a variable | Type only the part after the prompt: `ls` |
| 6 | `echo $HOME` in a path like `ls $HOME/My Folder` | The unquoted variable is split at the space, so `ls` receives two arguments | Quote the expansion: `ls "$HOME/My Folder"` |
| 7 | `cat photo.jpg` or `cat /bin/ls` | A wall of strange characters; the terminal may beep or lose its colours | Use `file NAME` to identify it and `less NAME` for text; `clear` or `reset` repairs the screen |
| 8 | `shutdown -h now` to leave a server | You just tried to power off a machine used by everyone | `exit` (or `Ctrl+D`) ends only your session |
| 9 | `which cd` returning nothing, so assuming `cd` is broken | `which` only searches `PATH` for external programs; `cd` is a builtin | Use `type cd` or `command -v cd` |
| 10 | `man passwd` when you need the file format | It opens section 1 (the password-changing command) | Ask for the right section: `man 5 passwd` |

:::mistake "Three more that are easy to miss"
- **Assuming `id` shows only UID and GID.** Modern `id` also lists `groups=…`; your groups depend on the machine, so never compare the full line to a fixed string.
- **Assuming `uname -a` looks the same everywhere.** Kernel version, host name, build string and architecture are all machine-dependent. Learn what each field means rather than memorising one output.
- **Thinking `wc -l` counts visible lines.** It counts newline characters. A file whose final line has no trailing newline reports one fewer line than a text editor shows.
- **Using `--help` on a builtin.** `cd --help` does not show Bash's help; use `help cd` (or `help -d cd` for the one-line summary).
- **Confusing `date`'s `%m`/`%M` and `%d`/`%D`.** `%m` is month, `%M` is minute; `%d` is day of month, `%D` is the date in US `MM/DD/YY` form. Case matters inside format strings too.
:::

## Cheat sheet

### 1. Command-line grammar

```text
command [options] [arguments]
```

| Piece | Example | Meaning |
|---|---|---|
| command | `ls` | the program or builtin to run |
| short option | `-l`, `-a`, `-h` | one-letter behaviour switch; `-la` = `-l -a` |
| long option | `--all`, `--help`, `--version` | word-length behaviour switch |
| argument | `/home`, `hello.txt` | the thing the command acts on |
| end of options | `--` | everything after it is treated as a file name, even if it starts with `-` |

| Command type | Examples | Found by | Ask about it with |
|---|---|---|---|
| builtin | `cd`, `pwd`, `echo`, `printf`, `type`, `help`, `exit` | inside the shell | `type -t cd` → `builtin`; `help cd` |
| keyword | `if`, `for`, `while`, `case` | shell grammar | `type -t if` → `keyword` |
| external file | `ls`, `date`, `man`, `cat`, `grep` | searching `PATH` | `type -t ls` → `file`; `man ls`; `ls --help` |

### 2. Identity, session and machine

| Question | Command | Typical output |
|---|---|---|
| username | `whoami`, `id -un` | `student` |
| numeric user ID | `id -u` | `1001` |
| full identity | `id` | `uid=1001(student) gid=1001(student) groups=1001(student),27(sudo)` |
| group names only | `id -Gn` | `student sudo users` |
| machine name | `hostname`, `uname -n` | `unix-lab` |
| kernel name | `uname -s` | `Linux` (or `Darwin` on macOS) |
| kernel release | `uname -r` | `6.8.0-lab-generic` |
| hardware architecture | `uname -m` | `x86_64` |
| everything | `uname -a` | kernel name, host, release, build, architecture, OS |
| who is logged in | `who`, `w` | one line per login session |
| terminal device | `tty` | `/dev/pts/2` |
| time since boot and load | `uptime` | time, up duration, users, load averages |
| home directory | `echo "$HOME"` | `/home/student` |
| login shell | `echo "$SHELL"` | `/bin/bash` |
| leave the session | `exit` or `Ctrl+D` | closes only your shell |
| leave a login shell | `logout` | same idea; refuses in non-login shells |

### 3. Dates and calendars

| Goal | Command | Result for 2026-12-19 (UTC) |
|---|---|---|
| ISO date | `date -u -d '2026-12-19' '+%F'` | `2026-12-19` |
| day-month-year | `date -u -d '2026-12-19' '+%d-%m-%Y'` | `19-12-2026` |
| full weekday | `date -u -d '2026-12-19' '+%A'` | `Saturday` |
| long friendly date | `date -u -d '2026-12-19' '+%A, %d %B %Y'` | `Saturday, 19 December 2026` |
| day of year | `date -u -d '2026-12-19' '+%j'` | `353` |
| Unix epoch seconds | `date -u -d '2026-12-19 00:00:00 UTC' '+%s'` | `1797638400` |
| ISO week | `date -u -d '2026-12-19' '+%G-W%V'` | `2026-W51` |
| date arithmetic | `date -u -d '2026-12-19 +100 days' '+%F'` | `2027-03-29` |
| calendar, month | `cal 9 2026` | September 2026 block |
| calendar, year | `cal 2027` | twelve months |

Frequently used format codes: `%Y` year, `%m` month, `%d` day, `%H` hour (00–23), `%M` minute,
`%S` second, `%A`/`%a` weekday (full/short), `%B`/`%b` month name (full/short), `%F` ISO date,
`%T` time `%H:%M:%S`, `%j` day of year, `%s` epoch seconds, `%G`/`%V` ISO year/week, `%Z` zone.

### 4. Getting help

| Need | Command |
|---|---|
| what is this name? | `type name`, `type -t name`, `command -v name` |
| quick option list (GNU tools) | `name --help` |
| which implementation? | `name --version` |
| help for a builtin | `help name`, `help -d name` |
| full manual for a command | `man name`, `man 1 name` |
| manual for a config file | `man 5 passwd`, `man 5 hosts` |
| one-line summary | `whatis name`, `man -f name` |
| search summaries by keyword | `apropos keyword`, `man -k keyword` |
| inside `man`: search | `/word` then `Enter`; `n` / `N` for next / previous match |
| inside `man`: quit | `q` |
| inside `man`: scroll | `Space` (down a screen), `b` (back), `g` / `G` (top / bottom) |

Man page sections to remember: **1** user commands, **2** system calls, **3** C library functions,
**5** file formats, **7** conventions and standards, **8** administration commands.

### 5. First commands for files and text

| Command | Purpose | Example |
|---|---|---|
| `pwd` | print working directory | `pwd` |
| `cd` | change directory; no argument goes home | `cd /tmp` |
| `clear` | clear the screen (`Ctrl+L` does the same) | `clear` |
| `echo` | print arguments separated by single spaces | `echo "Hello, World!"` |
| `ls` | list directory contents | `ls -la`, `ls -lh /home` |
| `cat` | print text files one after another | `cat hello.txt` |
| `wc` | count lines, words and bytes | `wc -l hello.txt` |
| `file` | identify what kind of data a file holds | `file /bin/ls` |
| `less` | page through a text file safely (`q` quits) | `less /etc/passwd` |

### 6. Quoting at a glance

| Form | Variables like `$USER` expand? | Spaces preserved? | Typical use |
|---|---|---|---|
| no quotes | yes | no — split into separate arguments | simple single words, options |
| `'single quotes'` | no — everything is literal | yes | fixed text containing `$`, `*`, `\` |
| `"double quotes"` | yes | yes | text containing variables or `$(...)` |
| `$( command )` | runs `command` and substitutes its output | yes (inside double quotes) | `echo "Today is $(date '+%A')"` |

## Checkpoint answers

### Section 01 — Why UNIX?

1. The **kernel** is the core program that manages hardware, memory, processes and files; the **shell** is an ordinary program that reads your commands, expands them and asks the kernel to run programs.
2. **Ken Thompson and Dennis Ritchie at Bell Labs in 1969**; it was rewritten in **C** in 1972–1973, which made UNIX easy to **port** to different hardware.
3. Any four of: multiuser, multitasking, portability, hierarchical file system, everything is a file, plain-text configuration, small composable tools, security and permissions, command-line interface, case sensitivity.
4. Applications/utilities, the shell, and the kernel (with hardware underneath). In short: **you → shell → kernel → hardware**.
5. **False.** Linux is a kernel and UNIX-like operating system; it is not UNIX-certified. macOS is the UNIX-certified system among the two.

### Section 02 — Anatomy of a command

1. Command **`ls`**; options **`-l` and `-h`**; argument **`/var/log`**.
2. **`ls -la /home`**.
3. Because a child program runs in its own process and **cannot change its parent shell's** current directory; only a builtin running inside the shell can do that.
4. `type -t grep` prints **`file`**; `type -t pwd` prints **`builtin`**.
5. In `echo "a    b"` the quotes make the whole string **one argument**, spaces included, so `echo` prints it unchanged. Without quotes the shell splits the line on spaces into two arguments, `a` and `b`, and `echo` joins arguments with a single space.

### Section 03 — Accounts, login, prompt

1. UID **0** is always root; the **`#`** prompt character warns you that you are root.
2. Username → authentication → environment set up (`HOME`, `USER`, `SHELL`, `PATH`, `TERM`) → startup files read → shell starts and prints the prompt → session runs commands (until `exit`/`logout` ends it).
3. The **primary group** is the one attached to files you create and recorded as your GID; **supplementary groups** are extra memberships that grant additional access (for example the right to use `sudo`).
4. **`exit`** (or `Ctrl+D`). `shutdown` and `reboot` would affect the whole server and every other user.
5. You are **`priya`**, on machine **`lab2`**, currently in **`/tmp`**, and you are **not root** (the `$` prompt character marks an ordinary user).

### Section 04 — Finding help

1. For `/etc/passwd` read **section 5** (`man 5 passwd`); for the `ls` command read **section 1** (`man 1 ls`).
2. "Run `date`, optionally with any number of options and optionally with a `+FORMAT` argument."
3. `type -t pwd` prints **`builtin`**. `which cd` prints **nothing**, because `which` only searches `PATH` for external files and `cd` is a shell builtin, not a file on `PATH`.
4. **`q`** quits; **`/word` then Enter** searches inside the page.
5. **`apropos`** (or equivalently `man -k`) searches manual page summaries; for example `apropos calendar`.

### Section 05 — First commands

1. **`-u`** selects UTC; **`-d 'TEXT'`** describes a fixed date instead of "now".
2. It prints **`Saturday`**, and that date falls in ISO week **2026-W51** (`date -u -d '2026-12-19' '+%G-W%V'`).
3. `uname -a` adds the host name, kernel release, build/version details, hardware architecture and operating system name; `uname -s` prints only the kernel name (`Linux` or `Darwin`).
4. **`-l`** counts lines. It counts **newline characters**, so a file whose last line has no trailing newline reports one line fewer than you see on screen.
5. Unquoted `echo $HOME` is subject to word splitting and pathname expansion; quoted `echo "$HOME"` keeps the value as one argument, spaces and all. Prefer double quotes around every variable expansion.
6. **`tty`**. (It prints `not a tty` when your input is not a terminal, for example in a pipeline or a script.)

## Where to go next

You now know what UNIX is, what each part of a command line means, how to read your prompt and
identity, how to find help for any command, and how to run the first day-one commands with their
outputs formatted predictably.

**Practice time.** Go back to the module overview and work through the two practice steps:

1. **Quiz** — ten questions with instant explanations. Aim for at least 8/10 before moving on.
2. **Exercises** — seven hands-on tasks in `workspace/01-unix-shell-and-help/`. Edit your
   `answer.sh`, run `./check 01-unix-shell-and-help/exNN` from the lab folder, and read every
   `[FAIL]` line: it tells you exactly what was expected. A reference solution is available in
   the browser if you are truly stuck, but try the three hints first.

:::tip "Before you close the terminal"
Run this five-command self-test to prove the module stuck. You should be able to explain every
line before pressing Enter:

```bash
whoami
echo "I am $(id -un) on $(hostname) running $(uname -s)"
date -u -d '2026-12-19' '+%A, %d %B %Y (day %j, week %G-W%V)'
type -t cd && type -t ls
apropos "copy files"
```

Then open **Module 02 · The Filesystem and Paths** to learn where everything lives in the
directory tree.
:::
