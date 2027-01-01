:::why "`ls` is not one command — it is a question you ask the filesystem"
Typing `ls` answers "what is here?". But most real questions are narrower: *what is hidden? what is
newest? what is largest? which entries are directories? what are the permissions?* Every one of
those is an `ls` flag away. Learning the flags turns listing from a blur of names into evidence you
can act on, and it is one of the most useful practical skills in the lab.
:::

## The default listing

With no arguments, `ls` lists the current directory. When its output goes to a terminal it arranges
names in columns; when it is captured by a pipe or a transcript it prints **one entry per line**.
The files are sorted by name, and entries beginning with `.` are hidden.

```transcript
$ umask 022
$ mkdir -p src/lib
$ printf 'aa\n' > a.txt
$ printf 'bbb\n' > b.txt
$ printf 'cccc\n' > c.log
$ printf 'secret\n' > .hidden
$ printf 'x\n' > src/main.c
$ printf 'y\n' > src/lib/util.c
$ ls -1
a.txt
b.txt
c.log
src
```

`-1` forces one entry per line even on a terminal. It is the flag to use whenever you want output
you can count, compare or paste into a document. The `umask` line is not part of `ls`; it makes the
permissions in the next example predictable.

## The flags that answer real questions

| Flag | Long form | What it adds |
|---|---|---|
| `-l` | `--format=long` | one line per entry with type, permissions, links, owner, group, size and time |
| `-a` | `--all` | include entries starting with `.`, including `.` and `..` |
| `-A` | `--almost-all` | include dotfiles but **not** `.` and `..` |
| `-h` | `--human-readable` | sizes as `1.2K`, `3.4M` (only useful with `-l` or `-s`) |
| `-R` | `--recursive` | list subdirectories, and their subdirectories, and so on |
| `-t` | — | sort by modification time, newest first |
| `-r` | `--reverse` | reverse whatever order is in use |
| `-S` | — | sort by size, largest first |
| `-d` | `--directory` | list the directory entry itself, not its contents |
| `-1` | — | exactly one entry per line |
| `-F` | `--classify` | append `/` to directories, `*` to executables, `@` to symlinks |

Flags combine freely: `ls -ltr` is "long, newest last" (the reverse of newest first), and
`ls -lah` is "long, all, human sizes".

### Classify entries with `-F`

```transcript
$ mkdir -p src
$ printf 'aa\n' > a.txt
$ printf 'bbb\n' > b.txt
$ printf 'cccc\n' > c.log
$ ls -1F
a.txt
b.txt
c.log
src/
```

The trailing slash marks `src` as a directory. `-F` is a quick way to see type without reading a
long listing. An executable file gets `*`, a symbolic link gets `@`, a named pipe gets `|` and a
socket gets `=`.

### Reverse the order with `-r`

```transcript
$ mkdir -p src
$ printf 'aa\n' > a.txt
$ printf 'bbb\n' > b.txt
$ printf 'cccc\n' > c.log
$ ls -1r
src
c.log
b.txt
a.txt
```

`-r` does not mean "recursive" — that is `-R`. It means "reverse the current sort". This is a
classic exam trap.

### Sort by size with `-S`

```transcript
$ printf 'aa\n' > a.txt
$ printf 'bbb\n' > b.txt
$ ls -1S -- *.txt
b.txt
a.txt
```

`b.txt` contains four bytes and `a.txt` three, so the larger file comes first. The `--` stops
option parsing; it matters when a filename could begin with a dash. Directories usually have a
large nominal size (often 4096 bytes), so `ls -S` in a mixed directory can put directories first
even when they contain little data.

### Include hidden entries with `-a` and `-A`

```transcript
$ mkdir -p src
$ printf 'secret\n' > .hidden
$ printf 'aa\n' > a.txt
$ ls -a
.
..
.hidden
a.txt
src
```

`.` and `..` are the current and parent directory entries; every directory contains them. Use `-A`
when you want dotfiles but not those two, which is usually what a script wants.

### List the directory itself with `-d`

```transcript
$ mkdir -p src
$ ls -d */
src/
```

`-d` is essential with a wildcard that matches directories. Without it, `ls */` would list the
*contents* of every directory. With it, you get the directory names. `ls -ld /etc` answers "what
are the permissions on `/etc`?"; `ls -l /etc` answers "what is inside `/etc`?".

### Recursion with `-R`

```transcript
$ mkdir -p src/lib
$ printf 'x\n' > src/main.c
$ printf 'y\n' > src/lib/util.c
$ ls -1R src
src:
lib
main.c

src/lib:
util.c
```

Each directory is introduced by its name and a colon. `-R` is useful for small trees and dangerous
for large ones: run it in `/usr` and you will scroll for a long time.

## Reading a long listing

`ls -l` prints seven or more columns. On a typical machine one line looks like this:

```text
-rw-r--r-- 1 student student 4096 Dec 19 09:15 notes.txt
```

| Field | Example | Meaning |
|---|---|---|
| type and permissions | `-rw-r--r--` | first char: `-` file, `d` directory, `l` symlink, `c`/`b` device |
| hard links | `1` | number of names pointing at this inode (module 03) |
| owner | `student` | user who owns the file |
| group | `student` | group that owns the file |
| size | `4096` | bytes (use `-h` for human units) |
| modification time | `Dec 19 09:15` | when the contents last changed |
| name | `notes.txt` | the entry itself |

The owner, group and timestamp depend on the machine, so the lab's verified transcripts filter
those columns out with `awk` and keep only what is portable:

```transcript
$ umask 022
$ printf 'aa\n' > a.txt
$ ls -l a.txt | awk '{print $1, $5, $9}'
-rw-r--r-- 3 a.txt
```

`$1` is the permission string, `$5` the size and `$9` the name. The `awk` command is module 10; for
now read it as "print these three columns".

## Human-readable sizes with `-h`

```transcript
$ head -c 2048 /dev/zero > big.bin
$ ls -lh big.bin | awk '{print $5, $9}'
2.0K big.bin
```

`head -c 2048 /dev/zero` copies 2048 zero bytes from the kernel's infinite zero device, so
`big.bin` is exactly 2 KiB. `-h` prints `2.0K` instead of `2048`. It changes only the display; the
file is still 2048 bytes.

:::note "`-t` needs distinct timestamps"
`ls -t` sorts by modification time, newest first. The fixtures in this lab are generated with one
fixed timestamp, so every file ties and the order falls back to the name. On a real directory:

```text
$ ls -lt
-rw-r--r-- 1 student student  120 Dec 19 10:02 newest.log
-rw-r--r-- 1 student student   70 Dec 19 09:58 older.log
-rw-r--r-- 1 student student   27 Dec 18 16:40 oldest.log
```

Combine it with `-r` for oldest first: `ls -ltr` is the standard "show me the most recent activity
at the bottom" view, and it is what many administrators type first when investigating an incident.
:::

:::mistake "Three `ls` traps"
- **`ls -l /etc` versus `ls -ld /etc`.** The first lists the contents of `/etc`; the second lists
  the directory entry itself. If you wanted the permissions on the directory, you wanted `-d`.
- **`ls *` does not show hidden files.** `*` is expanded by the shell before `ls` runs, and the
  shell's `*` does not match names beginning with `.`. Use `ls -A` or `ls .*`.
- **`ls -h` alone looks broken.** `-h` only changes size *display*; without `-l` or `-s` there are no
  sizes to change. Use `ls -lh`.
:::

:::gnu "GNU vs BSD"
GNU `ls` (Linux) and BSD `ls` (macOS) share the flags above, but colours and some extras differ:
GNU uses `--color=auto`, macOS uses `-G`; GNU has `--group-directories-first`, BSD does not. On
either system, `ls -1`, `ls -la`, `ls -lh`, `ls -R`, `ls -t`, `ls -r`, `ls -S`, `ls -d` and `ls -F`
mean the same thing, so those are the ones to make habits.
:::

:::exam "Exam tip — choose the flag, then justify it"
Practical questions often say "write a command that lists all files, including hidden ones, with
human-readable sizes, newest first". Build it flag by flag and say why: `-a` for hidden entries,
`-l` for the long format, `-h` for human sizes, `-t` for newest first — `ls -lath`. If the question
asks for directories only, add `-d` and a wildcard: `ls -d */`. Mention that `-r` reverses the sort
and `-R` recurses; confusing those two is the most common lost mark.
:::

:::checkpoint "Check yourself"
1. Which flag includes dotfiles but not `.` and `..`?
2. What is the difference between `ls -r` and `ls -R`?
3. Why does `ls -S` sometimes put a directory before a large file?
4. What does `ls -d */` print, and what would `ls */` print instead?
5. In `-rw-r--r-- 1 student student 4096 Dec 19 09:15 notes.txt`, which field is the size?
6. Why is `ls -h` useless without `-l` or `-s`?
7. Which command shows the permissions of `/tmp` itself rather than its contents?
:::
