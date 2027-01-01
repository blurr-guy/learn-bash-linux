# Cheat Sheet

A printable revision sheet for the whole lab. Use the **Print this cheat sheet** button above (or
your browser's print command) to keep a copy beside your keyboard.

## 1. Command-line grammar

```text
command [options] [arguments]
```

- Short options: `-l`, `-a`, packed as `-la`. Long options: `--all`, `--help`. `--` ends options.
- Quote anything with spaces, variables or glob characters: `"$HOME/My Folder"`, `'$literal'`.
- `$( command )` substitutes command output; `$(( 2 + 3 ))` does integer arithmetic.
- `type -t name` → `builtin`, `keyword`, `file`, `alias`, `function`.
- `command -v name` is the portable "how would this resolve?" check; avoid `which` in scripts.

## 2. Files, directories and paths

| Task | Command |
|---|---|
| Where am I? | `pwd` |
| Go to a directory / home / previous | `cd /path`, `cd`, `cd -` |
| List / long / hidden / human sizes | `ls`, `ls -l`, `ls -la`, `ls -lh` |
| Create a directory (and parents) | `mkdir -p project/src/notes` |
| Create an empty file / update time | `touch file.txt` |
| Copy a file / a directory tree | `cp src dst`, `cp -r dir1 dir2` |
| Move or rename | `mv old new` |
| Remove a file / empty directory / tree | `rm file`, `rmdir dir`, `rm -r dir` |
| Identify a file's real type | `file NAME` |
| Path parts | `basename /a/b/c.txt` → `c.txt`; `dirname /a/b/c.txt` → `/a/b` |
| Real, absolute path | `readlink -f path` (GNU) or `realpath path` |
| Create a symlink / hard link | `ln -s target link`, `ln target link` |
| Show inode and link count | `ls -li`, `stat file` |
| Disk usage | `du -sh DIR`, `df -h` |
| A safe big file | `head -n 20 access.log`; `less access.log` (`q` quits) |

Absolute path = starts with `/`. Relative path = resolved from the current directory (`.` this
directory, `..` parent). Names are case-sensitive. `rm -rf` is permanent: there is no trash bin.

## 3. Streams, redirection and pipes

| Syntax | Meaning |
|---|---|
| `cmd > file` | write stdout to `file`, overwriting it |
| `cmd >> file` | append stdout to `file` |
| `cmd < file` | read stdin from `file` |
| `cmd 2> err.log` | write stderr to `err.log` |
| `cmd 2>&1` | send stderr to wherever stdout currently goes |
| `cmd > out 2>&1` | send both stdout and stderr to `out` (order matters) |
| `cmd &> all.log` | Bash shorthand for `> all.log 2>&1` |
| `cmd > /dev/null` | discard stdout; `2>/dev/null` discards stderr |
| `a \| b` | pipe stdout of `a` into stdin of `b` |
| `a \|& b` | Bash: pipe stdout and stderr of `a` into `b` |
| `tee file` | write stdin to stdout **and** to `file` (`-a` appends) |
| `cmd1 && cmd2` | run `cmd2` only if `cmd1` succeeds |
| `cmd1 \|\| cmd2` | run `cmd2` only if `cmd1` fails |
| `cmd &` | run `cmd` in the background; `wait` waits for it |

Exit status: `0` = success, `1–125` = failure, `126` = not executable, `127` = not found, `128+N`
= killed by signal N. Test the previous status with `$?`.

## 4. Text tools

| Command | Typical use |
|---|---|
| `cat FILE` | print text files |
| `wc -l` / `-w` / `-c` | count lines / words / bytes |
| `head -n 10` / `tail -n 10` | first / last 10 lines; `tail -f` follows a growing log |
| `sort` / `sort -n` / `sort -r` / `sort -k2,2` | sort lines, numerically, reversed, by key |
| `uniq` / `sort \| uniq -c` | remove adjacent duplicates / count occurrences |
| `cut -d ',' -f 3` | select character fields with a delimiter |
| `tr 'a-z' 'A-Z'` | translate or delete characters (`-d`, `-s`) |
| `paste -d ',' a b` | join files side by side |
| `comm -12 a b` | lines common to two **sorted** files |
| `diff -u old new` | unified diff of two files |
| `grep -n PATTERN file` | print matching lines with line numbers |
| `grep -rn PATTERN dir/` | recursive search with file and line |
| `grep -i` / `-v` / `-c` / `-l` / `-E` / `-F` / `-w` | ignore case / invert / count / files with matches / extended regex / fixed string / whole word |
| `sed -n '5,10p' file` | print lines 5–10 |
| `sed 's/old/new/g' file` | substitute on every line (`-i` edits in place on GNU) |
| `sed -E 's/([0-9]+)/[\1]/g'` | extended regex with a captured group |
| `awk -F ',' '{print $1, $3}'` | print fields 1 and 3 of a CSV |
| `awk '{sum += $2} END {print sum}'` | sum the second column |
| `awk 'NR > 1'` | skip the header line |
| `grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'` | anchored regular expression |
| `find . -type f -name '*.log'` | find regular files by name |
| `find . -mtime -7 -size +1M` | modified in the last 7 days and larger than 1 MB |
| `find . -name '*.tmp' -delete` | delete matching files (test with `-print` first) |
| `find . -name '*.txt' -exec wc -l {} +` | run a command on matches |
| `xargs -0` with `find -print0` | handle any file name safely |

Regular expressions: `^` start, `$` end, `.` any character, `*` zero or more, `+` one or more
(`-E`), `?` optional (`-E`), `[abc]` class, `[^abc]` negated class, `\b` word boundary,
`(...)` group with `\1` back-reference in `sed`, `{m,n}` repetition (`-E`). In basic `grep` and
`sed`, `+ ? | ( ) { }` need a backslash; `grep -E` and `sed -E` accept them bare.

## 5. Permissions and users

```text
-rwxr-xr--  1 student students  1830 Dec 19 09:00 run.sh
 type+owner  links  owner  group  size      modified   name
```

| Symbolic | Numeric | Octal digits |
|---|---|---|
| `r` read = 4, `w` write = 2, `x` execute = 1 | `chmod 755 file` = `rwxr-xr-x` | user, group, others |
| `u`, `g`, `o`, `a`; `+ - =`; `r w x X s t` | `chmod 644 file` = `rw-r--r--` | `chmod 600 ~/.ssh/id_ed25519` |

- `chmod +x script.sh`, `chmod u+x,go-w file`, `chmod -R 750 dir`.
- `chown user:group file` (usually needs `sudo`), `chgrp group file`.
- New files get the permissions allowed by `umask` (usually `022` → `644` files, `755` dirs).
- Directory bits: `r` list names, `x` enter/traverse, `w` create/remove entries.
- Special bits: setuid (`4`), setgid (`2`), sticky (`1`) — for example `chmod 1777 /tmp`.
- `id`, `id -u`, `groups`, `whoami`; `sudo -l` lists what you may run as root.
- Never work as root when an ordinary user is enough. Never make a script require `sudo` unless its job is system administration.

## 6. Processes and jobs

| Key / command | Action |
|---|---|
| `Ctrl+C` | send `SIGINT` to the foreground job |
| `Ctrl+Z` | suspend the foreground job |
| `Ctrl+D` | end-of-file on stdin; at an empty prompt it ends the shell |
| `cmd &`, `jobs`, `fg %1`, `bg %1` | background job control |
| `ps`, `ps aux`, `ps -ef` | list processes |
| `pstree -p`, `pgrep -a name`, `pidof name` | process tree, find by name, PID of name |
| `kill PID` / `kill -TERM PID` | politely terminate (signal 15) |
| `kill -HUP PID`, `kill -KILL PID` | reload/hang up; forced kill (9) as a last resort |
| `wait`, `$!`, `$$`, `$?` | wait for jobs; last background PID; shell PID; last status |
| `top` / `htop` | live process and CPU view |
| `nohup cmd &`, `disown` | keep a job running after the terminal closes |
| `time cmd`, `nice -n 10 cmd` | measure duration; lower scheduling priority |
| `trap 'cleanup' EXIT INT TERM` | run cleanup when a script ends or is interrupted |

## 7. Archives, transfer and system information

| Task | Command |
|---|---|
| Create / list / extract a tar archive | `tar -cf a.tar dir/`, `tar -tf a.tar`, `tar -xf a.tar` |
| Compressed tar (gzip / bzip2 / xz) | `tar -czf a.tgz dir/`, `tar -cjf a.tbz dir/`, `tar -cJf a.txz dir/` |
| Extract into a directory | `tar -xf a.tar -C /tmp/restore` |
| gzip / gunzip a single file | `gzip file`, `gunzip file.gz`, `gzip -dk file.gz` |
| Zip / unzip | `zip -r a.zip dir/`, `unzip a.zip`, `unzip -l a.zip` |
| Copy over SSH / locally | `scp file user@host:/path/`, `rsync -av --delete src/ dest/` |
| Download | `curl -fsSL -o file URL`, `curl -I URL`, `wget -q URL` |
| System and disks | `uname -a`, `hostname`, `uptime`, `free -h`, `df -h`, `du -sh`, `lsblk`, `mount` |
| Memory and hardware | `lscpu`, `lsmem`, `lspci`, `lsusb`, `dmesg` (kernel ring buffer) |
| Environment | `env`, `printenv PATH`, `echo "$PATH"`, `which cmd`, `type -a cmd` |
| Scheduling | `crontab -e`, `crontab -l`, `at now + 5 minutes`, `atq`, `atrm N`, `systemctl status svc` |
| Network | `ip addr`, `ip route`, `ss -tulpn`, `ping -c 3 host`, `dig example.com`, `host example.com` |

## 8. Bash scripting: the skeleton

```bash
#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

usage() { printf 'Usage: %s <input-file>\n' "${0##*/}" >&2; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

[ "$#" -eq 1 ] || { usage; exit 2; }
[ -r "$1" ] || die "cannot read $1"
```

- `set -e` exit on unhandled error; `-u` error on unset variables; `-o pipefail` a pipeline fails if any stage fails.
- `set -x` traces executed commands to stderr; `bash -n script.sh` checks syntax without running.
- `shellcheck script.sh` catches quoting bugs, unused variables and common traps.
- Exit `0` for success; use `exit 1` (or another non-zero status) after writing a message to stderr.

### Variables, quoting and expansion

| Form | Meaning |
|---|---|
| `name=value` | assign (no spaces around `=`); `readonly name=value` locks it |
| `"$name"`, `"${name}"` | expand safely as one word |
| `'text'` | literal text — no expansion at all |
| `"${name:-default}"` | use `default` if unset **or empty** |
| `"${name-default}"` | use `default` only if unset |
| `"${name:?message}"` | fail with `message` if unset or empty |
| `"${#name}"` | length of the value |
| `"${name%.txt}"` / `"${name%%.*}"` | remove shortest / longest suffix from the end |
| `"${name#*/}"` / `"${name##*/}"` | remove shortest / longest prefix from the start (`##*/` = basename) |
| `"${name/old/new}"` / `"${name//old/new}"` | replace first / all occurrences |
| `"${name:2:4}"` | substring starting at offset 2, length 4 |
| `"${name^^}"` / `"${name,,}"` | upper case / lower case |
| `"${arr[@]}"` / `"${#arr[@]}"` / `"${!arr[@]}"` | all elements / count / indices |
| `"$@"` / `"$*"` | all positional parameters as separate arguments / as one word |
| `$#`, `$1`, `$2`, `${10}` | count, first, second, tenth positional parameter |
| `shift` | drop `$1`, moving the rest down |
| `$?`, `$$`, `$!`, `$0` | last status, shell PID, last background PID, script name |
| `local x=1` | variable scoped to a function (use inside functions) |

Always double-quote expansions: `"$var"`, `"$@"`, `"$(command)"`, `"${arr[@]}"`. Use
`printf '%s\n' "$value"` rather than `echo` for arbitrary data. Use `mktemp -d` for temporary
directories and `trap 'rm -rf "$tmp"' EXIT` to clean them up.

### Tests and conditionals

```bash
if [[ -f "$file" && -r "$file" ]]; then
  printf 'reading %s\n' "$file"
elif [[ "$mode" == "dry-run" ]]; then
  printf 'would read %s\n' "$file"
else
  die "missing file: $file"
fi

case "$answer" in
  y|Y|yes) do_it ;;
  n|N|no)  exit 0 ;;
  *)       printf 'please answer yes or no\n' >&2; exit 2 ;;
esac
```

| `[[ ... ]]` test | True when |
|---|---|
| `-e path`, `-f path`, `-d path`, `-L path` | exists; is a regular file; is a directory; is a symlink |
| `-r`, `-w`, `-x`, `-s path` | readable; writable; executable; exists and is non-empty |
| `-z "$s"`, `-n "$s"` | string is empty / non-empty |
| `"$a" == "$b"`, `"$a" != "$b"` | string equality / inequality (`==` also does glob patterns) |
| `"$a" =~ ^[0-9]+$` | extended regular expression match (Bash) |
| `"$a" -eq "$b"`, `-ne`, `-lt`, `-le`, `-gt`, `-ge` | integer comparisons |
| `-v name` | variable `name` is set |
| `[[ -f $f && -r $f ]]` | combine with `&&`, `||`, `!` (inside `[[ ]]` no quoting needed) |

For arithmetic use `(( count < 10 ))`, `(( total += value ))`, `(( i++ ))`. For portability use
`[ ... ]` (POSIX) and quote variables inside it.

### Loops

```bash
for file in *.txt; do
  [ -e "$file" ] || continue          # no matches: the glob stays literal
  printf '%s\n' "$file"
done

for ((i = 0; i < 5; i++)); do
  printf '%d\n' "$i"
done

while IFS= read -r line; do           # IFS= and -r preserve whitespace and backslashes
  printf '[%s]\n' "$line"
done < access.log

while IFS=, read -r name city role; do
  printf '%-8s %-10s %s\n' "$name" "$city" "$role"
done < <(tail -n +2 students.csv)      # skip a header with process substitution

find . -name '*.tmp' -print0 | while IFS= read -r -d '' f; do
  rm -f -- "$f"
done
```

`break` leaves the loop, `continue` skips to the next iteration. Do not pipe into `while read`
when the loop must change variables you need afterwards: the pipe runs the loop in a subshell —
use redirection (`done < file`) or process substitution (`done < <(command)`).

### Arrays and associative arrays

```bash
names=(alice bob carol)
names+=(dave)                        # append
printf '%s\n' "${names[0]}" "${names[-1]}"
for n in "${names[@]}"; do printf '<%s>\n' "$n"; done

declare -A ports=([http]=80 [https]=443 [ssh]=22)
ports[ftp]=21
printf '%s\n' "${ports[https]}"
for key in "${!ports[@]}"; do printf '%s -> %s\n' "$key" "${ports[$key]}"; done
```

### Functions

```bash
log() {
  local level="$1"; shift
  printf '%s [%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$level" "$*" >&2
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || { printf 'missing tool: %s\n' "$1" >&2; return 1; }
}

if require_cmd jq; then
  log INFO "jq is available"
fi
```

Functions return a status with `return N` (or the status of the last command); use `printf` or a
global/nameref when you need to return data. Declare helper variables `local`.

### Gotchas worth memorising

| Trap | Correct habit |
|---|---|
| `for f in $(ls)` | use `for f in *` (globs) or `find ... -print0` |
| `if [ $x = yes ]` with empty `x` | quote: `if [ "$x" = yes ]` or use `[[ "$x" == yes ]]` |
| `echo "$var" \| cmd` | use `printf '%s\n' "$var" \| cmd` to avoid `-n`/`-e` surprises |
| `cat file \| grep x` | `grep x file` — useless use of `cat` |
| parsing `ls` output | use globs, `find`, or `stat` |
| `cd "$dir"` fails but script continues | check `cd "$dir" \|\| exit 1` (or `set -e`) |
| `rm -rf "$dir/"` when `dir` is empty | becomes `rm -rf /` — require non-empty and write `rm -rf -- "${dir:?}"` |
| temp file named `tmp.txt` | `tmp="$(mktemp)"` and `trap 'rm -f "$tmp"' EXIT` |
| assuming `#!/bin/bash` exists everywhere | use `#!/usr/bin/env bash` for Bash scripts |
| `echo -e` / `echo -n` | use `printf` for portable, exact output |
| script dies silently | print a message to stderr before `exit 1`; run with `bash -x` when diagnosing |

## 9. The C environment (modules 34–38)

| Step | Command |
|---|---|
| Compile and link one file | `gcc -Wall -Wextra -Werror -std=c11 hello.c -o hello` |
| Compile to an object file only | `gcc -Wall -Wextra -c mymath.c -o mymath.o` |
| Link objects | `gcc main.o mymath.o -o app` |
| Static library | `ar rcs libmymath.a mymath.o` then `gcc main.c -L. -lmymath -o app` |
| Shared library | `gcc -fPIC -shared mymath.c -o libmymath.so` then `LD_LIBRARY_PATH="$PWD" ./app` |
| Choose a soname | `gcc -fPIC -shared -Wl,-soname,libmymath.so.1 mymath.c -o libmymath.so.1.0.0` |
| Inspect dynamic dependencies | `ldd ./app`, `readelf -d ./app \| grep -E 'NEEDED\|SONAME\|RPATH\|RUNPATH'` |
| Build with make | `make`, `make -n`, `make -B`, `make clean` (tab-indented recipes) |
| Debug build | `gcc -Wall -Wextra -g -O0 -std=c11 program.c -o program` |
| Run in the debugger | `gdb ./program` then `break main`, `run`, `next`, `step`, `print x`, `bt`, `quit` |
| Memory-checking | `valgrind --leak-check=full ./program` (if installed) or `gcc -fsanitize=address,undefined -g` |
| Process calls | `fork()`, `execvp(file, argv)`, `waitpid(pid, &status, 0)`, `kill(pid, sig)`; exit `WEXITSTATUS(status)` |
| Manual pages for C | `man 2 open`, `man 3 printf`, `man 2 fork`, `man 7 signal` |

## 10. Keyboard shortcuts for the lab and Bash

| Keys | Action |
|---|---|
| `Ctrl+C` / `Ctrl+D` / `Ctrl+L` | cancel the line / end-of-file or exit / clear the screen |
| `Ctrl+A` / `Ctrl+E` / `Ctrl+U` / `Ctrl+K` / `Ctrl+W` | line start / end / cut to start / cut to end / delete previous word |
| `Ctrl+R` | search command history (press again for older matches) |
| `Tab` / `Tab Tab` | complete a name / list possible completions |
| `man` pager: `/word`, `n`, `Space`, `b`, `q` | search, next match, next page, previous page, quit |
| Lab site: `Ctrl+K` or `/` | open search palette |
| Lab site: `t` | toggle dark / light theme |
| Lab site: `g` then `h` / `m` / `r` / `s` | go home / modules / results / settings |
