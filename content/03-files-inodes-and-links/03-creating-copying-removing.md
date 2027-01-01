:::why "`rm` has no undo, and `cp`/`mv` overwrite silently"
The commands in this section are the ones that change your files. They are simple to type and easy
to point at the wrong path. Knowing exactly what each one does — which inode survives, what happens
when the destination exists, why `rmdir` refuses — is what separates a confident user from someone
who is afraid of the terminal or, worse, someone who is not afraid enough.
:::

## `touch`: create an empty file or update times

```text
touch [OPTION]... FILE...
```

If `FILE` exists, `touch` updates its access and modification times to now (without changing its
content). If it does not exist, `touch` creates an empty regular file with your default permissions
(umask applies). Options you will meet:

| Option | Effect |
|---|---|
| `-d '2026-12-19 10:00'` | set the modification time to a chosen date instead of now |
| `-t 202612191000` | same idea with a compact timestamp `[[CC]YY]MMDDhhmm[.ss]` |
| `-a` / `-m` | change only access time / only modification time |
| `-c` | do not create a file if it is missing |

`touch` is safe in a way `>` redirection is not: `touch notes.txt` will not truncate an existing
`notes.txt`, whereas `> notes.txt` empties it immediately.

## `mkdir`: make directories

```text
mkdir [OPTION]... DIRECTORY...
```

`mkdir docs` creates one new directory. With `-p` it creates any missing parents and does **not**
complain if the final directory already exists:

| Command | Result |
|---|---|
| `mkdir a/b/c` | fails if `a` or `a/b` does not exist (`No such file or directory`) |
| `mkdir -p a/b/c` | creates `a`, `a/b` and `a/b/c` as needed; succeeds if `a/b/c` exists |
| `mkdir -v a/b` | prints each directory as it is created |

`-p` is what you want in scripts: it makes the command **idempotent** — running it twice leaves
the same result.

## `cp`: copy

```text
cp [OPTION]... SOURCE... DEST
```

`cp` reads the source data and writes a **new** file at the destination. The new file gets a new
inode, a new link count of 1, a current timestamp unless told otherwise, and your ownership. The
source is untouched.

The destination rules confuse beginners:

| Destination | What happens |
|---|---|
| does not exist | a copy is created with that name |
| exists and is a **file** | it is **overwritten** silently (with your permissions checked) |
| exists and is a **directory** | the copy is created **inside** it with the source's basename |

Useful options:

| Option | Meaning |
|---|---|
| `-i` | interactive: ask before overwriting an existing destination |
| `-n` | no-clobber: never overwrite an existing destination |
| `-u` | copy only if source is newer than destination |
| `-r` or `-R` | recursive: copy directories and their contents |
| `-p` | preserve mode, ownership (if permitted) and timestamps |
| `-a` | archive mode: `-dR --preserve=all`, also preserves symlinks instead of following them |
| `-v` | verbose: print each file copied |
| `-P` | never follow symlinks: copy the link itself |

By default `cp` **follows** symbolic links: copying a link copies the target's data into a regular
file. `cp -a` and `cp -P` preserve the link. This is one of the most commonly examined nuances;
section 05 returns to it.

## `mv`: move or rename

```text
mv [OPTION]... SOURCE... DEST
```

`mv` does two jobs with one command:

- **Rename** a file or directory in the same directory: `mv old.txt new.txt`.
- **Move** it into another directory: `mv report.txt archive/`.

On the same filesystem, `mv` is a **rename**: only the directory entry changes. The inode number,
link count, content and usually the mtime stay the same, and it finishes instantly even for a
gigabyte file. Across filesystems (from `/tmp` to `/home` when they are separate mounts), `mv`
cannot rename, so it copies the data and deletes the source — slower, and the file gets a new
inode.

Like `cp`, `mv` overwrites an existing file destination silently. Use `mv -i` or `mv -n` when the
destination may already exist. Moving a directory into one of its own subdirectories is refused
(`Invalid argument`), because it would detach the directory from the tree.

## `rm` and `rmdir`: remove

```text
rm [OPTION]... FILE...
rmdir [OPTION]... DIRECTORY...
```

`rm` removes **directory entries**. There is no recycle bin and no confirmation unless you ask:

| Command | What it does |
|---|---|
| `rm file` | removes the name; if the link count reaches 0, frees the inode and data |
| `rm -i file` | asks before each removal |
| `rm -r DIR` | removes a directory and everything inside it, recursively |
| `rm -f file` | forces: ignores missing files and never prompts |
| `rm -ri DIR` | recursive with a prompt for each entry |
| `rm -- -weird` | removes a file whose name begins with a dash |
| `rmdir DIR` | removes an **empty** directory only |

`rmdir` refusing a non-empty directory is a safety feature. Use it, not `rm -rf`, when you expect
a directory to be empty:

```transcript
$ mkdir demo
$ touch demo/file.txt
$ ls -1 demo
file.txt
$ rmdir demo 2>/dev/null; echo "status: $?"
status: 1
$ rm demo/file.txt
$ rmdir demo
$ test ! -e demo && echo "gone"
gone
```

If you had removed the redirection, `rmdir` would print
`rmdir: failed to remove 'demo': Directory not empty` and exit with status 1. The message goes to
standard error, not standard output.

### `cp` and `mv` side by side

```transcript
$ mkdir src dst
$ printf 'payload\n' > src/data.txt
$ cp src/data.txt dst/
$ mv src/data.txt dst/renamed.txt
$ ls -1 dst
data.txt
renamed.txt
$ ls -1 src
$ rmdir src
```

`cp src/data.txt dst/` created `dst/data.txt`; the source remained. `mv src/data.txt dst/renamed.txt`
renamed and moved the original into `dst`; `src` is now empty, which is why `rmdir src` succeeds.

:::mistake "The rmdir error, and the three `rm` traps"
- **`rmdir` on a non-empty directory** fails with `Directory not empty`. That is correct behaviour.
  Inspect the contents (`ls -A DIR`), remove them deliberately, then `rmdir`. Do not reflexively
  switch to `rm -rf` — that is how whole projects disappear.
- **`rm -rf $DIR/` with an empty `DIR`** becomes `rm -rf /` if the variable is unset or the slash is
  mistyped. Never put a variable directly next to a leading slash in a destructive command; check
  it is set and non-empty first (module 08 and 19).
- **A file named `-rf`** is interpreted by `rm` as options. Use `rm -- -rf` or `rm ./-rf`.

Also remember that many desktop shells alias `rm` to `rm -i`. In a script or a `bash --noprofile`
session the alias is absent, so `rm` will not ask. Never rely on an interactive alias for safety.
:::

:::tip "A safe deletion routine"
Before removing anything you did not create in the last minute:

1. `pwd` — confirm the directory.
2. `ls -ld PATH` — confirm the path is what you think (file or directory).
3. `ls -A PATH` if it is a directory — see what is inside.
4. Quote the path: `rm -r -- "build/tmp"`.
5. Prefer `rmdir` for directories you expect to be empty.
6. Never use `-f` until the command is already known to work without it.
:::

:::gnu "GNU vs BSD `cp`, `mv`, `rm`"
`-i`, `-r`, `-f`, `--` are portable. GNU `cp -a` and BSD `cp -a` both mean archive mode, but BSD
uses `-R` where older scripts say `-r`; both accept `-R` for directories. GNU supports `mv -t DIR
FILES...` (target directory first); BSD does not. Keep to `mv FILES... DIR` when portability matters.
:::

:::exam "Exam tip — describe the inode effect, not just the syntax"
A strong answer to "what is the difference between `cp` and `mv`?" mentions both the user view and
the inode view: `cp` creates a new file with a new inode and leaves the source; `mv` within one
filesystem only renames a directory entry, so the inode is preserved and no data is copied; across
filesystems `mv` falls back to copy plus delete. For `rm` versus `rmdir`, say `rmdir` removes only
an empty directory and refuses otherwise, while `rm -r` removes contents recursively. Mention that
a deleted file's data stays on disk until the inode's link count is zero and no process holds it
open.
:::

:::checkpoint "Check yourself"
1. What is the difference between `mkdir a/b/c` and `mkdir -p a/b/c`?
2. What happens when `cp a.txt b.txt` runs and `b.txt` already exists?
3. Why is `mv bigfile /other/dir` instant on one filesystem but slow across two?
4. What error does `rmdir` give on a non-empty directory, and why is that useful?
5. Which options make `rm` recursive, and which make it silent about missing files?
6. How do you remove a file literally named `-rf`?
7. Does `cp link out` copy the symbolic link or the file it points to? How do you preserve the link?
:::
