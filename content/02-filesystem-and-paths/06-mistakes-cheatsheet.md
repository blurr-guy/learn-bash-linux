:::why "Most path errors are the same five mistakes wearing different filenames"
You will still make them — everyone does — but you can recognise them in seconds instead of
debugging for twenty minutes. This section collects the traps, the exact error messages, a compact
cheat sheet for revision, and a checkpoint with answers so you can mark yourself before the quiz.
:::

## Ten mistakes worth memorising

| # | What people do | What happens | What to do instead |
|---:|---|---|---|
| 1 | `cd..` | `bash: cd..: command not found` | Put a space between the command and its argument: `cd ..` |
| 2 | `ls -l /etc` when they want `/etc`'s permissions | Lists the *contents* of `/etc` | `ls -ld /etc` lists the directory entry itself |
| 3 | `cd /root` as an ordinary user | `bash: cd: /root: Permission denied` | Use your own home (`cd`), or `sudo` only when you genuinely need administrator access |
| 4 | `cd ~` expecting `/` | Goes to your home directory, not the root | `cd /` for the root directory |
| 5 | A relative path after changing directory | `ls: cannot access 'notes.txt': No such file or directory` | Run `pwd`, then `ls` the first component; or use an absolute path |
| 6 | `ls *` expecting dotfiles | Hidden files are silently absent | `ls -A` or `ls -a` |
| 7 | `ls -r` expecting recursion | Prints the same entries in reverse order | `-R` recurses; `-r` reverses |
| 8 | `tree` inside a script | `tree: command not found` on a minimal machine | Use `ls -R`, or test `command -v tree` first |
| 9 | Storing work in `/tmp` | The file disappears after a reboot or cleanup | Keep real work under your home; use `/tmp` for scratch only |
| 10 | `rm -rf some-dir/` with a space or typo | Deletes the wrong tree, with no recycle bin | Read the path twice, use `ls` first, and avoid `-f` until the command is proven |

:::mistake "The error messages, verbatim"
These are the messages you will meet most often. They are written to **standard error**, so a
command can fail while its standard output looks empty.

```text
$ cd no-such-dir
bash: cd: no-such-dir: No such file or directory

$ cd /root
bash: cd: /root: Permission denied

$ ls missing.txt
ls: cannot access 'missing.txt': No such file or directory

$ cd some-file.txt
bash: cd: some-file.txt: Not a directory
```

Read them literally: the shell tells you which operation failed and on which path. `No such file`
usually means a wrong relative path, a typo or a missing component — not a broken filesystem.
:::

## Cheat sheet

### Navigation and identity of place

| Goal | Command |
|---|---|
| where am I? | `pwd` |
| physical path, symlinks resolved | `pwd -P` |
| go to an absolute directory | `cd /var/log` |
| go to a subdirectory | `cd logs` |
| go up one level | `cd ..` |
| go up two levels | `cd ../..` |
| go home | `cd` or `cd ~` |
| go to the previous directory | `cd -` |
| go to the root | `cd /` |
| show the previous directory without moving | `echo "$OLDPWD"` |

### Listing

| Goal | Command |
|---|---|
| plain list, one per line | `ls -1` |
| long listing | `ls -l` |
| long + human sizes | `ls -lh` |
| include dotfiles | `ls -a` or `ls -A` |
| directories only, names not contents | `ls -d */` |
| recurse | `ls -R` |
| newest first | `ls -lt` |
| oldest first | `ls -ltr` |
| largest first | `ls -lS` |
| reverse the current order | `ls -r` |
| mark types | `ls -F` |
| permissions of a directory itself | `ls -ld DIR` |
| tree diagram (if installed) | `tree -L 2 DIR` |

### Path vocabulary

| Term | Meaning | Example |
|---|---|---|
| absolute path | starts at `/`, independent of CWD | `/etc/hosts` |
| relative path | resolved from the CWD | `../docs/guide.md` |
| `.` | current directory | `./script.sh` |
| `..` | parent directory | `cd ..` |
| `~` | home directory, expanded by the shell | `~/notes.txt` |
| root directory | top of the tree, `/` | `cd /` |
| basename | last component | `guide.md` |
| directory part | everything before the basename | `../docs` |
| symlink | entry whose data is another path | `/bin -> usr/bin` |
| mount point | directory where another filesystem appears | `/mnt`, `/media` |

### The FHS in one glance

| Need | Look in |
|---|---|
| configuration | `/etc` |
| logs and changing data | `/var`, `/var/log` |
| temporary scratch | `/tmp` |
| programs and libraries | `/usr`, `/usr/bin`, `/usr/lib` |
| your files | `/home/USER` |
| root user's files | `/root` |
| devices | `/dev` |
| live kernel/process state | `/proc`, `/sys` |
| boot files | `/boot` |
| add-on software | `/opt`, `/usr/local` |
| served data | `/srv` |
| mounts | `/mnt`, `/media`, `/run` |

### Five-second diagnosis when a path fails

1. `pwd` — am I where I think I am?
2. `ls` — is the first component here?
3. `ls component` — does the next level exist?
4. `ls -ld path` — is it a file when I expected a directory?
5. `readlink -f path` — where does this path really end up?

:::exam "Exam tip — mistakes and fixes"
When a question shows a command and its error, name the *category* of the error before the fix:
wrong working directory (relative path), wrong type (file versus directory), wrong permissions, or
wrong option (`-r` versus `-R`). Then give the corrected command. Examiners reward the diagnosis as
much as the corrected line, and it proves you are not guessing.
:::

:::checkpoint "Check yourself"
1. Which command shows the permissions of `/tmp` itself?
2. What is the difference between `cd ~` and `cd /`?
3. Why does `ls *` miss `.hidden`, and which flag fixes it?
4. What does `ls -ltr` show, and in which order?
5. You are in `/home/student/projects` and `cat ../notes.txt` fails. What are the first two
   commands you run to diagnose it?
6. Why is `/tmp` a bad place for a file you want to keep?
7. What does `readlink -f /bin` tell you on a merged-`/usr` system?
:::

## Checkpoint answers

### Section 01 — One tree, one root

1. The **root directory**, written as a single slash `/`.
2. Basename `app.log`; directory part `/var/log`.
3. Because additional filesystems are **mounted** onto directories of the one tree, so every file
   has one path and programs never need to know which physical disk holds it.
4. **No.** `/` is the root of the filesystem; the root user's home is `/root`, an ordinary
   subdirectory (with restricted permissions).
5. `-1` prints one entry per line; `-R` recurses into subdirectories and prints each directory's
   heading.

### Section 02 — The FHS

1. Configuration in `/etc`; variable data and logs in `/var` (logs specifically in `/var/log`).
2. `/root`. It is deliberately outside `/home` so that the administrator can log in even if `/home`
   is a separate filesystem that failed to mount, and so that home-directory policies for ordinary
   users do not apply to root.
3. The **sticky bit**: the directory is writable by everyone, but only the owner of a file (or the
   directory owner/root) may delete or rename it.
4. Because modern systems use a **merged `/usr`**: `/bin` is a symlink to `/usr/bin`, so both paths
   resolve to the same directory entries.
5. **No.** `/proc` is a virtual filesystem generated by the kernel on demand; `cpuinfo` is produced
   when read, not stored on disk.
6. `/mnt` is for an administrator's temporary manual mounts; `/media` is where the system
   auto-mounts removable media such as USB sticks.

### Section 03 — Absolute, relative, cd

1. `pwd` prints the current working directory as a path. `pwd -P` resolves symbolic links and prints
   the physical directory; plain `pwd` prints the logical path you used.
2. `/home/student/projects` → `..` gives `/home/student` → `notes/todo.txt` gives
   `/home/student/notes/todo.txt`.
3. `.` is the current directory; `..` is the parent. Both are real entries in every directory, so
   `ls -a` shows them.
4. `cd ~` goes to your home directory. `cd /` goes to the root directory. They are the same only if
   your home happens to be `/`, which it is not for an ordinary user.
5. `cd -` changes to the previous directory (`OLDPWD`) and prints the new path. Typing it again
   swaps back.
6. A child process cannot change its parent's working directory. Only a builtin running inside the
   shell can change the shell's own CWD.

### Section 04 — Listing

1. `-A` (almost all): dotfiles without `.` and `..`.
2. `-r` reverses the current sort order; `-R` recurses into subdirectories.
3. Directories have a nominal size (often 4096 bytes) that can exceed small files' sizes, so
   `ls -S` may place them first even though they contain little data.
4. `ls -d */` prints the names of directories with a trailing slash. `ls */` lists the *contents* of
   each directory instead.
5. `4096` is the size field (fifth column in this layout).
6. `-h` only changes how sizes are displayed; without `-l` or `-s` no sizes are shown at all.
7. `ls -ld /tmp`.

### Section 05 — Mapping a tree

1. A blank line, then the next directory's name followed by a colon.
2. `tree`. A script should not depend on it because it is an optional package, absent from many
   minimal systems and containers; `ls -R` is the portable fallback.
3. It is a **symbolic link**.
4. `ls link` describes the link entry itself; `ls link/` follows the link and lists the target
   directory because the trailing slash forces directory resolution.
5. A symlink whose target path does not exist. The link itself still exists, but opening it fails.
6. A directory where another filesystem is attached so that its contents appear in the tree;
   `/mnt` and `/media` are the conventional places.
7. The kernel resolves components left to right: it must enter `a` before it can apply `..`. If `a`
   does not exist, resolution fails before any simplification.

### Section 06 — Mistakes and cheat sheet

1. `ls -ld /tmp`.
2. `cd ~` goes to your home directory; `cd /` goes to the root directory.
3. `*` is expanded by the shell, and shell globbing does not match names beginning with a dot. Use
   `ls -A` (or `ls -a`).
4. A long listing sorted by modification time, newest first, then reversed — so the **oldest** entry
   is at the top and the newest at the bottom.
5. `pwd` to confirm the directory, then `ls ..` (or `ls ../notes.txt`) to see whether the file exists
   one level up.
6. Because `/tmp` is cleaned at boot or by a timer, and it is shared and world-writable; it is for
   scratch data, not storage.
7. That `/bin` resolves to `/usr/bin`, i.e. the system uses a merged `/usr` and `/bin` is a symlink.

## Where to go next

You can now name any file unambiguously, walk the standard tree, and ask `ls` precise questions.
**Module 03 · Files, Inodes, and Links** opens the file itself: what a file is made of, what happens
when you create, copy, move or delete one, and why a hard link and a symbolic link behave so
differently when their target disappears.
