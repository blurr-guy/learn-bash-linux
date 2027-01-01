:::why "A path is a claim about the shape of a tree; learn to check the shape"
When you inherit a project, a server or a dataset, the first useful thing you can do is draw its
directory map. `tree` and `ls -R` turn a tree into text you can read, and symbolic links explain why
two very different paths can lead to the same bytes. This section is about seeing the structure
instead of guessing at it.
:::

## `tree`: the picture, when it is installed

`tree` prints a directory as an indented diagram. It is not part of POSIX and is not installed
everywhere, so treat it as a convenience, not a dependency. When it is present:

```text
$ tree project
project
├── docs
│   └── readme.txt
└── src
    └── main.c

2 directories, 2 files
```

Useful options:

| Option | Effect |
|---|---|
| `tree -L 2` | stop after two levels |
| `tree -d` | show directories only |
| `tree -a` | include hidden files |
| `tree -h` | show human-readable sizes |
| `tree -F` | append `/`, `*`, `@` like `ls -F` |
| `tree -I 'pattern'` | skip entries matching a pattern |

If `tree` is missing, do not install it just to look at a folder. The portable fallback is
`ls -R`, which every UNIX has.

## `ls -R`: the portable map

`ls -R` walks the tree depth-first and prints each directory as a heading followed by its entries:

```transcript
$ mkdir -p project/src project/docs
$ printf 'x\n' > project/src/main.c
$ printf 'y\n' > project/docs/readme.txt
$ ls -1R project
project:
docs
src

project/docs:
readme.txt

project/src:
main.c
```

Read it as a flattened picture: `project` contains `docs` and `src`; `project/docs` contains
`readme.txt`; `project/src` contains `main.c`. The blank lines separate directories. Because the
output is plain text, you can pipe it into `less` (module 03) or search it later.

:::tip "Limit the depth before you recurse"
`ls -R /` or `tree /` can produce hundreds of thousands of lines and may cross into virtual
filesystems such as `/proc`. Always start with a specific directory and, for `tree`, a depth limit:
`tree -L 2 .`. On a big codebase, `tree -L 1` first, then descend deliberately.
:::

## Symbolic links: paths that point at paths

A **symbolic link** (symlink) is a small file whose contents are another path. When you open the
link, the kernel follows that path and opens the target instead. Symlinks are how modern Linux
keeps `/bin` working after moving the real programs to `/usr/bin`.

```transcript
$ ln -s project/src link
$ ls -l link | awk '{print $1, $9, $10, $11}'
lrwxrwxrwx link -> project/src
$ readlink link
project/src
```

The `l` in the first column says "link"; the arrow and target are part of the `ls -l` display, not
part of the filename. `readlink` prints just the stored target. A trailing slash forces the kernel
to follow the link and treat it as a directory:

```transcript
$ mkdir -p project/src
$ printf 'x\n' > project/src/main.c
$ ln -s project/src link
$ ls -1F link/
main.c
```

Without the slash, `ls -l link` describes the link itself. With the slash, `ls link/` lists the
target directory. This distinction matters for `cp`, `rm` and `find`, which behave differently
depending on whether they follow links.

:::note "Dangling links are legal"
A symlink may point at a path that does not exist. It is then called **dangling** or **broken**.
Creating one is not an error, because the target may appear later (a mount, a generated file, a
deployment). `ls -l` still shows the arrow, but opening the link fails. Module 03 shows how to
detect this with `test -L` and `test -e`.
:::

## The `/bin` → `/usr/bin` link

On a merged-`/usr` system, `/bin` is a symlink to `usr/bin`. That means:

- `/bin/ls` and `/usr/bin/ls` open the same program;
- `ls -l /bin` describes the link, while `ls -l /bin/` lists the target directory;
- deleting `/bin/ls` would delete the target entry, not just a copy, because the directory entry
  lives in `/usr/bin`.

You can confirm the arrangement on your machine without relying on a particular output:

```bash
ls -ld /bin /usr/bin
readlink -f /bin
```

If `readlink -f /bin` prints `/usr/bin`, the link is in place. If it prints `/bin`, your system
keeps a real `/bin` directory (some distributions and containers still do). Both are valid; the FHS
allows either, and the commands you type are the same.

## Trailing slashes, repeated slashes and dot segments

Paths have a few pieces of harmless-looking syntax with real effects:

| Form | Meaning | Watch out for |
|---|---|---|
| `docs` | the entry `docs` in the current directory | could be a file or a directory |
| `docs/` | the directory `docs`, forced | fails if `docs` is a regular file |
| `./docs` | explicitly "here", then `docs` | useful when a name could be confused with an option |
| `a//b` | same as `a/b` on Linux | some network filesystems treat `//` specially |
| `a/./b` | same as `a/b` | harmless but noisy |
| `a/../b` | `b` in the parent of `a` | fails if `a` does not exist, even though `..` looks removable |

That last row surprises people. The kernel resolves `a/..` by entering `a` first, so if `a` is
missing the whole path fails; it does not simplify the string before looking. A tool such as
`realpath -m` can normalise a path without requiring it to exist, which is useful in scripts.

:::warning "The path length limit is real"
Linux limits a single pathname to 4096 bytes including the terminating NUL, and a single filename
component to 255 bytes. Deeply nested build directories can hit the limit. If a command reports
`File name too long`, shorten the path or work from a directory closer to the files.
:::

## Mount points: where other filesystems join the tree

`/mnt` and `/media` are ordinary empty directories used as **mount points**. When a filesystem is
mounted there, its contents appear inside that directory. The original contents of the mount point
are hidden until it is unmounted. This is why a USB stick can appear at `/media/student/USB` and
still be addressed by an ordinary path.

You do not need to mount anything in this lab. The concept matters because it explains why `/home`
can be a separate disk, why `/proc` can be a filesystem that exists only in memory, and why `du`
and `df` answer different questions (module 13).

:::exam "Exam tip — links and the tree"
Questions often ask "what is a symbolic link?" and "what happens if you delete the target?". Answer:
a symbolic link is a separate directory entry whose data is a path to another file; the kernel
follows that path on access. Deleting the target leaves the link in place but dangling, so opening
it fails with `No such file or directory`. Contrast this with a hard link, which is another name
for the same inode and keeps the data alive until the last name is removed (module 03). For the
`/bin` question, say that merged-`/usr` systems replace `/bin` with a symlink to `/usr/bin`, so both
paths resolve to the same programs.
:::

:::checkpoint "Check yourself"
1. What does `ls -R` print between one directory's entries and the next directory's heading?
2. Which command prints a tree diagram, and why should a script not depend on it?
3. What does the `l` in `lrwxrwxrwx` mean?
4. Why does `ls link` differ from `ls link/` when `link` is a symlink to a directory?
5. What is a dangling symlink?
6. What is a mount point, and which two directories are conventionally reserved for mounts?
7. Why can `a/../b` fail even though `..` appears to cancel `a`?
:::
