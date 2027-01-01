:::why "Before you can move files around, you need to know where and who you are"
The first commands a UNIX user learns are the ones that answer simple questions: *Who am I? Which
machine is this? Where am I standing in the file tree? What time is it there? What is in this
file?* They are read-only and safe to run anywhere, they appear constantly in lessons, exams and
real terminal sessions, and several of them (`date`, `echo`, `uname`, `id`) become building blocks
inside the scripts you will write later. Run them once by hand now so that when they show up inside
`$(...)` in module 20 they already feel familiar.
:::

## Orientation: where am I?

| Command | What it does | Example output |
|---|---|---|
| `pwd` | **p**rint **w**orking **d**irectory — the absolute path of where you are | `/home/student` |
| `cd DIR` | **c**hange **d**irectory — move elsewhere (module 02 explains paths) | `cd /tmp` → prompt shows `/tmp` |
| `tty` | prints the terminal device attached to your input | `/dev/pts/2` |
| `clear` | clears the terminal screen (output scrollback is not erased) | — |

`cd` with no argument takes you back to your home directory (`~`), and the prompt's directory part
changes as you move. The modern equivalent of `clear` is `Ctrl+L`, which also works inside many
other terminal programs. If the terminal is ever garbled by binary output, `clear` (or sometimes
`reset`) puts it right — see the `cat` warning below.

## Identity: who am I?

| Command | What it prints | Example |
|---|---|---|
| `whoami` | your effective username, nothing else | `student` |
| `id` | UID, GID and every group you belong to | `uid=1001(student) gid=1001(student) groups=1001(student),27(sudo)` |
| `id -u` | just the numeric UID — ideal for scripts | `1001` |
| `id -un` | just the username — same as `whoami` | `student` |
| `id -Gn` | just your group names | `student sudo users` |
| `who` | every user currently logged in, with terminal and login time | `student  tty1  2026-12-19 09:00 (:0)` |

`whoami` answers "what name does the system attach to what I do?" and `id` answers the same
question with the numbers and groups the kernel cares about. In a script that must refuse to run
as root, you will write `[ "$(id -u)" -eq 0 ]` — compare that with `whoami`, which only gives a
name a user can change.

## The machine: hostname, uname, uptime

| Command | What it tells you |
|---|---|
| `hostname` | this computer's network name |
| `uname -s` | the kernel **s**ystem name (`Linux`, or `Darwin` on macOS) |
| `uname -n` | the network host name (same as `hostname`) |
| `uname -r` | the kernel **r**elease / version number |
| `uname -m` | the **m**achine hardware architecture (`x86_64`, `aarch64`, `arm64`…) |
| `uname -a` | **a**ll of the above in one line |
| `uptime` | current time, how long the machine has been up, logged-in users, and load averages |

```transcript
$ uname -s
Linux
```

On most servers `uname -a` looks like this — every field is machine-dependent, so treat it as an
example, not a constant:

<!-- verify: skip machine-dependent values: host, kernel version, architecture and uptime -->
```transcript
$ hostname
unix-lab
$ uname -m
x86_64
$ uname -r
6.8.0-lab-generic
$ uname -a
Linux unix-lab 6.8.0-lab-generic #1 SMP PREEMPT_DYNAMIC x86_64 GNU/Linux
$ uptime
 09:30:00 up 3 days,  4:12,  1 user,  load average: 0.42, 0.38, 0.31
```

The three numbers at the end of `uptime` are the **load average** over the last 1, 5 and 15
minutes: roughly, how many processes are waiting for a CPU. On an idle laptop they are near zero;
on a busy server they climb. Module 15 returns to system monitoring with `df`, `du` and `free`.

## `date`: the clock, formatted your way

With no arguments, `date` prints the current local date and time, for example
`Sat Dec 19 09:30:00 UTC 2026`. That format is hard to sort and impossible to put in a filename, so
`date` accepts a **format string** beginning with `+`. Inside it, a `%` followed by a letter is a
placeholder:

| Code | Meaning | Example for 2026-12-19 09:30:05 UTC |
|---|---|---|
| `%Y` | four-digit year | `2026` |
| `%m` | month, 01–12 | `12` |
| `%d` | day of month, 01–31 | `19` |
| `%A` / `%a` | full / short weekday name | `Saturday` / `Sat` |
| `%B` / `%b` | full / short month name | `December` / `Dec` |
| `%F` | ISO date, `%Y-%m-%d` | `2026-12-19` |
| `%T` | 24-hour time, `%H:%M:%S` | `09:30:05` |
| `%j` | day of the year, 001–366 | `353` |
| `%s` | seconds since the UNIX epoch (1970-01-01 00:00:00 UTC) | `1797672605` |
| `%G` / `%V` | ISO week-numbering year / ISO week number | `2026` / `W51` |
| `%Z` | time-zone name | `UTC` |

Two options let you ask about a *particular* moment instead of "now":

- **`-u`** — work in **UTC** (Coordinated Universal Time) instead of your local time zone. Experiments and data files should use UTC so the output does not depend on the reader's clock.
- **`-d 'TEXT'`** — **describe** a date: an absolute date like `'2026-12-19'`, a time like `'2026-12-19 00:00:00 UTC'`, or an expression like `'2026-12-19 +100 days'`.

Putting them together makes date examples reproducible — and lets a transcript in a lesson like
this one show real output:

```transcript
$ date -u -d '2026-12-19' '+%d-%m-%Y'
19-12-2026
$ date -u -d '2026-12-19' '+%A, %d %B %Y'
Saturday, 19 December 2026
$ date -u -d '2026-12-19' '+%j'
353
$ date -u -d '2026-12-19 00:00:00 UTC' '+%s'
1797638400
$ date -u -d '2026-12-19' '+%G-W%V'
2026-W51
$ date -u -d '2026-12-19 +100 days' '+%F'
2027-03-29
```

:::warning "Quote any format string that contains spaces"
Without quotes, the shell splits the format into separate arguments: `date +%A %B` asks `date` to
format `+%A` and then treats `%B` as a date to set — producing an error such as
`date: extra operand '%B'`. Write `date '+%A %B'` (or `date -u -d '2026-12-19' '+%A %B'`). Even a
single-word format is safer quoted: `date '+%d-%m-%Y'`.
:::

:::gnu "GNU vs BSD — `date -d` is a GNU extension"
`-d` (describe) and `-u` with expressions work in GNU `date` on Linux and WSL. macOS ships BSD
`date`, where `-d` means something else; the BSD spelling is
`date -u -j -f '%Y-%m-%d' '2026-12-19' '+%A'`. To use the GNU form on macOS, install GNU coreutils
(`brew install coreutils`) and put its `gnubin` directory on your `PATH` — or use `gdate`. All
exercises in this lab that use `date -d` assume GNU `date`; the checker runs on Linux. When you
need a date in a portable script (module 31), this is one of the differences to handle.
:::

## `cal`: a month at a glance

`cal` prints a calendar. With no arguments it shows the current month; with arguments it shows a
month and year, or a whole year:

```bash
cal            # this month
cal 9 2026     # September 2026
cal 2027       # all of 2027
```

The output for `cal 9 2026` is a tidy block (days run Sunday to Saturday):

<!-- verify: skip cal is an optional package and not installed on every system; output shown is standard GNU cal -->
```transcript
$ cal 9 2026
   September 2026
Su Mo Tu We Th Fr Sa
       1  2  3  4  5
 6  7  8  9 10 11 12
13 14 15 16 17 18 19
20 21 22 23 24 25 26
27 28 29 30
```

:::note "`cal: command not found`?"
On some minimal Linux installs (including the machine this lab was built on) `cal` lives in an
optional package. Install it with `sudo apt install ncal` or `sudo apt install bsdmainutils` on
Debian/Ubuntu (it is part of `util-linux` on Fedora/Arch and ships with macOS). The lab's
exercises never require `cal`, and `./setup-check.sh` lists it as optional. The command is still
worth knowing, so learn what it does and how its arguments work.
:::

## `echo`: make the shell say something

`echo` prints its arguments on one line, separated by single spaces, followed by a newline:

```transcript
$ echo "Hello, World!"
Hello, World!
$ echo "Today is $(date -u -d '2026-12-19' +%A)"
Today is Saturday
```

Three ideas are packed into that second line:

- **`"..."`** keeps `Today is …` together as a single argument to `echo`. Without quotes, `echo Today is Saturday` happens to look the same, but any run of two or more spaces would collapse, and wildcard characters would be expanded by the shell.
- **`$( ... )`** is **command substitution**: the shell runs the command inside, captures its output, and substitutes it into the line before running `echo`. That is how `date`'s answer became part of the sentence. Command substitution is used constantly in scripts (module 20).
- **`$NAME`** expands a variable — `$USER`, `$HOME`, `$SHELL` (section 03). Put it in double quotes: `echo "$HOME"`, as you will see in almost every modern script.

`echo -n "text"` suppresses the trailing newline, and `echo -e "a\nb"` (in Bash) interprets backslash escapes. Both are non-portable habits — different shells and flavours of `echo` disagree about them. When you need reliable formatting later, use `printf` (module 28).

## Seeing what is in front of you: `ls`, `cat`, `wc`

These three commands get full modules of their own (02, 03 and 07). Here is the minimum you need on
day one. To have something to look at, the next transcript first writes a small text file. `printf`
writes formatted text and `>` sends that text into a file instead of the screen — neither is
explained until module 06/28, so for now just notice what the files contain:

```transcript
$ printf 'Hello, World!\nUnix is powerful.\nBash is fun.\n' > hello.txt
$ cat hello.txt
Hello, World!
Unix is powerful.
Bash is fun.
$ ls
hello.txt
$ ls -a
.
..
hello.txt
$ wc -l hello.txt
3 hello.txt
$ wc -w hello.txt
8 hello.txt
$ wc -c hello.txt
45 hello.txt
```

| Command | Full name | What it does |
|---|---|---|
| `ls` | list | lists directory contents (default: the current directory) |
| `ls -a` | all | includes names starting with a dot (hidden files), plus `.` and `..`. On a wide terminal `ls` may arrange names in columns (`.  ..  hello.txt`); when its output is captured it prints one name per line, as above |
| `ls -l` | long | one line per entry with permissions, owner, group, size, date and name |
| `ls -h` | human-readable | with `-l`, prints sizes like `4.0K` instead of `4096` |
| `ls -lah` | — | long listing, all files, human sizes — a favourite everyday alias (`ll`) |
| `cat FILE` | concatenate | writes the file's contents to the screen; with several files, one after another |
| `wc FILE` | word count | counts **l**ines (`-l`), **w**ords (`-w`) and bytes (`-c`, or characters with `-m`) |

With no options, `wc hello.txt` prints all three counts on one line — ` 3  8 45 hello.txt` (spacing
may be padded slightly differently on BSD/macOS). `wc -l` counts **newline characters**, so a file
whose last line lacks a final newline reports one line fewer than the screen shows; that quirk
matters when you process data files in module 07.

:::mistake "Do not `cat` binary files"
`cat` dumps raw bytes to your terminal. Point it at a compiled program, an archive or a picture
and you will get a wall of weird characters, a beep or two, and possibly a terminal whose colours
and cursor are scrambled (`clear` or `reset` fixes it). Use `file NAME` to see what a file is
(module 03), `less NAME` to page through text safely, and `cat` only for text you actually want to
read.
:::

## Command summary

| Question | Command(s) |
|---|---|
| Who am I? | `whoami`, `id`, `id -u`, `id -un` |
| Where am I? | `pwd`, `tty`, the directory part of the prompt |
| What machine is this? | `hostname`, `uname -s`, `uname -m`, `uname -r`, `uname -a` |
| How busy is it, how long is it up? | `uptime`, `who` |
| What date or time is it? | `date`, `date '+%d-%m-%Y'`, `date -u -d '2026-12-19' '+%A'` |
| What does this month look like? | `cal 9 2026` |
| Say something / expand a value | `echo "text"`, `echo "$HOME"`, `echo "Today is $(date '+%A')"` |
| What is here? | `ls`, `ls -l`, `ls -a`, `ls -lah` |
| What is in this text file? | `cat FILE`, `less FILE`, `file FILE` |
| How big is it? | `wc -l`, `wc -w`, `wc -c` |
| Clean the screen | `clear` or `Ctrl+L` |

:::tip "A two-minute first session"
Open a terminal and type these one at a time. All are read-only and safe on any machine:

```bash
whoami
id -u
hostname
uname -s
pwd
date '+%A %d %B %Y'
date -u -d '2026-12-19' '+%G-W%V'
echo "You are $(whoami) on $(hostname)"
type -t cd
```

If your login shell is not Bash, start `bash` first — the lab's scripts and `help` examples assume
Bash.
:::

:::exam "Exam tip — the commands to know"
Be ready to state the purpose and output of `whoami`, `who`, `id`, `uname`
(including `-a` and `-s`), `hostname`, `uptime`, `date` (including `date "+%d-%m-%Y"`), `cal`
(including `cal 9 2026`), `clear`, `tty`, `echo` (including `echo "$HOME"`), `pwd`, `ls` (including
`-l` and `-a`), `cat` and `wc` (including `-l`, `-w`, `-c`). Practise writing a one-line purpose
for each and remember which outputs are environment-dependent.
:::

:::checkpoint "Check yourself"
1. Which flag of `date` makes it use UTC? Which flag lets you describe a fixed date instead of "now"?
2. What does `date -u -d '2026-12-19' '+%A'` print, and which ISO week does that date fall in?
3. What does `uname -a` print that `uname -s` does not?
4. Which `wc` flag counts lines? What is the subtle catch with the last line of a file?
5. What is the difference between `echo $HOME` and `echo "$HOME"`? Why prefer the second?
6. Which command shows the terminal device your keyboard is attached to?
:::
