:::why "One file is easier to copy, store and send than a thousand"
A real project is not one file: it is a directory tree of code, configuration, data, subdirectories
and hidden files. Copying that tree file by file is slow, easy to get wrong, and loses the structure
as soon as you move between machines. A **backup** or a **software release** is almost always
delivered as a single archive, often compressed and then checked with a checksum. If you understand
how archives are built, listed and unpacked, you can move any directory safely — and you can spot
a dangerous archive before it writes outside your working directory.
:::

## Archiving and compression are two different jobs

Beginners use "zip" for everything, but UNIX keeps the two ideas separate:

| Job | Question it answers | Typical tools | What it does to a directory tree |
|---|---|---|---|
| **Archiving** | How do I bundle many files and directories into one file? | `tar`, `cpio`, `zip` (does both) | Builds one container that records names, paths, permissions, sizes and timestamps |
| **Compression** | How do I make a byte stream smaller? | `gzip`, `bzip2`, `xz`, `zstd` | Shrinks bytes; it knows nothing about directories or file boundaries |

`tar` (from **t**ape **ar**chive) only bundles. On its own `tar -cf backup.tar project` produces a
plain container that is usually *larger* than the files' total size because of per-file headers and
block padding. To make it smaller you either pipe it through a compressor or let `tar` do it with
`-z`, `-j` or `-J`. `gzip` only compresses a single stream, so a directory cannot be given to `gzip`
directly — that is exactly why `tar` and `gzip` are so often paired.

:::note "The name tells you the layering"
`project.tar` = an archive. `project.tar.gz` = a gzipped tar archive. `project.tgz` is the same
thing under a shorter name. `project.tar.bz2` uses bzip2, `project.tar.xz` uses xz. A plain
`report.txt.gz` is **not** an archive: it is one file that has been compressed and can be read
back only with a decompressor. The double extension is a useful convention, not magic — the tools
sniff the content, not the name.
:::

## Why not just zip everything?

The `zip` format is fine and is the standard on Windows, but it has different trade-offs:

- `zip` compresses each member file independently, so you can extract one file without unpacking
  everything. `tar.gz` compresses the whole stream at once, which usually compresses better but
  must be decompressed from the start.
- A `tar` archive records UNIX ownership, permissions, symbolic links and hard links faithfully;
  `zip` stores a subset of that metadata and by default does not preserve UNIX ownership the same way.
- On UNIX servers, `tar` is already installed everywhere and is the usual format for source releases
  and backups. That is why the command line is built around `tar`, `gzip`, `bzip2` and
  `xz`, with `zip`/`unzip` as the interoperable alternative.

## What is actually inside a tar file?

A tar file is a sequence of blocks. Each member has a header (name, mode, owner, group, size,
modification time, type, checksum) followed by the file's bytes, padded to a multiple of 512 bytes.
The end of the archive is marked by two zero blocks. The format is intentionally simple — it was
designed for magnetic tape drives in the 1970s — and that simplicity is why it is still readable
forty years later.

You do not need to memorise the block layout for the exam, but the header explains several things
you will notice in practice:

- Names are stored **as you gave them** to `tar`: `tar -cf a.tar project` stores `project/...`,
  while `tar -cf a.tar /srv/project` tries to store an absolute path (and GNU tar warns
  and strips the leading slash unless you force it).
- Extracting an archive created in one directory recreates the stored paths *relative to where you
  run* `tar -x`, which is why extracting in the wrong place scatters files.
- Timestamps, owner names and permissions stored in the header come from the original files, so
  two archives of identical content created a second apart are **not byte-for-byte identical**.
  That is why this lab checks archive *contents* rather than raw archive bytes.

## A first archive

Here is the whole idea in one verified session. We create a small directory tree, bundle it with
`tar`, and list what the archive contains. Nothing has been compressed yet.

```transcript
$ mkdir -p project/docs
$ printf '# Lab project\n' > project/docs/readme.md
$ printf 'notes\n' > project/docs/notes.txt
$ tar -cf project.tar project
$ tar -tf project.tar | sort
project/
project/docs/
project/docs/notes.txt
project/docs/readme.md
```

Three things to notice:

1. Output of `tar -cf` was silent. On UNIX, **no news is good news**: a command that succeeded
   prints nothing unless you ask for verbosity (`-v`).
2. The archive contains **directory entries** as well as files (`project/`, `project/docs/`), which
   is why their names end in a slash in the listing. Extracting it will recreate the directories.
3. `tar -tf` prints the member names stored in the archive (piped through `sort` here so the
   order is predictable). Add `-v` to see permissions, owner, size and modification time —
   those values are machine- and time-specific.

:::tip "Name the archive with a pattern that tells you both layers"
Use `name.tar` for an uncompressed bundle, `name.tar.gz` for gzip, `name.tar.bz2` for bzip2 and
`name.tar.xz` for xz. Your future self (and the person who has to restore your backup at 3 a.m.)
will know how to open it before even running `file`.
:::

## The moving parts of an archive workflow

Every archive task in this module is one of these five operations:

| Stage | Command to remember | Safe habit |
|---|---|---|
| **Create** | `tar -cf archive.tar source` | run from the parent directory and pass a relative path |
| **List** | `tar -tf archive.tar` | always inspect before extracting |
| **Extract** | `tar -xf archive.tar -C destination` | extract into an empty directory you control |
| **Compress / decompress** | `gzip`, `gunzip`, `bzip2`, `xz` | keep the original when you are unsure (`-k` or `-c`) |
| **Verify** | `sha256sum`, `gzip -t`, `tar -tf` | prove the bytes arrived intact before deleting the source |

The next sections take each stage in turn, add compression, and end with the transfer tools that
move the archive to another machine.

:::story "Why tape shaped tar's quirks"
Early UNIX machines wrote backups to sequential magnetic tape. A tape cannot seek backwards
cheaply, so the archive had to be a single stream: here is a header, here are the bytes, repeat,
end-of-archive marker. That design is why `tar` writes directories and files one after another, why
compressing the whole stream with gzip works so well, and why old tar archives cannot be edited in
place — you create a new archive rather than modifying one in the middle. GNU tar has options to
delete or append members, but the reliable habit remains: build a fresh archive from the source tree.
:::

:::exam "Exam tip — archiving vs compression"
A very common short-answer question is *"Differentiate archiving and compression"* or *"Why is
`tar -czf` preferred over `gzip` alone for backing up a directory?"* Answer with the two-job
vocabulary: `tar` bundles many files and directories into one container preserving names, paths and
metadata; `gzip` compresses one stream and cannot bundle a directory by itself. Combining them
(`tar -czf`) first bundles, then compresses. Mention that `zip` performs both jobs in one tool but
`tar` is the standard UNIX archiver.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What does `tar` do that `gzip` cannot do alone?
2. What do the extensions `.tar`, `.tar.gz` and `.gz` each tell you?
3. Why are two archives of the same files rarely byte-for-byte identical?
4. In the transcript above, why does `project/` appear as an entry in the archive?
:::
