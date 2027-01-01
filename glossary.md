# Glossary

Plain-language definitions of the terms this lab uses, from *argument* to *zombie process*. Each
entry is written so you can revise from it before an exam; the module numbers show where the idea
is taught in depth.

## A

- **absolute path** — a path that starts at the root directory `/` and names every step to a file or directory, such as `/home/student/notes.txt`. It works from any current directory. Compare *relative path*. (Module 02)
- **alias** — a short name the shell expands into another command text before running it, for example `alias ll='ls -lah'`. Aliases are convenient interactively but are best avoided inside scripts. (Module 16)
- **argument** — a word passed to a command that tells it what to act on, such as `/home` in `ls -l /home`. Options are a special kind of argument. (Module 01)
- **arithmetic expansion** — `$(( expression ))`, which evaluates an integer expression and substitutes the result, for example `$((2 + 3))` becomes `5`. (Module 20)
- **array** — a variable that holds an indexed list of values in Bash, declared with `name=(one two three)` and read with `${name[0]}` or `"${name[@]}"`. (Module 25)
- **archive** — a single file that bundles several files and directories together, usually with `tar`; it may be compressed with `gzip`, `bzip2` or `xz`. (Module 14)
- **awk** — a pattern-action text-processing language and command, ideal for field-by-field reports, sums and reformatting. (Module 11)

## B

- **background job** — a command started with `&` (or suspended and resumed with `bg`) that runs without occupying the terminal, so you get your prompt back immediately. (Module 13)
- **basename** — the final component of a path, such as `notes.txt` in `/home/student/notes.txt`; also the name of the command that extracts it. (Module 21)
- **Bash** — *Bourne-Again SHell*, the default shell on most Linux systems and the shell this lab teaches. It adds features such as arrays, `[[ ... ]]` and `(( ... ))` to the POSIX shell. (Module 01)
- **binary** — a file of executable machine code or other non-text data. Use `file` to identify one and avoid `cat` on it. (Module 01)
- **brace expansion** — a shell expansion that generates words from lists or ranges, for example `file{1..3}.txt` becomes `file1.txt file2.txt file3.txt`. (Module 04)
- **builtin** — a command implemented inside the shell process itself, such as `cd`, `pwd`, `echo` and `type`. Only a builtin can change the shell's own state. (Module 01)

## C

- **checksum** — a short fingerprint computed from a file's bytes (for example `sha256sum`) used to verify that a download or backup is intact. (Module 14)
- **command substitution** — `$( command )`, which runs a command and substitutes its standard output into the surrounding line, for example `echo "Today is $(date +%A)"`. (Modules 01, 20)
- **compound command** — a shell construct that groups other commands and counts as one command, such as `{ ...; }`, `( ... )`, `if ... fi` or a loop. (Modules 23, 24)
- **cron** — the traditional UNIX service that runs scheduled commands at fixed times from a user's crontab. (Module 17)
- **current working directory** — the directory a process is "standing in"; every relative path is resolved from it. `pwd` prints it, `cd` changes it. (Modules 01, 02)

## D

- **daemon** — a background service process with no controlling terminal, such as a web server or logging service, usually started at boot and managed by `systemd`. (Modules 13, 17)
- **directory** — a file-system object that maps names to other files and directories; the UNIX tree is built from directories. (Module 02)
- **dotfile** — a file whose name starts with `.`, such as `.bashrc`. It is hidden from plain `ls` and shown by `ls -a`; many programs store configuration in dotfiles. (Modules 01, 03)

## E

- **environment variable** — a name-value pair inherited by child processes from their parent, such as `HOME`, `PATH` and `USER`. Export a shell variable with `export NAME=value` to pass it on. (Modules 03, 16)
- **epoch** — the reference instant for UNIX timestamps: 1970-01-01 00:00:00 UTC. `date +%s` shows seconds since the epoch. (Modules 01, 15)
- **exit status** — the small integer a command returns to its parent: `0` means success, non-zero means failure. The shell stores it in `$?`. (Modules 01, 27)
- **export** — the shell builtin that marks a variable so that child processes inherit it in their environment. (Module 16)
- **external command** — a command stored as a file on disk and found by searching the directories listed in `PATH`, such as `ls`, `grep` or `date`. (Module 01)

## F

- **field splitting** — also called *word splitting*: after parameter, command and arithmetic expansion, the shell splits an unquoted result on characters in `IFS` (space, tab, newline by default). Quoting prevents it. (Module 04)
- **file descriptor** — a small non-negative integer the kernel uses to refer to an open file or stream. `0` is standard input, `1` standard output, `2` standard error; `3` and up are available for extra channels. (Modules 06, 28)
- **filter** — a command that reads standard input, transforms it and writes the result to standard output, such as `grep`, `sort`, `cut` or `tr`. Filters compose with pipes. (Module 07)
- **fork** — the system call by which a process creates a copy of itself (the child); usually the child then calls `exec` to load a new program. (Modules 13, 38)
- **function** — a named block of shell commands defined with `name() { ...; }`, called like a command, with its own positional parameters `$1`, `$2`, … and its own `return` status. (Module 26)

## G

- **glob** — a pattern using `*`, `?` and `[...]` that the shell expands to matching file names, for example `*.txt`. Bash users often call this *pathname expansion*. (Module 04)
- **grep** — *global regular expression print*: a command that prints lines matching a basic, extended (`-E`) or Perl-compatible (`-P`) regular expression. (Modules 08, 09)
- **GID** — group ID, the numeric identifier of a group, shown by `id`. (Modules 01, 05)

## H

- **hard link** — a second directory entry pointing to the same inode as an existing file. Both names are equal; deleting one leaves the data reachable through the other. (Module 03)
- **here-document** — a redirection (`<<WORD ... WORD`) that feeds the following lines to a command's standard input until a line containing only `WORD`. `<<-` strips leading tabs. (Modules 06, 28)
- **here-string** — a redirection (`<<< "text"`) that feeds a string plus a newline to a command's standard input (a Bash feature). (Module 28)
- **hidden file** — see *dotfile*. (Module 01)
- **home directory** — the directory belonging to your account, `/home/<name>` on most Linux systems and `/Users/<name>` on macOS; `~` and `$HOME` refer to it. (Module 01)

## I

- **inode** — the file-system record that holds a file's metadata (permissions, owner, size, timestamps, pointers to data blocks) but not its name. Names are directory entries that point to inodes. (Module 03)
- **interactive shell** — a shell started to read commands from you at a terminal prompt, as opposed to a non-interactive shell running a script. Interactive shells load `~/.bashrc`, which non-interactive shells do not. (Modules 16, 19)
- **ISO week** — the week-numbering system where weeks start on Monday and week 1 contains the first Thursday of the year. `date +%G-W%V` prints it. (Module 01)

## J

- **job** — one pipeline that the shell is managing, given a job number shown by `jobs`. Jobs can be in the foreground, in the background, or stopped. (Module 13)
- **job control** — the shell mechanism behind `&`, `jobs`, `fg`, `bg` and `Ctrl+Z` for moving pipelines between foreground, background and stopped states. (Module 13)

## K

- **kernel** — the core of the operating system: it schedules processes, manages memory, runs the file system, drives hardware and enforces permissions. (Module 01)
- **keyword** — a reserved word that is part of the shell's grammar, such as `if`, `then`, `for`, `while`, `case` or `function`. `type -t if` prints `keyword`. (Module 01)

## L

- **link** — see *hard link* and *symbolic link*. (Module 03)
- **locale** — the set of language, country and character-encoding settings in variables such as `LANG` and `LC_ALL`. `LC_ALL=C` selects the portable classic default. (Module 16)
- **login shell** — the first shell started when you log in (or with `bash -l` / `su -`). It reads `/etc/profile` and `~/.bash_profile` or `~/.profile`, rather than only `~/.bashrc`. (Modules 01, 16)

## M

- **man page** — the system's built-in manual page for a command, file format or system call, grouped into numbered sections (`man 1 ls`, `man 5 passwd`). (Module 01)
- **mount** — attaching a file system (a disk partition, USB drive or network share) at a directory in the single UNIX tree. `mount` lists current mounts; `umount` detaches them. (Module 15)

## O

- **option** — a flag that changes a command's behaviour, written with one dash for a short option (`-l`) or two for a long option (`--all`). Short options can be packed together (`-lh`). (Module 01)

## P

- **parameter** — a shell variable, positional parameter (`$1`, `$@`) or special parameter (`$?`, `$$`, `$#`) whose value is obtained by expansion. (Module 20)
- **parameter expansion** — the general name for `$name` and the `${name...}` forms that can trim, replace, default or measure a value, such as `${file%.txt}` or `${count:-0}`. (Module 21)
- **PATH** — the colon-separated list of directories the shell searches for external commands, stored in the `PATH` environment variable. (Modules 01, 16)
- **permission bits** — the read (`r`), write (`w`) and execute (`x`) rights for owner, group and others that control access to a file or directory. (Module 05)
- **PID** — process ID, the unique number the kernel assigns to a running process; `$$` is the current shell's PID. (Module 13)
- **pipe** — the `|` operator that connects one command's standard output to the next command's standard input. (Module 07)
- **pipeline** — a sequence of commands connected by pipes, such as `grep error app.log | wc -l`. (Module 07)
- **POSIX** — the family of IEEE standards that defines a portable core of shell syntax, utilities and system interfaces. "POSIX-compliant" means code sticks to that common core. (Module 01)
- **process** — a running instance of a program, with its own memory, PID, environment, open file descriptors and working directory. (Module 13)
- **prompt** — the text a shell prints when it is ready for a command, for example `student@unix-lab:~$`. It is controlled by the `PS1` variable and is not part of what you type. (Modules 01, 16)

## Q

- **quoting** — protecting characters from the shell's expansions and splitting. Single quotes `'...'` preserve everything literally; double quotes `"..."` preserve everything except that variables, `$(...)` and backticks still expand. (Module 04)

## R

- **redirection** — changing where a command's standard input, output or error goes (`<`, `>`, `>>`, `2>`, `&>`), rather than reconnecting commands together as a pipe does. (Module 06)
- **regular expression** — a pattern language for matching text, used by `grep`, `sed`, `awk`, Bash's `[[ =~ ]]` and Perl. Basic, extended (`-E`) and Perl-compatible (`-P`) dialects differ. (Module 09)
- **relative path** — a path resolved from the current working directory, such as `notes.txt` or `../docs`. It means something different after `cd`. (Module 02)
- **root** — two related meanings: the root directory `/`, the top of the file-system tree; and the superuser account with UID 0 and the `#` prompt, which bypasses permission checks. (Modules 01, 02)
- **root directory** — `/`, the directory from which every absolute path starts. (Module 02)

## S

- **shebang** — the `#!` line at the top of a script naming its interpreter, for example `#!/usr/bin/env bash`. (Modules 01, 19)
- **shell** — a program that reads commands, expands them and asks the kernel to run programs; Bash, `sh`, `zsh` and `dash` are shells. (Module 01)
- **signal** — an asynchronous notification the kernel or a user sends to a process, such as `SIGINT` (`Ctrl+C`), `SIGTERM` or `SIGKILL`. (Modules 13, 27)
- **standard error** — file descriptor `2`, the stream for error and diagnostic messages. It is separate from standard output so errors do not mix with data. (Module 06)
- **standard input** — file descriptor `0`, the stream a command reads input from, by default your keyboard or the previous command's pipe. (Module 06)
- **standard output** — file descriptor `1`, the stream a command writes results to; pipes and `>` redirect it. (Module 06)
- **stream** — an ordered sequence of bytes read from or written to a file descriptor; stdin, stdout and stderr are the three standard streams. (Module 06)
- **subshell** — a separate copy of the shell started to run a group of commands, written `( ... )` or implied by a pipeline. Changes to variables and directories inside a subshell do not affect the parent shell. (Modules 06, 24, 26)
- **sudo** — a command that runs a single command as another user (by default root) after checking a policy such as `/etc/sudoers`. Use it only when an administrative command genuinely needs it. (Module 05)
- **symbolic link** — a small file whose contents are a path to another file or directory; also called a *symlink*. Unlike a hard link it can cross file systems and point to a directory, and it breaks if the target disappears. (Module 03)

## T

- **tar** — *tape archive*: the standard tool for bundling files into an archive (`tar -cf archive.tar dir/`) and extracting them (`tar -xf archive.tar`). (Module 14)
- **terminal** — a window or device that displays text and sends your keystrokes to a program; the shell runs inside it. (Module 01)
- **tilde expansion** — the shell replacing a leading `~` with your home directory (or `~name` with another user's home directory). (Module 04)
- **trap** — a Bash builtin that registers a command to run when the shell receives a signal or exits, commonly used for cleaning up temporary files. (Module 27)

## U

- **UID** — user ID, the numeric identity the kernel attaches to a user and their processes. UID `0` is root. (Modules 01, 05)
- **umask** — the permission mask that decides which bits are removed from newly created files and directories. (Module 05)
- **UTC** — Coordinated Universal Time, the time standard used for experiments and logs so results do not depend on a machine's local time zone. `date -u` works in UTC. (Module 01)

## V

- **variable** — a named storage location in the shell, assigned with `name=value` (no spaces around `=`) and read with `$name` or `${name}`. (Modules 03, 20)

## W

- **wildcard** — the everyday name for the pattern characters `*`, `?` and `[...]` used in globs. (Module 04)
- **word splitting** — see *field splitting*. (Module 04)

## Z

- **zombie process** — a finished child process whose exit status has not yet been collected by its parent; it no longer runs but still occupies a process-table entry until the parent reads it. (Module 13)
