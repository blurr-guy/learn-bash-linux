:::why "Two links are not the same kind of link"

`cp` makes a second copy; a link makes a second *name*. There are two ways to add a name to data — a
hard link to the same inode and a symbolic link that stores a path — and they behave differently
the moment you delete, move or replace the target. Interviews and exams love predicting which file
still opens after `rm`; real backups and deployments break when you get this wrong. This section
gives you a rule you can check in one command.
:::

## Hard links: two directory entries, one inode

A **hard link** is another directory entry pointing at the **same inode**. The inode holds the
metadata and the list of data blocks; it also has a **link count** (`st_nlink`, shown as the second
field of `ls -l`). Creating a hard link increases that count; removing a name decreases it. The data
is only freed when the count reaches zero *and* no process still has the file open.

```transcript
$ printf 'hello\n' > notes.txt
$ ln notes.txt hard.txt
$ stat -c '%h' notes.txt
2
$ [ notes.txt -ef hard.txt ] && echo "hard link: same inode"
hard link: same inode
$ echo "more" >> hard.txt
$ cat notes.txt
hello
more
```

- `ln TARGET LINKNAME` creates a hard link. The target must exist and both names must live on the
  **same filesystem** (a directory entry cannot point across filesystems).
- Editing through one name is visible through the other: they are the same bytes.
- Removing one name does not remove the data:

```transcript
$ printf 'hello\n' > notes.txt
$ ln notes.txt hard.txt
$ rm notes.txt
$ cat hard.txt
hello
$ stat -c '%h' hard.txt
1
```

- You cannot hard-link a **directory** (the filesystem would no longer be a tree):

```transcript
$ mkdir demo
$ ln demo demo-link 2>/dev/null || echo "refused"
refused
```

- A hard link looks like an ordinary file in `ls -l`: there is no arrow, only the link count (for a
  regular file it is `1`, for a hard-linked file `2`, `3`, …). Permissions and ownership are shared
  because they live in the inode.

## Symbolic links: a file whose content is a path

A **symbolic link** (symlink, soft link) is a separate file with its own inode, whose data is a
*pathname string*. `ls -l` shows it as `name -> target`. Creating one does not check that the
target exists.

```transcript
$ printf 'hello\n' > notes.txt
$ ln -s notes.txt soft.txt
$ readlink soft.txt
notes.txt
$ cat soft.txt
hello
$ rm notes.txt
$ [ -e soft.txt ] && echo "target exists" || echo "soft link is dangling"
soft link is dangling
$ [ -L soft.txt ] && echo "the link itself still exists"
the link itself still exists
```

Key consequences:

- **Dangling link:** after the target is removed, `-e` is false, `-L` is still true, and `cat` fails
  with `No such file or directory`. Creating a new file with the old target name "revives" it.
- **Relative target:** `ln -s docs/guide.md link` stores `docs/guide.md` relative to the directory
  containing `link`, so moving the pair together keeps it working. An absolute target keeps
  pointing at the old path. Prefer relative links inside a project.
- **Replace, don't nest:** `ln -sf newtarget link` updates an existing link. Without `-n`,
  `ln -sf dir newdir` where `newdir` is a symlink to a directory can create the link *inside* the
  target directory: use `ln -sfn`.
- **Symlink to a directory:** `cd link` follows it; `ls -l link` lists the link unless you add a
  trailing slash (`ls -l link/`).
- **Permissions** on a symlink are ignored (always `lrwxrwxrwx`); access is checked against the
  target. Ownership of the link is whoever created it.

## Which one should you use?

| Need | Use | Why |
|---|---|---|
| One data object with several names in the same tree | hard link | no extra space, survives removing any one name |
| A shortcut to a file or directory, possibly across filesystems | symbolic link | works across filesystems and for directories |
| A version alias (`libfoo.so -> libfoo.so.1`) | symbolic link | easy to repoint with `ln -sfn` |
| A link that must survive moving the original? | hard link | symlink stores the old path and breaks |

Comparison commands that help:

| Command | What it tells you |
|---|---|
| `ls -li` | inode number in column 1 and link count in column 3 |
| `stat notes.txt` | inode, link count, type, size, timestamps |
| `[ a -ef b ]` | true when `a` and `b` are the same inode |
| `readlink link` / `readlink -f link` | stored target / fully resolved path |
| `find DIR -samefile FILE` | every hard link to the same inode |
| `find DIR -type l` | symbolic links only |

:::gnu "GNU, BSD and macOS"
`ln -s`, `readlink` and `stat -c` exist on GNU; on macOS `stat -c` is not available (`stat -f` is),
`readlink -f` is missing on older macOS, and `readlink LINK` prints the stored target on both. For a
portable "same file?" test, `[ a -ef b ]` is POSIX. For "physical path" use `cd -P` plus `pwd -P`.
:::

:::exam "Exam tip — predict the result after rm"
A classic question gives three commands (`cp a b`, `ln a c`, `ln -s a d`), removes `a`, then asks
which files still contain the data. Answer with reasons: `b` is an independent copy (survives),
`c` is a hard link to the same inode (survives, link count drops to 1), `d` is a symlink storing the
path `a` (dangling, unless a new `a` appears). Mention that the inode's data is freed when the link
count reaches 0 and no process has it open.
:::

:::checkpoint "Check yourself"
1. How many inodes do a file and its hard link occupy? Its symlink?
2. What does the link count in `ls -l` count for a regular file?
3. After `ln -s data.txt shortcut` and then `mv data.txt archive.txt`, what does `cat shortcut` do?
4. Why can you not hard-link a directory?
5. What is the safer spelling of `ln -sf newdir existing-link-to-a-dir`, and why?
:::
