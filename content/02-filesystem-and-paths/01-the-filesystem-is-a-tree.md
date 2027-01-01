:::why "Every file has exactly one address, and it starts at /"
When a program cannot find a file, nine times out of ten the file exists and you named it from
the wrong place. "Wrong place" is not vague: UNIX has one tree, one root, and one rule for writing
a route from the root to any file. Once you can read that route, `No such file or directory` turns
from a mystery into a statement about where the shell was standing. This section builds the mental
model that `cd`, `ls` and every later path in the lab depends on.
:::

## The filesystem is an inverted tree

Think of the filesystem as a tree drawn upside down. The **root** is at the top and is written as a
single slash: `/`. From the root, **directories** branch downwards. A directory can contain files
and other directories. A file at the end of a branch is a **leaf**: it holds data and cannot contain
anything else.

```text
/                         the root directory
├── etc/                  configuration files
├── home/
│   └── student/          one user's home directory
│       ├── notes.txt
│       └── projects/
│           └── main.c
├── tmp/
└── usr/
    └── bin/
```

Two words are easy to mix up:

| Word | Meaning |
|---|---|
| **directory** | a container that maps names to files and other directories |
| **folder** | the desktop word for a directory; it means the same thing in this lab |

The tree has no drive letters. There is no `C:` and no `D:`. A second disk, a USB stick or a network
share is **mounted** onto some existing directory, so it appears as another branch of the same tree.
That is why a server can have one `/` even with five physical disks attached.

:::story "Why one tree instead of drives"
Early personal computers gave each disk its own letter, so moving a file between disks meant
copying it. UNIX instead grafts every new filesystem onto a directory of the one tree. Programs
only ever deal with paths; they do not need to know which disk a path lives on. The price is that
you must know *where* the disk was mounted, which is why `/mnt` and `/media` exist.
:::

## Paths are routes, not names

A **path** is the route from some starting directory to a file. The separator is always the forward
slash `/`, never the backslash `\` that Windows uses. A path is made of **components** separated by
slashes:

```text
/home/student/projects/main.c
└──┬──┘└──┬──┘└───┬───┘└──┬──┘
  home  student  projects  main.c
```

Read it left to right: start at the root, enter `home`, enter `student`, enter `projects`, and take
the file `main.c`. The last component is the **basename**; everything before it is the **directory
part**. The basename of `/home/student/projects/main.c` is `main.c`, and its directory part is
`/home/student/projects`.

The same file can be named by many paths, because you can start the route from different places.
`/home/student/projects/main.c` and `projects/main.c` (typed while standing in `/home/student`) reach
the same bytes. That is the whole difference between an **absolute** and a **relative** path, and
section 03 makes it precise.

:::note "What a filename may contain"
On Linux almost any byte is legal in a filename except `/` (the separator) and the NUL byte. Spaces,
apostrophes, `*`, `?`, leading dashes and non-ASCII letters are all allowed. They are not special to
the filesystem; they are special to the *shell*, which is why module 04 spends a whole chapter on
quoting and globbing. Keep names simple when you can, and quote them when you cannot.
:::

## Directories are files too

UNIX deliberately treats a directory as a special kind of file whose contents are a table of names
and references. That idea — **everything is a file** — is why the same commands work on ordinary
files, devices and even process information:

| Path | What it looks like | What it really is |
|---|---|---|
| `/etc/passwd` | a text file | the user account database |
| `/dev/null` | a file you can write to | a device that discards every byte |
| `/proc/cpuinfo` | a text file | a live view produced by the kernel |
| `/tmp` | a directory | a directory on a writable filesystem |

You do not need the kernel internals yet. The practical consequence is that `ls`, `cat` and `cp`
have a consistent interface: if it has a path, a tool can probably operate on it.

## Building a tree by hand

You can see the shape for yourself. The following block creates two directories and one file, then
asks `ls` to list the result recursively. `-1` means one entry per line and `-R` means recurse into
subdirectories.

```transcript
$ mkdir -p reports/2026
$ printf 'draft\n' > reports/2026/q1.txt
$ ls -1R reports
reports:
2026

reports/2026:
q1.txt
```

The blank line separates one directory's listing from the next. `ls -R` prints the directory name,
a colon, its entries, then repeats for every subdirectory. This is the plain-text equivalent of the
tree picture above.

Add a file at the top and list just that level:

```transcript
$ mkdir -p reports/2026
$ printf 'notes\n' > README.txt
$ ls -1
README.txt
reports
```

`README.txt` comes before `reports` because the default sort is by name and uppercase letters sort
before lowercase ones in the C locale. Sorting is a display choice, not part of the filesystem.

:::tip "Draw the tree before you type the path"
When a path fails, do not guess repeatedly. Run `pwd` to see where you are, then `ls` one component
at a time: `ls`, `ls reports`, `ls reports/2026`. You will find the broken component in seconds.
:::

## The root is not your home

Beginners often say "the root" for two different things:

- **the root directory** `/` — the top of the whole filesystem;
- **the root user** — the administrator account, whose home directory is `/root`.

They are unrelated. An ordinary user can list `/` (though some subdirectories are protected), and
being in `/` does not make you an administrator. The `#` prompt character, not the directory, tells
you that you are the root user.

:::exam "Exam tip — the tree and the root"
A typical question asks you to "explain the UNIX file system structure" or to "define root
directory". Answer with three points: (1) UNIX uses a single hierarchical tree; (2) the tree begins
at `/`, called the root directory; (3) every file is reached by exactly one path through that tree,
and additional filesystems are mounted onto directories rather than given drive letters. Add that
directories are themselves files containing name-to-file mappings if the question asks for depth.
:::

:::checkpoint "Check yourself"
1. What is the root directory called, and how is it written?
2. In `/var/log/app.log`, what is the basename and what is the directory part?
3. Why does UNIX not need drive letters such as `C:`?
4. Is `/` the same thing as the root user's home directory?
5. What do `-1` and `-R` change about `ls` output?
:::
