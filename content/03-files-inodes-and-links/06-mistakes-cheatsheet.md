:::why "The commands are simple; the mistakes are expensive"

`rm`, `mv` and redirection do not ask for confirmation. Most lab disasters are not exotic bugs —
they are a space in the wrong place, a glob that matches more than expected, or a `>` where `>>`
was meant. This section collects the mistakes that cost marks and files, then gives you a one-page
cheat sheet and the checkpoint answers to the whole module.

## A safe deletion routine

Before deleting anything, walk through these four questions:

1. **What exactly matches?** Run the command with `echo` or `ls -ld` in place of `rm`:
   `printf '%s\n' ./*.tmp` lists exactly what the shell will pass to `rm`.
2. **Is the variable set and non-empty?** `rm -rf -- "${dir:?}/"*` aborts if `dir` is unset or
   empty instead of expanding to `/*`. Quote it and separate `--` from the operands.
3. **Am I in the directory I think I am?** Use an absolute path or check `pwd` first. Never build
   `rm -rf "$var/"*` from an untrusted or possibly empty variable.
4. **Can I undo it?** For anything you did not create this session, move it aside
   (`mv old old.bak`) or test with a dry run first.

Useful patterns:

```bash
# Preview a glob before you delete through it
printf '%s\n' ./*.tmp
rm -i -- ./*.tmp

# Remove an empty directory only, or a whole tree deliberately
rmdir empty-dir
rm -r -- build-output
```

- `rm` on a **directory** fails with `rm: cannot remove 'dir': Is a directory`; that is a safety
  feature. `rmdir` removes only empty directories; `rm -r` removes a tree **recursively** and
  `rm -rf` never prompts. Treat `-rf` as a different command from `rm` and type the path fully.
- `rm` without `-f` asks before removing a write-protected file when you own it; with `-f` it
  simply removes it if the directory is writable. A file you cannot delete is usually protected by
  the **directory's** permissions, not its own.
- `mv` across directories overwrites an existing destination silently. Use `mv -i` or `mv -n`
  when a file with the same name might exist; `mv -i` asks, `mv -n` refuses.
- `cp` over an existing destination overwrites silently too. `cp -i` asks; `cp -n` skips existing
  files; `cp -R --no-clobber` is not portable — use `-n`.

## Common mistakes

:::mistake "rm: cannot remove 'reports': Is a directory"
You tried `rm reports` with no `-r`. Confirm what it is (`ls -ld reports`), then use `rm -r -- reports`
for a tree you mean to delete, or `rmdir -- reports` if it is empty. Adding `-r` blindly to every
`rm` is how whole directories disappear by a typo.
:::

:::mistake "Overwriting a file with > when >> was meant"
`echo done > app.log` replaces the log. If the file matters, enable noclobber (`set -C`) so `>`
refuses to overwrite existing files (`>|` overrides), or write to a new file and `mv` it into place.
:::

:::mistake "The symlink survived, the file did not"
You backed up a directory with `cp -R` and expected symlinks to keep pointing at the original
files, or you moved a target and the symlink now dangles. Copy links as links with `cp -R -P`
(the default for `-R` on GNU) and prefer relative targets inside a project.
:::

:::mistake "Hard link failed: Invalid cross-device link"
`ln a b` only works inside one filesystem. When `a` is on another mount (a USB stick, `/tmp` on
tmpfs), use a symbolic link or copy instead. The error is the kernel refusing to put an entry in
one filesystem pointing at an inode in another.
:::

## Cheat sheet

| Task | Command |
|---|---|
| Create an empty file / update its timestamp | `touch file` |
| Create directories including missing parents | `mkdir -p a/b/c` |
| Copy a file / a directory tree / keep mode+time | `cp a b`, `cp -R dir1 dir2`, `cp -p a b` |
| Move or rename | `mv old new` |
| Remove a file / an empty directory / a tree | `rm -- file`, `rmdir -- dir`, `rm -r -- dir` |
| Identify a file's type | `file image.bin` |
| Full metadata / just the octal mode | `stat file`, `stat -c '%a %s' file` |
| View a file page by page | `less file` (`q` quit, `/text` search, `n` next) |
| First or last n lines | `head -n 5 file`, `tail -n 5 file` |
| Follow a growing log | `tail -n 20 -f app.log` |
| Skip the header line of a CSV | `tail -n +2 data.csv` |
| Count lines, words, bytes | `wc -l file`, `wc -w file`, `wc -c file` |
| Hard link / symbolic link | `ln target link`, `ln -s target link` |
| Show inode, link count and type | `ls -li file`, `stat file` |

## Checkpoint answers

**Section 01**

1. *Three layers behind one name:* the directory entry (name → inode), the inode (type, permissions,
   owner, timestamps, link count, pointers to data blocks), and the data blocks / contents.
2. *`ls -l` first character:* `-` regular file, `d` directory, `l` symbolic link, `b` block device,
   `c` character device, `p` FIFO, `s` socket.
3. *`file` versus `stat`:* `file` inspects content (and magic bytes) to guess the type; `stat` reads
   the inode metadata and never opens the content.
4. *A file named `notes.txt` that is empty:* still a regular file with size 0, an inode and one link;
   `-f notes.txt` is true.

**Section 02**

1. *Inode:* the per-file metadata record: type, permissions, owner/group, size, timestamps, link
   count, and pointers to data blocks (indirect blocks for large files).
2. *Superblock:* filesystem-wide metadata: size, block size, free block and inode counts, and where
   the inode table begins.
3. *Directories:* directories are files whose data blocks hold a table of name → inode number pairs.
4. *Two files cannot share one inode number on the same filesystem* (hard links are two names for
   that one inode). Across different filesystems inode numbers can repeat.

**Section 03**

1. *`cp` vs `mv` on a different filesystem:* `mv` must copy the data and then remove the source;
   `cp` always creates new data. Within one filesystem `mv` just renames the directory entry.
2. *`mkdir a/b` fails:* the parent `a` does not exist; `mkdir -p a/b` creates the missing parents.
3. *`rmdir` vs `rm -r`:* `rmdir` removes only empty directories and refuses non-empty ones; `rm -r`
   removes a directory and everything inside it.
4. *`touch existing.txt`:* updates its access and modification times (and creates it if missing); it
   does not truncate or change content.
5. *Why `rm -i` on `*`:* the glob is expanded by the shell; `-i` makes `rm` prompt for each path.

**Section 04**

1. *`cat` on binaries or huge logs:* it dumps raw control bytes to the terminal (or floods it);
   use `file` first and `less` for paging.
2. *`less` keys:* `Space`/`f` page forward, `b` back, `/pattern` search forward, `n`/`N` next or
   previous match, `q` quit.
3. *Default line count:* 10 lines for both `head` and `tail`.
4. *`tail -n +2 data.csv`:* prints starting from line 2 to the end — the standard way to skip a
   header row.
5. *`tail -f app.log`:* prints the last 10 lines and keeps printing lines appended later; stop with
   `Ctrl-C` (or `tail -F` survives log rotation).
6. *`wc -l` one fewer than the editor:* the last line has no trailing newline, so `wc -l` counts
   newline characters and misses it.
7. *`wc -l`, `-w`, `-c`:* lines (newlines), whitespace-separated words, bytes.

**Section 05**

1. *Inodes:* a file and its hard link share **one** inode; a symbolic link has its **own** inode
   whose data is the target path.
2. *Link count:* the number of directory entries (names) pointing at that inode.
3. *After `mv data.txt archive.txt`:* the stored relative path `data.txt` no longer exists, so
   `cat shortcut` fails with `No such file or directory`; the link is dangling.
4. *Directories cannot be hard-linked:* the filesystem would stop being a tree (cycles, and `.`/`..`
   already use directory links in a controlled way).
5. *`ln -sfn newdir existing-link`:* `-n` treats an existing symlink-to-directory as a file to
   replace instead of a directory to place the new link inside.
:::
