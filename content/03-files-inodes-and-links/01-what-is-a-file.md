:::why "A filename is only a label; the file is everything behind it"
When you run `rm report.txt`, you do not erase bytes from the disk directly — you remove one name
from a directory. When you run `cp a.txt b.txt`, you create new data and a new set of attributes,
not two names for one thing. Understanding what a file actually *is* — type, metadata, content —
is what makes the difference between `cp`, `mv`, `ln` and `rm` predictable instead of magical. It
is also the foundation of permissions in module 05.
:::

## Three things share one name

People say "file" for three different layers. Keep them apart and everything in this module makes
sense:

| Layer | What it is | Where you see it |
|---|---|---|
| **Directory entry** | a name mapped to an inode number inside a directory | `ls` shows the name |
| **Inode** (metadata) | type, permissions, owner, size, timestamps, pointers to data | `ls -l`, `stat` |
| **Data** | the bytes a program reads and writes | `cat`, `head`, `less` |

A regular file has all three. A symbolic link has a name and an inode whose "data" is a path. A
directory has a name, an inode, and data blocks holding a table of names and inode numbers. The
kernel glue is the inode, which section 02 opens up.

## File types

UNIX recognises several kinds of file. You do not need to memorise every one, but you must be able
to read the first character of `ls -l`:

| First character | Type | Example |
|---|---|---|
| `-` | regular file | a text document, a program, an image |
| `d` | directory | `/home`, `/etc` |
| `l` | symbolic link | `/bin` on a merged-`/usr` system |
| `c` | character device | `/dev/null`, a terminal `/dev/tty` |
| `b` | block device | a disk partition such as `/dev/sda1` |
| `p` | named pipe (FIFO) | a one-way channel between processes |
| `s` | socket | a network or local IPC endpoint |

"Everything is a file" means these types share the same system-call interface: `open`, `read`,
`write`, `close`. It does not mean a device is a text document. A directory is a file you can open
and read as a binary table, but you cannot `cat` it usefully; the kernel returns `Is a directory`.

:::note "Extensions are a convention, not a rule"
`notes.txt`, `archive.tar.gz` and `photo.jpg` use extensions as a courtesy to humans and desktop
applications. The kernel does not care. A file named `README` can be a PNG image; a file named
`script.txt` can be an executable shell script. Programs that guess from the extension (some
editors, some web servers) are guessing. `file` looks at the **content** instead.
:::

## Attributes: the metadata of a file

Every inode stores a fixed set of attributes. This is what `ls -l` and `stat` report:

| Attribute | Meaning | Changed by |
|---|---|---|
| type | regular, directory, link, device… | creation |
| permissions | read/write/execute for owner, group, others | `chmod`, `umask` at creation |
| link count | how many directory entries point to this inode | `ln`, `rm`, `mkdir` |
| owner (UID) | the user who owns the inode | `chown`, creation |
| group (GID) | the group that owns the inode | `chgrp`, creation |
| size | bytes of content | writes |
| access time (atime) | last read | reads (depending on mount options) |
| modification time (mtime) | last content change | writes, `touch` |
| change time (ctime) | last metadata change | `chmod`, `chown`, writes |

The **mtime** is what `ls -l` shows by default and what `ls -t` sorts by. The **ctime** is not
"creation time": it changes whenever the inode changes, including a permission change that does not
touch the data. Creation time (`btime`) exists on some filesystems but is not portable.

## Identifying a file with `file`

`file` performs a set of tests on the content: it recognises text encodings, checks magic numbers at
the start of binary formats, and reports what it finds. Unlike an extension, this is evidence.

```transcript
$ printf 'hello\n' > note.txt
$ file note.txt
note.txt: ASCII text
$ mkdir dir
$ file dir
dir: directory
$ ln -s note.txt link.txt
$ file link.txt
link.txt: symbolic link to note.txt
$ printf '\000\001\002' > blob.bin
$ file blob.bin
blob.bin: data
```

A small file of arbitrary bytes is reported as `data`; a PNG starts with a known signature and is
reported as `PNG image data`. When a `.jpg` attachment is reported as `data` or `HTML document`,
that mismatch is a clue worth investigating.

## Reading metadata with `stat`

`stat` prints the inode's attributes in a compact, script-friendly way. The `-c` option takes a
format string; `%F` is the type, `%s` the size in bytes, `%n` the name:

```transcript
$ printf 'hello\n' > note.txt
$ stat -c '%F %s %n' note.txt
regular file 6 note.txt
```

Without `-c`, `stat` prints a multi-line block including the inode number, link count, permissions
in octal, and all three timestamps:

```text
$ stat note.txt
  File: note.txt
  Size: 6          Blocks: 8          IO Block: 4096   regular file
Device: 8,1      Inode: 524301      Links: 1
Access: (0644/-rw-r--r--)  Uid: ( 1001/ student)   Gid: ( 1001/ student)
Access: 2026-12-19 09:15:00.000000000 +0000
Modify: 2026-12-19 09:15:00.000000000 +0000
Change: 2026-12-19 09:15:00.000000000 +0000
```

The numbers in the `Device`, `Inode` and time fields are machine-specific, which is why the lab's
verified transcripts use `stat -c '%F %s %n'` and compare inode numbers rather than printing them.

:::tip "`touch` changes times; it also creates"
`touch NAME` sets the access and modification times of an existing file to now — or to a time you
give with `-d` or `-t`. If the file does not exist, `touch` creates an empty regular file. That
second behaviour is why `touch` is the usual way to make a placeholder file.
:::

:::mistake "Judging a file by its extension"
A file named `report.pdf` that contains plain text is a text file. A file named `program` with no
extension may be an executable ELF binary. The kernel and most UNIX tools use content, permissions
and magic numbers, not extensions. Use `file NAME` when the type matters, and never rely on an
extension to decide whether a file is safe to `cat`.
:::

:::gnu "GNU stat vs BSD stat"
GNU `stat -c FORMAT FILE` (Linux) takes lowercase `-c` with `%` specifiers. BSD/macOS `stat` uses
`-f FORMAT` and different specifiers (`%z` for size, `%N` for name), and GNU `stat -c` fails there.
The `ls -l` output and the `file` command are much more portable across both. The lab runs GNU
coreutils.
:::

:::exam "Exam tip — file types and attributes"
A common question is "list the attributes of a file stored in the inode" or "how does the system
know a file is a directory?". Answer with the inode's fixed fields: type, permissions, link count,
owner, group, size, timestamps and pointers to data blocks. The **type** is the first mode field
(`S_IFREG`, `S_IFDIR`, `S_IFLNK`, …), which is what `ls -l` renders as `-`, `d` or `l`. Say that
extensions are a naming convention and not part of the type, and mention `file` as the tool that
inspects content.
:::

:::checkpoint "Check yourself"
1. Name the three layers behind a filename.
2. Which first character in `ls -l` marks a symbolic link? A directory? A regular file?
3. Why is `stat`'s ctime not the creation time?
4. What does `touch` do if its argument does not exist?
5. What does `file` inspect to decide a file's type, and why is that better than an extension?
6. What does `stat -c '%F %s %n'` print for a 6-byte text file called `note.txt`?
:::
