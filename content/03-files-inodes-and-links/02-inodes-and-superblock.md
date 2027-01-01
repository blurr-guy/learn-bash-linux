:::why "Inodes explain the behaviour of `cp`, `mv`, `rm` and `ln`"
Why does moving a file within one disk finish instantly while copying it takes time? Why does
deleting a file sometimes fail to free space when a program still has it open? Why can two names
be the same file? All three answers are "the inode". You will not format a filesystem in this
lab, but you will debug "No space left on device" when the disk is half empty and you will
explain why a hard link survives when the original name is removed. That needs the inode model.
:::

## The disk from the inside out

A traditional UNIX filesystem (ext2, ext3, ext4, UFS, XFS, and in simplified form almost every
modern local filesystem) organises a partition into four kinds of structure:

| Structure | What it holds | Roughly where |
|---|---|---|
| **Boot block** | code to boot an OS, often unused | first block(s) |
| **Superblock** | description of the whole filesystem | near the start, replicated |
| **Inode table** | one fixed-size record per file and directory | one contiguous region |
| **Data blocks** | file contents and directory blocks | the rest of the partition |

The picture is a warehouse with three parts: an inventory (superblock), a card index (inode
table), and shelves of boxes (data blocks). A **directory entry** is a line in the card index
saying "name `notes.txt` → card number 1042". The card itself does not contain the name; it
contains everything else about the file.

## The superblock

The **superblock** is the metadata of the filesystem as a whole. It records at least:

- the **block size** (commonly 4096 bytes);
- the total number of blocks and inodes, and which ones are free;
- how large each inode record is and where the inode table begins;
- the filesystem state (clean, dirty, mounted) and its type or magic number;
- mount count, last check time and feature flags.

Without a valid superblock the kernel cannot even find the inode table, which is why filesystem
checkers (`fsck`) and tools like `dumpe2fs` treat it specially and why copies of it are kept at
known offsets. You rarely read it directly; the filesystem driver does.

## The inode

An **inode** (index node) is the fixed-size record describing one file. It stores:

| Field | Purpose |
|---|---|
| file type and mode | regular, directory, link… plus the permission bits |
| link count | how many directory entries name this inode |
| owner UID and GID | who owns the file |
| size | logical length in bytes |
| timestamps | access, modification, metadata change |
| block pointers | where on disk the data blocks are |
| generation and flags | used by the filesystem for extra features |

Notice what is **not** in the inode: the **filename**. Names live only in directory entries. That
single fact explains hard links, renames and the difference between `ls -i` and `ls -l`.

In older UNIX filesystems the block pointers were twelve direct pointers followed by single,
double and triple indirect pointers, so a large file was reached by a small tree of index blocks.
Modern ext4 uses **extents** (ranges of contiguous blocks) in place of most indirect blocks, but the
principle is the same: the inode points at data blocks, possibly through intermediate index blocks.

## Directory entries: names to inode numbers

A directory is a file whose data blocks contain entries of the form:

```text
name ........ inode number
"."  ........ this directory's own inode
".." ........ parent directory's inode
"notes.txt" . 1042
"photo.jpg" . 1043
```

When you open `/home/student/notes.txt`, the kernel walks the path: read the root's directory
blocks to find `home`, read `home`'s directory blocks to find `student`, then `notes.txt`, and
finally looks up inode 1042 in the inode table and reads its data blocks. Every component of a
path is one directory lookup. That is why paths with many components take slightly longer and why
a path that is too deep can hit the 4096-byte pathname limit.

Because the directory entry stores an inode *number*, not a name, renaming a file within the same
directory does not touch the inode or the data at all: the kernel changes the name in the directory
block. The inode's change time (ctime) is updated, but the mtime and content are untouched.

## Seeing inode numbers and link counts

`ls -i` prefixes each entry with its inode number, and `stat -c '%i'` prints it directly. Inode
numbers are assigned by the filesystem and differ from machine to machine and even from run to
run, so never hard-code one in a script. Compare them instead:

```transcript
$ printf 'one\n' > a.txt
$ stat -c '%h %n' a.txt
1 a.txt
$ ln a.txt b.txt
$ stat -c '%h %n' a.txt
2 a.txt
$ stat -c '%h %n' b.txt
2 b.txt
$ test "$(stat -c %i a.txt)" = "$(stat -c %i b.txt)" && echo "same inode"
same inode
```

`ln a.txt b.txt` created a second directory entry pointing at the same inode. The link count
(`%h`) rose from 1 to 2, and the inode number reported for both names is equal. Two names, one
inode, one copy of the data. Section 05 explores this fully.

:::note "Inode numbers are unique per filesystem, not per machine"
The same number 1042 can exist on `/` and on `/home` if they are separate filesystems. A file is
uniquely identified by the pair *(device, inode number)*. This is why a hard link cannot cross
filesystems: it would need to put one filesystem's inode number into another filesystem's
directory, where it means nothing.
:::

## What happens when you delete a file

`rm name` is a request to remove the directory entry `name`. The kernel decrements the inode's
link count. If the count is still above zero, the inode and data remain, reachable through the
other names. If the count reaches zero **and** no process has the file open, the inode's data
blocks are marked free in the superblock's block map.

If a process still holds the file open, the data blocks are not released yet. The name is gone, so
no new process can find the file, but the running process keeps reading and writing the inode
until it closes it. That is why `lsof` can show `(deleted)` files and why deleting a huge log file
does not immediately free space when a daemon still writes to it. You will see this again in
module 13.

:::warning "Inode exhaustion: free space is not enough"
A filesystem has a fixed number of inodes, created when it was formatted. Millions of tiny files
can use all the inodes while plenty of data blocks remain free. The kernel then reports
`No space left on device` even though `df` shows free space. `df -i` reports inode usage (module
13). The fix is to delete many small files or recreate the filesystem with a larger inode count —
not to free more bytes.
:::

:::exam "Exam tip — inode, superblock, directory"
Questions in this section are usually definitions plus one consequence. Define the **superblock**
as the metadata describing the whole filesystem (size, block size, free inode and block maps,
state). Define an **inode** as the per-file record containing type, permissions, ownership, size,
timestamps, link count and block pointers. State clearly that the **filename is stored in the
directory**, not in the inode, and use it to explain hard links and why a rename within one disk
is cheap. If asked about deletion, say the link count is decremented and the data blocks are freed
only when the count reaches zero and the file is no longer open.
:::

:::checkpoint "Check yourself"
1. Which structure describes the filesystem as a whole, and which describes one file?
2. Where is the filename stored?
3. What does the link count in an inode count?
4. Why can a hard link not cross from one filesystem to another?
5. When are a deleted file's data blocks actually freed?
6. How can a disk be full while `df` reports free space?
7. Why is taking a backup with `cp -r` different from copying at the block level? (Think about
   names and inodes.)
:::
