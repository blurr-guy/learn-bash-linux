:::why "A file that arrives is not necessarily the file that left"
Networks corrupt bytes, downloads get truncated, disks fail silently and people edit the wrong copy.
A backup you have never restored is only a hope; a download you have never checked is only a guess.
A **checksum** turns a whole file into a short fingerprint so you can prove the bytes are identical
after a copy, a compression round-trip or a transfer. Archive tools also have built-in integrity
tests. Together they turn "it probably worked" into "I verified it".
:::

## What a checksum is

A checksum (more precisely a **hash** or **message digest**) is a short fixed-length value computed
from every byte of a file. Change one byte — a letter, a newline, a timestamp, a permission stored
in an archive header — and the digest changes completely. The same bytes always give the same
digest on any machine, which is why checksums can be published next to downloads and stored in
backup scripts.

| Tool | Output size | Algorithm | Use it for |
|---|---|---|---|
| `sha256sum` | 64 hex characters | SHA-256 | downloads, backups, integrity manifests — the modern default |
| `sha1sum` | 40 hex characters | SHA-1 | legacy checks; collisions are practical, do not use for security |
| `md5sum` | 32 hex characters | MD5 | quick legacy comparisons only; broken for security, fine for accidental corruption |
| `cksum` | short decimal + byte count | CRC-based | old POSIX utility; weak, sometimes used for tiny checks |
| `sha512sum` | 128 hex characters | SHA-512 | same role as SHA-256 with a larger digest |

The general command shape is identical for all of them:

```text
sha256sum FILE...          # print "<hex digest>  <file name>" for each file
sha256sum -c CHECKSUMS    # read a manifest and verify every listed file
md5sum FILE...             # same interface, MD5 digest
```

Two spaces separate the digest from the file name in the output (`sha256sum` uses two, `md5sum` one
in some versions; both accept either when checking). The manifest format is exactly what
`sha256sum` prints, so redirecting its output creates a file that `sha256sum -c` can verify later.

## Comparing two files and detecting a change

```transcript
$ printf 'alpha\n' > a.txt
$ printf 'beta\n' > b.txt
$ printf 'alpha\n' > copy.txt
$ sha256sum a.txt b.txt
b6a98d9ce9a2d9149288fa3df42d377c3e42737afdcdaf714e33c0a100b51060  a.txt
f2c82decdd7181cf98945929a62598db7e6b477e11f6e0eb0ae97020eff151ad  b.txt
$ sha256sum a.txt copy.txt
b6a98d9ce9a2d9149288fa3df42d377c3e42737afdcdaf714e33c0a100b51060  a.txt
b6a98d9ce9a2d9149288fa3df42d377c3e42737afdcdaf714e33c0a100b51060  copy.txt
$ cmp a.txt copy.txt && echo "identical"
identical
$ md5sum a.txt
9f9f90dbe3e5ee1218c86b8839db1995  a.txt
```

`sha256sum` and `md5sum` show you **what** the fingerprint of each file is; `cmp` answers the
yes/no question "are these two files byte-for-byte equal?" and prints nothing when they are. In
scripts, `cmp -s a b` is quiet and sets the exit status; `diff` is for text files where you want to
see *what differs*.

:::note "Hashes for different purposes"
A checksum proves **integrity** (the bytes are unchanged), not **authenticity** (who made them).
An attacker who can replace a download can usually replace the checksum published beside it too.
That is why serious downloads are verified with a checksum obtained over a separate trusted channel
(or a GPG signature), and why backups should store checksums somewhere the attacker/corruption does
not reach in the same event. For this lab, checksums are the tool for verifying copies, round-trips
and transfers.
:::

## Verifying a manifest with `-c`

A manifest is a plain text file listing digests and names. Generating and checking one is the
standard backup verification loop:

```transcript
$ printf 'alpha\n' > a.txt
$ printf 'beta\n' > b.txt
$ sha256sum a.txt b.txt > SHA256SUMS
$ sha256sum -c SHA256SUMS
a.txt: OK
b.txt: OK
$ printf 'BETA\n' > b.txt
$ sha256sum -c SHA256SUMS 2>/dev/null; echo "status=$?"
a.txt: OK
b.txt: FAILED
status=1
```

- `sha256sum a.txt b.txt > SHA256SUMS` stores one line per file. The manifest is relative to the
  directory you were in when you created it, so keep manifest and files together (or store absolute
  names deliberately).
- `sha256sum -c SHA256SUMS` recomputes each digest and prints `<name>: OK` or `<name>: FAILED`.
  The command exits **0** only if every line matched. Here changing `beta` to `BETA` changed the
  digest and made the command exit 1; the `[FAILED]` warnings go to stderr, which is why the
  second check line is clean in the transcript.
- To check a single file without a manifest: `echo "<expected-hash>  filename" | sha256sum -c -`
  (the `-` tells `sha256sum` to read the manifest from stdin).

The same interface works for `md5sum -c`, `sha1sum -c` and `sha512sum -c`. Pick SHA-256 unless an
older system demands MD5; never treat an MD5 match as proof of trust, only as evidence that a copy
did not corrupt accidentally.

## Testing archives without extracting

Before you rely on an archive — or after transferring it — test its structural integrity. Each
format has a test mode that reads the whole stream and checks checksums/frames without writing
files:

```transcript
$ printf 'log line\n' > app.log
$ gzip -c app.log > app.log.gz
$ gzip -t app.log.gz && echo "gzip ok"
gzip ok
$ xz -c app.log > app.log.xz
$ xz -t app.log.xz && echo "xz ok"
xz ok
$ tar -czf app.tar.gz app.log
$ tar -tzf app.tar.gz >/dev/null && echo "tar ok"
tar ok
```

| Archive/file | Test command | Notes |
|---|---|---|
| `.gz` | `gzip -t file.gz` | silent on success, status 0 |
| `.bz2` | `bzip2 -t file.bz2` | silent on success |
| `.xz` | `xz -t file.xz` | silent on success |
| any tar | `tar -tf file.tar >/dev/null` | listing reads all headers; add `-z`/`-j`/`-J` only if needed (tar auto-detects) |
| `.zip` | `unzip -t file.zip` | prints a per-member table and `No errors detected...` on success |
| `.zip` quiet | `unzip -tqq file.zip` | minimal output; check the exit status |

Always append `&& echo ok` or inspect `$?` when you want a visible confirmation, because a
successful test prints nothing.

## Verifying a round trip

For a backup, the strongest check is not just a checksum of the archive: it is to **extract the
archive into a clean directory and compare with the source**. Two forms are common:

```bash
tar -czf backup.tar.gz --exclude='cache' backup-src
sha256sum backup.tar.gz > backup.tar.gz.sha256     # detect later corruption of the archive
mkdir verify && tar -xzf backup.tar.gz -C verify
diff -r --exclude='cache' backup-src verify/backup-src && echo "round-trip OK"
```

`diff -r` compares directory recursively, reports missing or extra files and differing content;
the `&& echo` prints the confirmation only when the command exits 0. Because tar archives embed
timestamps and owner names, the archive's own hash is **not** reproducible between two runs — but
that is fine: you record the hash when the backup is created and re-check *that same file* later.
When you need reproducible archive bytes (for example to compare two backups built by different
runs), compare the extracted contents or use `tar --sort=name --mtime=... --owner=0 --group=0 --numeric-owner`
style normalisation, which is a topic for advanced packaging tools rather than this lab.

:::mistake "Verifying the wrong copy"
A common failure in scripts:

```bash
cd /tmp
sha256sum backup.tar.gz > backup.tar.gz.sha256   # records digest of /tmp copy
# ... later, from the project directory:
sha256sum -c /tmp/backup.tar.gz.sha256           # looks for backup.tar.gz relative to cwd -> No such file
```

`sha256sum -c` resolves file names relative to **your current directory**, not the manifest's
directory. Either `cd` to the archive's directory first or run `( cd /tmp && sha256sum -c backup.tar.gz.sha256 )`.
The other classic is editing a file after creating `SHA256SUMS` and forgetting to regenerate the
manifest — the check then correctly says `FAILED` and you should investigate which copy is newer,
not just delete the manifest.
:::

:::tip "A one-line backup verification checklist"
1. `tar -tzf archive.tar.gz >/dev/null` — archive readable?
2. `sha256sum archive.tar.gz | tee archive.tar.gz.sha256` — record digest?
3. extract into an empty directory and `diff -r` against the source — contents match?
4. later, `sha256sum -c archive.tar.gz.sha256` — archive still intact before restoring?
:::

:::exam "Exam tip — checksum questions"
Expect questions like *"What is a checksum and why is it used?"*, *"How do you verify a downloaded
file?"* and *"Differentiate `cmp` and `diff`."* Structure the answer: a checksum is a digest computed
from all bytes (name the tool `sha256sum`, format `<digest> <filename>`); publish or store the
manifest; verify with `sha256sum -c`. Mention that checksums detect accidental changes and tampering,
that SHA-256 is preferred over MD5/SHA-1 for security, and that `cmp` compares bytes silently while
`diff` shows line-by-line changes in text files.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. What is the exact command to create `SHA256SUMS` for `a.txt` and `b.txt`, and how do you check it?
2. Which command proves `a.txt` and `copy.txt` are byte-for-byte identical without printing a hash?
3. Why does `gzip -t file.gz && echo ok` print `ok`, while `gzip -t file.gz` alone prints nothing?
4. Why might two `tar.gz` archives of the same unchanged directory have different SHA-256 digests?
5. How do you verify a backup archive's *contents* after creating it, not just its integrity?
:::
