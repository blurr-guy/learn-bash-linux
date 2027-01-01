:::why "Three flags do most of the work — and the order of one letter matters more than beginners expect"
`tar` has dozens of options, but almost every real task is one of three verbs: **create** an
archive (`-c`), **list** its contents (`-t`) or **extract** it (`-x`). A fourth flag decides
whether the archive is compressed, and the letter `f` says "the archive name comes next". Once you
know those pieces and the `-C` and `--exclude` options, you can make backups, unpack software and
inspect suspicious downloads with confidence. Getting the option *order* wrong is the single most
common tar mistake, so we will show the right shapes first.
:::

## The mental model: verb + compression + file

Every `tar` command line has the same anatomy:

```text
tar  -<verb><compression>vf  archive.tar.gz  [inputs or -C destination]
      |     |             |         |
      |     |             |         +-- the archive file name (must follow -f)
      |     |             +------------ v = verbose (optional, prints what it does)
      |     +-------------------------- compression: none, z (gzip), j (bzip2), J (xz)
      +-------------------------------- c create, t list, x extract
```

| Flag | Long form | Meaning |
|---|---|---|
| `-c` | `--create` | create a new archive from the files and directories that follow |
| `-t` | `--list` | list member names in the archive without extracting |
| `-x` | `--extract` | extract members into the current directory or `-C` directory |
| `-f FILE` | `--file=FILE` | read/write the archive named `FILE`; **must be the last bundled flag** because the next word is the filename |
| `-v` | `--verbose` | print each member as it is processed |
| `-z` | `--gzip` | compress/decompress the archive stream with gzip |
| `-j` | `--bzip2` | compress/decompress with bzip2 |
| `-J` | `--xz` | compress/decompress with xz |
| `-C DIR` | `--directory=DIR` | change to `DIR` before adding or extracting (position matters) |
| `--exclude=PATTERN` | | skip files and directories whose names match the pattern |
| `-p` | `--preserve-permissions` | on extract, keep the permissions stored in the archive (default for root; useful for restoring) |
| `-v -v` | | extra-verbose listing (permissions, owner, size, timestamp) |
| `-P` | `--absolute-names` | keep leading `/` in member names — **dangerous**, avoid it |

:::warning "Why `-f` must come last in a bundled option"
`tar` expects the archive filename immediately after the letter `f`. `tar -czf backup.tar.gz dir`
works because `f` is the last letter and `backup.tar.gz` follows. `tar -cfz backup.tar.gz dir`
fails: `tar` reads `z` as the archive name and then treats `backup.tar.gz` as a file to bundle. If
you ever see an archive literally named `z`, this is why. Older sources sometimes write
`tar cf` without a dash (BSD style); GNU tar accepts both `tar -cf` and `tar cf`, but pick one
dash style and stay consistent in scripts.
:::

## Creating an archive

Run `tar` from the **parent** of the directory you want to store, and name the directory with a
relative path:

```transcript
$ mkdir -p project/docs project/cache
$ printf 'lab notes\n' > project/docs/readme.md
$ printf 'temporary\n' > project/cache/a.tmp
$ tar -czvf project.tar.gz --exclude='cache' project
project/
project/docs/
project/docs/readme.md
```

The archive is gzip-compressed because of `z`, is named `project.tar.gz` because of `f`, prints
each member because of `v`, and leaves out `project/cache/` because `--exclude='cache'` matches a
path component. The cached file is not in the archive at all.

If you have ever seen an archive made with `tar -czf backup.tar.gz /srv/project`, you may
recall a warning on standard error:

```text
tar: Removing leading `/' from member names
```

GNU tar deliberately strips the leading `/` (absolute paths are dangerous; see section 03), so the
archive stores `srv/project/...` or `...` depending on how you invoked it. Worse, when you
extract that archive, the files are recreated under the current directory with the stored path
structure — not in `/srv/project`. The reliable way to get the layout you expect is to
`cd` to the parent directory and pass the relative name, exactly as in the transcript.

## Listing without extracting

Listing is the safe way to inspect an archive. It reads names (and with `-v`, metadata) without
writing anything into your filesystem:

```transcript
$ mkdir -p project/docs && printf 'lab notes\n' > project/docs/readme.md
$ tar -czf project.tar.gz project
$ tar -tzf project.tar.gz | sort
project/
project/docs/
project/docs/readme.md
```

Add `-v` to see the columns of metadata stored in the archive. The exact owner and timestamp are
the ones from the files you archived — they are not constants — so an example looks like this:

```text
drwxrwxr-x student/student     0 2026-12-19 09:00 project/
drwxrwxr-x student/student     0 2026-12-19 09:00 project/docs/
-rw-rw-r-- student/student     6 2026-12-19 09:00 project/docs/readme.md
```

The columns are mode, owner/group, size, date and name. Notice that `-t` worked **without `-z`**:
GNU tar detects gzip, bzip2 and xz by looking at the first bytes of the file, so `-t` and `-x`
rarely need a compression flag. When creating, you do need `-z`/`-j`/`-J`.

## Extracting into a directory

By default `tar -xf` extracts into the current directory. That is fine when you are inside an empty
`restore/` directory, but in scripts it is much safer to say exactly where the files should go with
`-C`:

```transcript
$ mkdir -p project/docs restore && printf 'lab notes\n' > project/docs/readme.md && tar -czf project.tar.gz project
$ tar -xf project.tar.gz -C restore
$ find restore -type f | sort
restore/project/docs/readme.md
$ cat restore/project/docs/readme.md
lab notes
```

`-C restore` tells tar to change into `restore` **before** extracting, so the archive's relative
paths land under `restore/`. The destination must already exist; tar will not create it for you.

:::warning "`-C` position matters when creating"
When extracting, put `-C destination` after the archive name (or at the end): `tar -xf a.tar -C out`.
When creating, `-C` changes directory before the following input paths are read:
`tar -czf code.tar.gz -C src project` stores `project/...` from inside `src`, without `src/`
itself. Everything before `-C` and after it can refer to different directories. Keep `-C` as the
last thing before the path it applies to so you always know which side of it a name belongs to.
:::

## Excluding files and directories

`--exclude` takes a pattern and can be repeated. It matches path components, so a simple name like
`cache` excludes every directory or file called `cache` anywhere in the tree, while a pattern with
a slash such as `project/cache` or `*.tmp` is more specific:

```transcript
$ mkdir -p project/docs project/cache && printf 'lab notes\n' > project/docs/readme.md && printf x > project/cache/x && printf t > project/docs/old.tmp
$ tar -czf clean.tar.gz --exclude='*.tmp' --exclude='cache' project
$ tar -tzf clean.tar.gz | sort
project/
project/docs/
project/docs/readme.md
```

Two rules make exclude patterns predictable:

1. **Order of options matters.** `--exclude` applies to the paths that come *after* it on the
   command line. Writing `tar -czf out.tar.gz project --exclude='cache'` often fails to exclude
   anything because `project` was already seen before the exclude option. Put `--exclude` before
   the input path.
2. **Patterns match whole path names by default**, not just the final component. Use `--exclude='*.tmp'`
   for a suffix match, or `--exclude='project/cache'` for a specific directory. Trimming leading
   slashes from patterns is version-dependent; relative input paths avoid the issue.

:::tip "`-p` and permissions"
When you extract as an ordinary user, tar creates files with your default permissions modified by
your `umask`; `-p` tells it to restore the mode bits stored in the archive (owner and group can
only be changed by root, so a normal user still owns the extracted files). For restoring a backup
of a web directory or home directory where executable scripts matter, `tar -xpf backup.tar.gz -C /`
is the classic form. For everyday student archives, plain `-xf` is enough — scripts that need to
stay executable should already have their `x` bit and tar restores the mode for the owner.
:::

## Compression in the same command

`tar` can run the compressor for you with `-z`, `-j` or `-J`:

| Command | Archive format | Typical use |
|---|---|---|
| `tar -cf a.tar dir` | uncompressed tar | fast local bundling, then pipe through any compressor |
| `tar -czf a.tar.gz dir` | gzip | universal default; fast, good compression |
| `tar -cjf a.tar.bz2 dir` | bzip2 | better compression than gzip, slower |
| `tar -cJf a.tar.xz dir` | xz | smallest common archives, slowest |
| `tar -czf - dir \| ssh host 'cat > a.tar.gz'` | streamed | send an archive without a local copy |

The dash `-` after `-f` means **standard output** when creating and **standard input** when
extracting. That is how archives travel through pipes and SSH in one step, a technique you will
see in section 05.

:::mistake "`tar: Refusing to read archive contents from terminal` or a silently empty archive"
If you forget `-f` (or put the archive name in the wrong place), GNU tar sometimes decides you meant
to read an archive from standard input and refuses or produces an error. Common variants:

- `tar -czf project.tar.gz project` is right; `tar -cz project.tar.gz project` fails because `f`
  is missing, so `project.tar.gz` is treated as a file to bundle and `tar` tries to write to the
  terminal (`tar: Refusing to write archive contents to terminal`). Fix: include `f` and put the
  archive name directly after it: `tar -czf project.tar.gz project`.
- `tar -xzf archive.tar.gz restore/` extracts with a `restore/` member filter and writes nothing if
  the archive does not contain a member named `restore/`. `-C restore` is the directory flag; a
  bare path after the archive is a member-name pattern. Fix: create the directory and use
  `tar -xzf archive.tar.gz -C restore`.
- `tar -czf backup.tar.gz backup-src /` bundles the whole system because `/` was added by accident.
  Check the command before pressing Enter, and list the archive afterwards.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Write the tar command that creates `logs.tar.gz` from the directory `logs`.
2. What is the difference between `-C restore` and the argument `restore` after the archive name?
3. Why did `tar -tvf project.tar.gz` work without `-z`?
4. Where must `--exclude='cache'` be placed relative to the directory being archived, and why?
:::
