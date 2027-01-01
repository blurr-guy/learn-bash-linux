:::why "An archive is only useful once it reaches the other machine intact"
Creating `backup.tar.gz` on one computer is half the job; the other half is moving it to a server,
a colleague or an offline disk without truncating it or overwriting the wrong directory. Downloads
also arrive from the internet with no guarantee of completeness, and copying a directory with `cp`
over SSH does not exist. This section gives you the vocabulary and flags of the transfer tools —
`curl`, `wget`, `scp`, `sftp`, `rsync` and tar over SSH — together with the habits
that prevent data loss. **None of the commands in this section's transcripts are executed by the
lab's checker**: they need the network, so they are illustrative, shown with fixed example
addresses and real flag shapes.
:::

## Downloading with curl and wget

Both `curl` and `wget` fetch URLs from the command line, but they grew up with different defaults:

| | `curl` | `wget` |
|---|---|---|
| Default output | writes to **stdout** | saves to a file named after the URL |
| Save to remote name | `curl -O https://host/file.tar.gz` | `wget https://host/file.tar.gz` |
| Save to chosen name | `curl -o local.tar.gz https://host/file.tar.gz` | `wget -O local.tar.gz https://host/file.tar.gz` |
| Follow redirects | `curl -L ...` (needed explicitly) | follows redirects by default |
| Resume a partial download | `curl -C - -O ...` | `wget -c ...` |
| Fail on HTTP error status | `curl --fail` or `-f` (otherwise 404 body is saved as if it were the file) | exits non-zero on HTTP errors |
| Retries | `curl --retry 3 ...` | `wget --tries=3 ...` |
| Timeouts | `--connect-timeout 10 -m 120` (connect / total seconds) | `--timeout=10` per operation |
| Headers only | `curl -I URL` | `wget --spider -S URL` |
| Custom request header | `curl -H 'Accept: application/json' URL` | `wget --header='Accept: application/json' URL` |
| Recursive mirror | not built in | `wget -r -np URL` (use carefully) |
| Quiet output | `curl -sS ...` | `wget -q ...` |

The two capital-letter traps: **`curl -O` (capital) saves under the remote name, `curl -o` (lower)
names the file yourself**; for `wget` it is the opposite — `wget` already saves under the remote
name, and **`wget -O` (capital) names the file yourself**. Mixing them up is a classic exam question
and a classic way to overwrite a file with the wrong name.

```text
# Illustrative (needs network) — not run by the lab
$ curl -fL --retry 3 --connect-timeout 10 -o app-1.4.tar.gz https://downloads.example.com/app-1.4.tar.gz
  % Total    % Received % Xferd  Average Speed   Time    Time     Time  Current
100 4820k  100 4820k    0     0  1920k      0  0:00:02  0:00:02 --:--:-- 1920k
$ curl -fLO https://downloads.example.com/app-1.4.tar.gz.sha256
$ sha256sum -c app-1.4.tar.gz.sha256
app-1.4.tar.gz: OK
```

The second command downloads the published checksum manifest, and the third verifies the archive
before anything is unpacked. `--fail` matters: without it, a 404 HTML page would be saved as
`app-1.4.tar.gz` and you would only discover the mistake when `tar` failed on a "gzip file" that
was actually HTML. Adding `--retry 3` retries transient network errors, and `--connect-timeout 10`
stops curl hanging forever on an unreachable host. On a slow connection, resume with
`curl -C - -O https://downloads.example.com/app-1.4.tar.gz`, or switch to `wget -c`.

:::warning "Never pipe an unverified download straight into a shell"
`curl https://example.com/install.sh | bash` and `wget -qO- https://example.com/install.sh | sh`
execute whatever the server sends, with your privileges, without showing you a line of it. If you
must run a remote installer, download it first (`curl -fLO ...`), read it in `less`, verify its
checksum or signature, then run it. The same applies to `tar`: verify the archive before extracting.
:::

```text
# Illustrative wget session — not run by the lab
$ wget -c --tries=3 --timeout=10 https://downloads.example.com/app-1.4.tar.gz
--2026-12-19 09:00:00--  https://downloads.example.com/app-1.4.tar.gz
Resolving downloads.example.com... 203.0.113.20
Connecting to downloads.example.com|203.0.113.20|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 4935680 (4.7M) [application/gzip]
Saving to: 'app-1.4.tar.gz'

app-1.4.tar.gz      100%[===================>]   4.71M  1.92MB/s    in 2.5s

2026-12-19 09:00:03 (1.92 MB/s) - 'app-1.4.tar.gz' saved [4935680/4935680]

$ sha256sum -c app-1.4.tar.gz.sha256
app-1.4.tar.gz: OK
```

(Curl and wget progress lines contain speeds, timings and resolved IP addresses that differ on every
run; the blocks above are illustrative with documentation addresses from `203.0.113.0/24`.)

## Copying files with scp and sftp

`scp` copies files between machines over SSH with a `cp`-like syntax. `sftp` starts an interactive
file-transfer session over the same SSH connection. Both authenticate with your SSH key or
password; in this offline lab they are illustrative only.

```text
# Illustrative (needs an SSH server) — not run by the lab
$ scp backup.tar.gz student@192.0.2.10:/srv/backups/
backup.tar.gz                          100%   12MB   4.1MB/s   00:03
$ scp -P 2222 student@192.0.2.10:/srv/data/report.txt ./report.txt
report.txt                             100%   48KB   2.5MB/s   00:00
$ scp -r project/ student@192.0.2.10:/srv/project/
```

- The remote side is `user@host:path`. A trailing slash on `path/` is a directory; a bare file name
  is a file name. With `-r`, `scp` copies a directory recursively.
- `-P` (capital) is the SSH **port** for `scp` and `sftp`; `ssh` itself uses lowercase `-p`. Another
  case-sensitivity trap!
- Modern OpenSSH implements `scp` on top of the SFTP protocol by default (`-O` selects the legacy
  SCP protocol), so `scp` and `sftp` are closely related.

An `sftp` session is interactive. `bye` (or `quit`) leaves it:

```text
# Illustrative sftp session — not run by the lab
$ sftp student@192.0.2.10
Connected to 192.0.2.10.
sftp> pwd
Remote working directory: /srv/transfer
sftp> put backup.tar.gz backups/backup.tar.gz
Uploading backup.tar.gz to backups/backup.tar.gz
backup.tar.gz                          100%   12MB   4.1MB/s   00:03
sftp> ls backups
backups/backup.tar.gz
sftp> get backups/backup.tar.gz
Fetching backups/backup.tar.gz to backup.tar.gz
sftp> bye
```

Useful `sftp` commands: `ls`, `cd`, `pwd`, `mkdir`, `put LOCAL [REMOTE]`, `get REMOTE [LOCAL]`,
`rm`, `bye`. Because it is interactive, it is great for exploring a server; for scripts, `scp` or
`rsync` (or `sftp -b batchfile`) are easier to automate.

## rsync: the directory synchroniser

`rsync` compares two trees and copies only what differs. It works locally or over SSH, and it is the
tool of choice for backups and deployments. The flag that matters most is **`-a`** (archive mode):
it preserves symbolic links, permissions, ownership where possible, timestamps, devices and
directories recursively — roughly `-rlptgoD`.

| Option | Meaning |
|---|---|
| `-a` | archive mode: recursive + preserve links, permissions, times, owner/group, devices |
| `-v` | verbose: list transferred files |
| `-z` | compress data during transfer (good over slow links, not needed over fast LAN) |
| `-n` / `--dry-run` | show what would happen **without changing anything** |
| `--delete` | remove files in the destination that are no longer in the source (exact mirror) |
| `--exclude=PAT` | skip matching files, same idea as tar's exclude |
| `-h` | human-readable numbers |
| `--progress` | per-file progress when run interactively |
| `--partial` | keep partially transferred files so a later run can resume |

### The trailing slash rule

This is the single most tested rsync fact. A slash at the end of the **source** changes what is
copied:

| Command | What lands in `dest/` |
|---|---|
| `rsync -a src/ dest/` | the **contents** of `src` — `dest/file`, `dest/sub/…` |
| `rsync -a src dest/` | the directory `src` itself — `dest/src/file`, `dest/src/sub/…` |

Think of `src/` as saying "the inside of src". On the **destination** side a trailing slash makes
no difference: `dest` and `dest/` mean the same directory. When the destination is remote, rsync
uses SSH by default: `rsync -avz backup.tar.gz student@192.0.2.10:/srv/backups/`. A local
dry run of a mirror looks like this (illustrative output; timing columns vary):

```text
# Illustrative rsync dry run — not run by the lab
$ rsync -avz --delete --dry-run project/ student@192.0.2.10:/srv/project/
sending incremental file list
./
docs/
docs/readme.md
cache/
cache/a.tmp

sent 1,204 bytes  received 48 bytes  2,504.00 bytes/sec
total size is 9,870  speedup is 7.88 (DRY RUN)
```

`--dry-run` is not optional when `--delete` is on the command line. `--delete` turns rsync into a
mirror: anything in the destination that is not in the source is removed. If you accidentally
reverse the arguments (`rsync -a --delete empty/ server:/srv/project/`) you erase the server copy.
Run with `--dry-run` first, read the file list, then remove `--dry-run`.

## tar over SSH: moving an archive without a local copy

Because `-f -` makes tar write its archive to stdout and read from stdin, tar can stream through
`ssh` in either direction. The archive never touches the local disk:

```text
# Illustrative (needs SSH) — not run by the lab
$ tar -czf - project | ssh student@192.0.2.10 'cat > /srv/backups/project.tar.gz'
# pull the remote directory and extract it locally into restore/
$ ssh student@192.0.2.10 'tar -czf - /srv/project' | tar -xzf - -C restore
# push and extract in one step
$ tar -czf - project | ssh student@192.0.2.10 'tar -xzf - -C /srv/project'
```

If the connection drops mid-stream, the receiving side may be left with a partial file; the pipe
cannot be resumed the way `rsync --partial` can. For large or unreliable transfers prefer `rsync`
(it resumes and sends only differences); for a quick one-shot copy of a directory to a server, the
tar-over-ssh pipeline is compact and fast. Remember that extracting an archive from someone else
over SSH deserves the same "list first" care as any other archive.

:::mistake "Three transfer mistakes that lose data"
- **Swapping `curl -O`/`-o` or `wget -O`.** `curl -o` requires a filename argument; `curl -O`
  takes none. `wget -O out.html URL` saves to `out.html`; plain `wget URL` saves under the remote
  name. Read your command aloud as "uppercase means …" before pressing Enter.
- **The rsync source slash.** `rsync -a src dest` creates `dest/src`, while `rsync -a src/ dest`
  copies the contents. If a deployment suddenly has one extra nested directory, this is why.
  Always test with `--dry-run` first.
- **Forgetting `--fail` with curl or `&&` between download and check.** Without `--fail`, an HTTP
  error page is saved as a "successful" download; without chaining commands, the next step runs
  even when the download failed. Use `curl -fL ... && sha256sum -c ... && tar -xzf ...`.
:::

:::note "SSH keys in one sentence"
All of `scp`, `sftp`, `rsync` over SSH and `ssh` itself authenticate the same way: with a key pair
in `~/.ssh` (recommended) or a password. `ssh-keygen` creates a key, `ssh-copy-id user@host` installs
the public half on the server, and then commands run without typing the password. Never copy your
private key (`~/.ssh/id_*` without `.pub`) to another machine or into an archive.
:::

:::exam "Exam tip — transfer commands"
Common exam questions: *"What is the difference between `scp` and `rsync`?"*, *"Explain the role
of the slash in `rsync -a source/ destination/`"*, *"What does `curl -O` do?"*, *"How do you copy a
directory to a remote server?"* Answer with the distinguishing flag or behaviour: rsync is
differential/recursive with `-a`, supports resume and `--delete` mirrors, and the trailing slash on
the source selects contents vs directory; scp always copies the named directory itself as a new
entry. For curl/wget, state the remote-name vs chosen-name flags and the verification step.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. Which flag makes `curl` fail on an HTTP 404 instead of saving the error page, and how do you
   tell `curl` to follow a redirect?
2. What is the difference between `rsync -a src dest` and `rsync -a src/ dest`?
3. Why should you always run `rsync --delete` with `--dry-run` first?
4. What does `tar -czf - dir | ssh host 'cat > dir.tar.gz'` do without creating a local archive?
5. Which option resumes a partial `wget` download, and which resumes a `curl -O` download?
:::
