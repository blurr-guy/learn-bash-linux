:::why "One wrong letter turns a backup into an afternoon of recovery"
Most archive disasters are not caused by broken tools; they are caused by a misplaced `f`, a missing
`-r`, an unquoted variable, a forgotten `--dry-run` or extracting an archive in the wrong directory.
This section collects the errors you will actually see, the exact wording of the messages, the
fixes, and a compact cheat sheet for revision. The self-test at the end mixes questions from all
five sections; answers follow underneath.
:::

## Ten mistakes that catch everyone

| # | What people type | What happens | Fix |
|---:|---|---|---|
| 1 | `tar -cz project.tar.gz project` | `tar: Refusing to write archive contents to terminal` or a broken archive because `f` is missing | Put `f` last and the archive name right after: `tar -czf project.tar.gz project` |
| 2 | `tar -cfz project.tar.gz project` | `z` is taken as the archive filename; a file named `z` appears and compression never happens | `f` must be the **last** letter before the archive name: `tar -czf project.tar.gz project` |
| 3 | `tar -xzf archive.tar.gz restore/` | Nothing extracted (or only members matching `restore/`), because a bare path is a member filter | Create the directory and use `-C restore`: `tar -xzf archive.tar.gz -C restore` |
| 4 | `tar -xzf unknown.tar.gz` inside `~` | Archive members spill into your home directory (a "tarbomb") or overwrite files | `tar -tzf unknown.tar.gz` first, then `mkdir unpack && tar -xzf unknown.tar.gz -C unpack` |
| 5 | `tar -czf out.tar.gz /srv/project` | `tar: Removing leading '/' from member names`; the archive stores `srv/project/...` and extraction creates that whole path under the current directory | `cd /srv` and archive the relative name: `tar -czf out.tar.gz project` |
| 6 | `tar -czf out.tar.gz project --exclude='cache'` | `cache` is still in the archive; the exclude came after the path it should filter | Put `--exclude` **before** the source path: `tar -czf out.tar.gz --exclude='cache' project` |
| 7 | `gzip app.log` then `cat app.log` | `cat: app.log: No such file or directory` — `gzip` replaced the file with `app.log.gz` | Use `zcat app.log.gz`, or next time `gzip -k app.log` / `gzip -c app.log > app.log.gz` |
| 8 | `gzip project/` | `gzip: project/ is a directory -- ignored` — gzip compresses streams, not directories | Bundle first: `tar -czf project.tar.gz project` |
| 9 | `zip bundle.zip dir` | Only the directory entry is stored, or `zip error: Nothing to do!`; files are missing from the archive | Add recursive mode: `zip -qr bundle.zip dir` |
| 10 | `rsync -a --delete src/ server:/srv/app/` without `--dry-run` | If `src/` is empty or the wrong path, the server copy is wiped | Always run `--dry-run` first and read the file list; check trailing slash semantics |

:::mistake "Real error messages decoded"
- **`tar: Removing leading '/' from member names` / `Removing leading '../'`** — GNU tar stripped a
  dangerous prefix while creating or reading the archive. The archive exists but paths changed; for
  extraction this is a warning that the archive had absolute or parent paths. Fix the creation
  command to use a relative path from the parent directory, and refuse suspicious archives.
- **`tar: Member name contains '..'` / `Exiting with failure status due to previous errors`** —
  modern GNU tar refused to extract a path-traversal member (good). Do not work around it with
  `-P`; inspect the archive and get a trustworthy copy.
- **`gzip: file.gz: not in gzip format`** — the file is not gzip at all (often HTML from a failed
  download, or a tar renamed by hand). Check with `file file.gz`; use `curl --fail` and verify
  checksums when downloading.
- **`gzip: file.gz: unexpected end of file`** — truncated download/transfer. Test with `gzip -t`;
  re-download with `curl -C -` / `wget -c` and verify with `sha256sum -c`.
- **`sha256sum: WARNING: 1 computed checksum did NOT match`** — the manifest and file disagree.
  Look at the `FAILED` line; check you are in the directory the manifest was created for. Do not
  delete the manifest until you know which copy is correct.
- **`rsync: [sender] change_dir ... failed: No such file or directory (2)`** — a typo in the source
  or remote path. With `--delete` and a wrong source directory, never continue; rsync exits before
  deleting when the source is missing, but always check the dry run.
- **`unzip: cannot find or open bundle.zip`** — wrong directory or the archive was never created
  because `zip -q bundle.zip dir` stored nothing; check with `ls` and recreate with `-r`.
:::

## Cheat sheet

### 1. tar in five shapes

| Goal | Command |
|---|---|
| create uncompressed archive | `tar -cf backup.tar dir` |
| create gzip / bzip2 / xz archive | `tar -czf backup.tar.gz dir` · `tar -cjf backup.tar.bz2 dir` · `tar -cJf backup.tar.xz dir` |
| verbose create | `tar -czvf backup.tar.gz dir` |
| list members | `tar -tf backup.tar.gz` (auto-detects compression) |
| list metadata | `tar -tvf backup.tar.gz` |
| extract into a directory | `mkdir out && tar -xzf backup.tar.gz -C out` |
| extract with stored permissions | `tar -xpf backup.tar.gz -C out` |
| exclude cache / pattern | `tar -czf backup.tar.gz --exclude='cache' --exclude='*.tmp' dir` |
| store from another directory | `tar -czf out.tar.gz -C /srv project` |
| extract after stripping one wrapper dir | `tar -xzf out.tar.gz --strip-components=1 -C dest` |
| stream to stdout | `tar -czf - dir > out.tar.gz` |

### 2. Single-file compressors

| Goal | gzip | bzip2 | xz |
|---|---|---|---|
| compress (removes original) | `gzip file` | `bzip2 file` | `xz file` |
| compress but keep original | `gzip -k file` | `bzip2 -k file` | `xz -k file` |
| decompress (removes archive) | `gunzip file.gz` | `bunzip2 file.bz2` | `unxz file.xz` |
| decompress, keep archive | `gunzip -k file.gz` | `bunzip2 -k file.bz2` | `unxz -k file.xz` |
| print decompressed to stdout | `zcat file.gz` | `bzcat file.bz2` | `xzcat file.xz` |
| test integrity | `gzip -t file.gz` | `bzip2 -t file.bz2` | `xz -t file.xz` |
| write to stdout / choose level | `gzip -c file > x.gz` · `-1`…`-9` | `bzip2 -c file > x.bz2` · `-1`…`-9` | `xz -c file > x.xz` · `-0`…`-9` |

### 3. zip and unzip

| Goal | Command |
|---|---|
| zip a directory recursively, quietly | `zip -qr bundle.zip dir` |
| exclude a pattern | `zip -qr bundle.zip dir -x '*.tmp'` |
| list bare member names | `unzip -Z1 bundle.zip` |
| list with sizes and dates | `unzip -l bundle.zip` |
| extract into a directory | `unzip -q bundle.zip -d out` |
| extract one member | `unzip -q bundle.zip 'dir/file.txt' -d out` |
| test without extracting | `unzip -t bundle.zip` |

### 4. Integrity and verification

| Goal | Command |
|---|---|
| SHA-256 digest of a file | `sha256sum file` |
| MD5 digest (legacy, not security) | `md5sum file` |
| write a manifest | `sha256sum a b > SHA256SUMS` |
| verify a manifest | `sha256sum -c SHA256SUMS` |
| check one expected hash | `echo '<hash>  file' \| sha256sum -c -` |
| byte-for-byte compare two files | `cmp a b` (silent, status 0 if equal) |
| recursive content compare | `diff -r dirA dirB` |
| test archive formats | `gzip -t f.gz` · `bzip2 -t f.bz2` · `xz -t f.xz` · `tar -tf f.tar >/dev/null` · `unzip -t f.zip` |

### 5. Transfer and download quick reference

| Goal | Command |
|---|---|
| curl save with remote name | `curl -fLO https://host/file.tar.gz` |
| curl save with chosen name | `curl -fL -o local.tar.gz https://host/file.tar.gz` |
| curl resume / headers / retry | `curl -C - -O URL` · `curl -I URL` · `curl --retry 3 URL` |
| curl custom header | `curl -H 'Accept: application/json' URL` |
| wget save with remote name | `wget URL` |
| wget save with chosen name | `wget -O local.tar.gz URL` |
| wget resume / retries / timeout | `wget -c URL` · `wget --tries=3 --timeout=10 URL` |
| copy file to server | `scp file user@host:/path/` |
| copy directory to server | `scp -r dir/ user@host:/path/` |
| interactive transfer session | `sftp user@host` then `put`, `get`, `ls`, `cd`, `bye` |
| mirror contents of a directory | `rsync -av --delete src/ user@host:/dest/` (test with `--dry-run`) |
| copy the directory itself | `rsync -a src user@host:/dest/` → `/dest/src` |
| stream tar to a server | `tar -czf - dir \| ssh user@host 'cat > dir.tar.gz'` |
| pull a remote directory as tar | `ssh user@host 'tar -czf - dir' \| tar -xzf - -C out` |

### 6. Safe workflow checklist

1. **Create** from the parent directory with a relative path; put `--exclude` before the path.
2. **List** with `tar -tf` (or `unzip -Z1`) and check for `..`, leading `/` and tarbombs.
3. **Extract** into a fresh directory with `-C`; use `-p` only when permissions matter.
4. **Verify** with `sha256sum` and `-t` tests; for backups, extract and `diff -r`.
5. **Transfer** with `curl -fL`/`wget`/`scp`/`rsync`; use `rsync --dry-run` before `--delete`;
   verify checksums on the other side before deleting the source.

## Checkpoint

:::checkpoint "Mixed self-test (answers below)"
1. Which flag bundles directories recursively in `zip`, and which flag chooses the extraction
   directory in `unzip`?
2. Write a single tar command that creates `logs.tar.xz` from `logs` while omitting `*.tmp`.
3. An archive lists `../notes.txt` as a member. What should you do and why?
4. What is the difference between `gzip -d file.gz` and `zcat file.gz | less`?
5. Why does `sha256sum -c SHA256SUMS` return exit status 1 after one file is edited, and where do
   the `FAILED` messages appear?
6. What does `curl -fL --retry 3 -o app.tar.gz URL` do that plain `curl URL > app.tar.gz` does not?
7. A remote directory `/srv/app` should become an exact copy of local `app/`, deleting stale files.
   Write the first command you run, and explain the slash.
8. Name one reason to choose `tar over ssh` and one reason to prefer `rsync` instead.
:::

## Checkpoint answers

### Section 01 — What is an archive?

1. `tar` bundles many files and directories into one container while preserving their names, paths
   and metadata; `gzip` only compresses one stream and cannot bundle a directory by itself.
2. `.tar` is an uncompressed bundle; `.tar.gz` is a bundle compressed with gzip (two layers);
   `.gz` is a single file compressed with gzip (not an archive).
3. Tar headers store each file's modification time, owner, group and mode, and archive headers
   include them, so archives built at different times or under different ownership have different
   bytes even when the file contents are identical.
4. Tar recurses into the named directory and records a header for the directory itself (with a
   trailing slash in listings) so extraction can recreate the directory tree.

### Section 02 — tar

1. `tar -czf logs.tar.gz logs`.
2. `-C restore` changes directory before extracting, so members land *inside* `restore/`. A bare
   `restore` after the archive name is a member filter: tar extracts only members whose stored path
   matches `restore`, which usually means nothing.
3. GNU tar detects gzip (and bzip2/xz) from the archive's magic bytes for reading, so `-t` and `-x`
   do not need `-z`; `-z` is only required when writing/creating the compressed archive.
4. `--exclude` must appear **before** the path it should filter; options are applied in order to the
   file list as tar walks it. If the source path appears first, its files are already selected.

### Section 03 — Safe extraction and compressors

1. Member names beginning with `/` (absolute paths) and names with a `..` path component (such as
   `../file` or `dir/../../file`) that could escape the destination. Refuse such archives.
2. It extracts only inside a fresh directory you control, so a tarbomb or an archive with
   unexpected top-level files cannot scatter or overwrite files in your home directory.
3. It leaves `note.txt.gz` and removes `note.txt`. Read it with `zcat note.txt.gz` (or
   `gunzip -c note.txt.gz`), or restore it with `gunzip note.txt.gz`.
4. Without `-r`, `zip` does not recurse into directories, so the archive contains only the
   directory entry (or zip reports `Nothing to do!`); `-r` adds all files below it recursively.
5. `gzip -t file.gz`, `bzip2 -t file.bz2`, or `xz -t file.xz` (silent, exit status 0 on success).

### Section 04 — Integrity and checksums

1. `sha256sum a.txt b.txt > SHA256SUMS` creates it; `sha256sum -c SHA256SUMS` verifies every entry.
2. `cmp a.txt copy.txt` (or quiet `cmp -s ...`); it exits 0 and prints nothing when the files match.
3. Successful `-t` tests print nothing, so the transcript chains `&& echo "gzip ok"` to make the
   success visible.
4. Tar stores timestamps, owners and modes; unless those are normalised, two runs produce different
   header bytes, so the archive digests differ even though the contents are the same.
5. Extract the archive into a fresh directory and compare it with the original tree using `diff -r`
   (plus `gzip -t`/`tar -tf` for structural integrity), or compare checksums of the extracted files.

### Section 05 — Transfer

1. `--fail` (or `-f`) makes curl fail on HTTP error statuses instead of writing the error body;
   `-L` tells curl to follow redirects.
2. `rsync -a src/ dest` copies the **contents** of `src` into `dest` (no `src` directory level);
   `rsync -a src dest` creates `dest/src` containing the directory itself.
3. `--delete` removes destination files that are missing from the source. A wrong or empty source
   could wipe the destination, so `--dry-run` shows the would-be deletions first.
4. It pipes the tar archive to the remote `cat`, which writes it into a file on the server; no
   local archive file is created and the data travels compressed over SSH.
5. `wget -c URL` resumes a partial wget download; `curl -C - -O URL` resumes a partial curl
   download (`-C -` asks curl to figure out the offset from the existing file).

### Mixed self-test

1. `zip -r` (use `-qr` for quiet scripts); `unzip -d DIR` chooses the extraction directory.
2. `tar -cJf logs.tar.xz --exclude='*.tmp' logs` (exclude before the source path).
3. Refuse to extract it. `../` is a parent-directory traversal name; extracting could write outside
   the intended directory. Inspect the archive's origin and obtain a clean copy.
4. `gzip -d file.gz` decompresses in place, replacing `file.gz` with `file`; `zcat file.gz | less`
   streams the decompressed text to a pager without creating or deleting any file.
5. The edited file's recomputed digest no longer matches the manifest, so `sha256sum -c` prints
   `FAILED` lines (on stdout for the result, warnings on stderr) and exits 1 if any check failed.
6. It fails on HTTP errors, follows redirects, retries transient failures up to three times, and
   writes to `app.tar.gz`; plain `curl URL > app.tar.gz` would save a 404 page as a "successful"
   download and does not follow redirects.
7. `rsync -avz --delete --dry-run app/ user@server:/srv/app/` (add the real host). The trailing
   slash on `app/` copies its contents into `/srv/app/` instead of creating `/srv/app/app`; the dry
   run previews deletions before the real run.
8. Tar over SSH needs only `ssh` plus tar and streams a one-shot copy with no local temporary file,
   which is handy for small quick transfers. Rsync is better for large/repeated syncs because it
   transfers only differences, can resume partial files, and supports `--dry-run`/`--delete`
   without a full re-copy.

:::tip "One-minute revision drill"
Cover the answer column and recite: `tar -czf out.tar.gz --exclude='cache' dir`; `tar -tzf` before
`-C out`; `gzip -k` keeps the original while `zcat` peeks inside; `sha256sum a b > SHA256SUMS` then
`sha256sum -c SHA256SUMS`; `rsync -avz --delete --dry-run src/ host:/dest/` and only then drop
`--dry-run`. Then open **Module 15 · System Info, Disks, and Time** to see how the same shell
reports the health of the machine that stores all these archives.
:::
