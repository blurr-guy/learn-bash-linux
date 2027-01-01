:::why "An archive is executable content until you inspect it"
Extracting an archive is not like opening a text file: every member name in it becomes a path on
your disk, every mode bit becomes a permission, and symlinks can point anywhere. A carelessly
extracted archive can overwrite files in your home directory, scatter hundreds of members into the
current folder, or — on older or less careful tools — write outside the destination through `../`
or an absolute path. At the same time, single-file compressors (`gzip`, `bzip2`, `xz`) and `zip`
are the tools you will use every week for logs, downloads and exchanging documents. This section
teaches the safe habits and the everyday compressors together.
:::

## Inspect before you extract

The rule is simple: **list first, extract second, into an empty directory**. Three quick checks
catch almost every problem:

```bash
tar -tzf unknown.tar.gz | head -n 40          # what is in it?
tar -tzf unknown.tar.gz | grep -E '(^/|(^|/)\.\.(/|$))'   # absolute or parent-traversal names?
tar -tzf unknown.tar.gz | awk -F/ '{print $1}' | sort -u  # how many top-level entries?
```

- If the first check shows paths beginning with `../` or `/`, stop. Those are **path traversal**
  names: extracting them could write outside the destination directory.
- If the third check shows thousands of unrelated top-level names, the archive was probably built
  without a parent directory ("tarbomb") and will explode files into your current directory. Either
  extract it into a fresh directory (`mkdir unpack && tar -xf bomb.tar -C unpack`) or strip the
  first component with `--strip-components=1`.
- If listing shows symbolic links, check where they point before trusting the archive. A link such
  as `docs -> /etc` followed by a member `docs/passwd` can trick an extractor into writing through
  the link. GNU tar has protections for many of these cases, but inspection is your first line of
  defence.

Here is what a malicious archive looks like from the inside. We build one safely in a scratch
directory with `--transform` (which rewrites member names as tar writes them), then inspect it:

```transcript
$ mkdir inner
$ printf 'pwn\n' > inner/escape.txt
$ tar -czf evil.tar.gz --transform='s|^|../|' -C inner escape.txt 2>/dev/null
$ tar -tzf evil.tar.gz
../escape.txt
$ tar -tzf evil.tar.gz | grep -E '(^/|(^|/)\.\.(/|$))' && echo "REFUSE"
../escape.txt
REFUSE
```

The same trick with a leading slash (`--transform='s|^|/|'`) produces `/escape.txt`. When tar
*creates* an archive it warns `Removing leading '../' from member names` on standard error (we
silenced that in the transcript so only the listing is shown); when it *extracts* an archive with
`..` members, modern GNU tar refuses with `Member name contains '..'`. Older tar implementations and
some GUI unarchivers have not always been so careful, so never rely on the extractor alone. An
archive that contains such names is either broken or hostile: refuse it and ask where it came from.

## The safe extraction recipe

```bash
mkdir -p restore                                # an empty directory you own
tar -tf backup.tar.gz | head                    # 1. inspect
tar -xzf backup.tar.gz -C restore               # 2. extract inside it
find restore -type f | head                     # 3. verify the result
```

- **Use `-C DIR`** so the archive cannot scatter files into your working directory.
- **Prefer a relative archive path**, or use `-P` only if you truly intend to restore absolute
  paths as root (almost never). Without `-P`, GNU tar strips leading `/` and `..` from member names
  and warns.
- **Extract as an ordinary user**, not root. Root extraction can overwrite system files and
  preserve arbitrary owners. When you do restore as root, add `--no-same-owner` so files belong to
  root instead of whatever numeric UID was stored by the archive's creator.
- **Use `-p`** when permissions must be preserved exactly (for example restoring executable scripts
  in a server backup). Ordinary archives restore the owner's execute bit anyway.
- **Keep the archive until you have verified the extraction**, then delete it when you no longer
  need it.

:::mistake "The tarbomb and the wrong-directory extraction"
`tar -xf release.tar.gz` in your home directory where `release.tar.gz` has no top-level folder
drops `Makefile`, `src/`, `README`, `configure` and dozens of other files directly into `~`.
Your prompt looks fine until you run `ls`. The fix is always the same: create a directory first and
point `-C` at it (`mkdir release && tar -xf release.tar.gz -C release`), or list the members and use
`--strip-components=1` if the archive has a single wrapper directory you want to remove. If you
already extracted accidentally, list the members and remove only the ones the archive owned; that
is much easier if you prevented the mess in the first place.
:::

## Single-file compression: gzip, bzip2, xz

`gzip`, `bzip2` and `xz` compress **one file at a time** (or one stream). They add a suffix
(`.gz`, `.bz2`, `.xz`), replace the original by default, and restore it with `-d` or a dedicated
decompressor. They cannot archive a directory; `gzip: dir is a directory -- ignored` tells you that
you forgot to bundle first.

```transcript
$ printf 'alpha\nbeta\ngamma\n' > note.txt
$ gzip note.txt
$ ls
note.txt.gz
$ zcat note.txt.gz
alpha
beta
gamma
$ gunzip note.txt.gz
$ ls
note.txt
$ gzip -c note.txt > keep.gz
$ ls
keep.gz
note.txt
```

What happened step by step:

- `gzip note.txt` compressed the file and **removed** the original, leaving `note.txt.gz`. That is
  the default for all three compressors (unless you pass `-k` / `--keep`).
- `zcat` decompresses to standard output, which is ideal for peeking into a log without creating a
  file again: `zcat app.log.gz | grep ERROR`.
- `gunzip note.txt.gz` (same as `gzip -d`) restored `note.txt` and removed the `.gz`.
- `gzip -c note.txt > keep.gz` wrote the compressed stream to stdout and redirected it, so the
  original stayed untouched. `gzip -k note.txt` does the same in one step on modern gzip.

The same pattern works for the other two compressors:

| Compressor | Compress | Decompress in place | Decompress to stdout | Suffix | Notes |
|---|---|---|---|---|---|
| **gzip** | `gzip file` | `gunzip file.gz` or `gzip -d file.gz` | `zcat file.gz` / `gzip -dc` | `.gz` | fastest; universal default; `-1` fast … `-9` small |
| **bzip2** | `bzip2 file` | `bunzip2 file.bz2` or `bzip2 -d` | `bzcat file.bz2` / `bzip2 -dc` | `.bz2` | usually smaller than gzip, slower; block-sorting |
| **xz** | `xz file` | `unxz file.xz` or `xz -d` | `xzcat file.xz` / `xz -dc` | `.xz` | usually smallest, slowest, more memory; LZMA2 |

All three accept `-k` to keep the original, `-c` to write to stdout, `-d` to decompress, `-t` to
test integrity without producing output, and `-1` … `-9` to trade speed for size. On a log file,
try `gzip -k app.log` first; use `xz -k` when the file will be stored for a long time and space
matters more than a few seconds of CPU.

:::note "You cannot compress compressed data usefully twice"
Running `gzip` on a `.gz`, `.zip` or `.jpg` file almost never makes it smaller and typically wastes
time. Worse, compressing a `.tar.gz` with `gzip` again creates a `.tar.gz.gz` that needs two
decompression steps. Check the extension and use `tar -tzf`/`gunzip -t`/`xz -t`/`bzip2 -t` to test
before you invent a double-wrapped file.
:::

## The zip family: zip and unzip

`zip` is an archiver *and* compressor in one program. It is the right choice when you exchange
files with Windows users or when you need to extract one member from a large bundle without
unpacking everything.

```transcript
$ mkdir -p src/sub
$ printf 'one\n' > src/a.txt
$ printf 'two\n' > src/sub/b.txt
$ zip -qr bundle.zip src
$ unzip -Z1 bundle.zip | sort
src/
src/a.txt
src/sub/
src/sub/b.txt
$ unzip -q bundle.zip -d out
$ find out -type f | sort
out/src/a.txt
out/src/sub/b.txt
```

| Task | Command | Notes |
|---|---|---|
| create an archive of a directory | `zip -r bundle.zip dir` | `-r` is **required** for directories; without it zip only stores the empty directory entry |
| quiet output | `zip -qr bundle.zip dir` | useful in scripts; the default output includes compression percentages |
| list members | `unzip -Z1 bundle.zip` or `unzip -l bundle.zip` | `-Z1` prints bare names, `-l` prints a formatted table with sizes and dates |
| extract into a directory | `unzip -q bundle.zip -d out` | `-d` takes the destination; `-q` quiet |
| extract one member | `unzip -q bundle.zip 'src/a.txt' -d out` | handy for big downloads |
| test without extracting | `unzip -t bundle.zip` | prints `No errors detected in compressed data` on success |
| exclude files | `zip -qr bundle.zip dir -x '*.tmp'` | pattern comes after the file list with `-x` |

Unlike `tar`, `zip` stores each file compressed individually, so `unzip -l` can show sizes and
dates, and extracting one member does not require reading the entire archive. The price is usually
slightly larger files and weaker preservation of UNIX ownership and links. On Linux, `zip` infamously
prints `zip error: Nothing to do!` if you forget `-r` or if the archive name is also inside the
directory being archived; pass the directory as an argument after the archive name.

:::gnu "GNU vs BSD — compression and tar flags"
On Linux (GNU tar) `-z`, `-j` and `-J` choose gzip, bzip2 and xz, and `--exclude` patterns are
powerful GNU extensions. macOS uses BSD tar, which understands `-z` and `-j` and reads xz in recent
versions, but has its own `--exclude` syntax (`--exclude PATTERN`) and fewer GNU long options. The
single-file compressors are essentially the same everywhere (macOS ships `gzip`, `bzip2`, `xz` and
`zip`/`unzip`). When a tar command from a tutorial fails on macOS, check the tar implementation
before assuming your archive is corrupt. `tar --version` tells you which one you have.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Which two member-name patterns must make you refuse to extract an archive?
2. Why is `tar -xf archive.tar.gz -C restore` safer than plain `tar -xf archive.tar.gz` inside `~`?
3. What does `gzip note.txt` leave behind, and how do you read it without recreating the original?
4. Why is `zip bundle.zip dir` wrong for a directory, and what does `-r` change?
5. How do you test a `.gz`, `.bz2` or `.xz` file without producing output?
:::
