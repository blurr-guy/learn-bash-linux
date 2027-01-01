:::why "A mode is a sentence, not a secret code"
The moment a file is "permission denied", you need to answer two questions fast: *what mode does it
have?* and *which class will the kernel use for me?* Section 01 gave you the classes. This section
gives you the notation. Once you can turn `-rwxr-xr--` into `754` in your head, and turn `754` back
into words, `chmod` becomes a precise tool instead of a list of numbers people copy from the
internet.
:::

## Ten characters, three triplets

Every symbolic mode has ten positions:

```text
 position:  1  2 3 4   5 6 7   8 9 10
 example:   -  r w x   r - x   r - -
 meaning:   |  owner   group   other
            |
            +-- type: - file, d directory, l symlink, b block device, c character device
```

The first character is the **file type**, not a permission. The next nine are three triplets, one
per class. Within each triplet the order is always `r`, `w`, `x`; a missing permission is written
as `-`.

| String | Type | Owner | Group | Other | Octal |
|---|---|---|---|---|---|
| `-rwxr-xr--` | file | `rwx` | `r-x` | `r--` | `754` |
| `-rw-r-----` | file | `rw-` | `r--` | `---` | `640` |
| `-rw-r--r--` | file | `rw-` | `r--` | `r--` | `644` |
| `drwxr-x---` | directory | `rwx` | `r-x` | `---` | `750` |
| `-rwx------` | file | `rwx` | `---` | `---` | `700` |

## Octal arithmetic

Each bit has a value, and the three values in a triplet add up:

| Symbol | Value |
|---|---:|
| `r` | 4 |
| `w` | 2 |
| `x` | 1 |

So `rwx` = 4 + 2 + 1 = **7**, `rw-` = 4 + 2 = **6**, `r-x` = 4 + 1 = **5**, `r--` = 4, `---` = 0.
Three triplets give three octal digits. The mode `-rwxr-xr--` is therefore **754**:

```text
 owner  rwx = 4+2+1 = 7
 group  r-x = 4+0+1 = 5
 other  r-- = 4+0+0 = 4
 result 754
```

The reverse direction is just as mechanical: `640` means `6` = `rw-`, `4` = `r--`, `0` = `---`,
so the symbolic form is `-rw-r-----` for a regular file. `chmod` accepts the number with or
without a leading zero: `chmod 640` and `chmod 0640` do the same thing. A four-digit number is not
"more precise"; its first digit carries the special bits taught in section 04 (`4755`, `2755`,
`1777`).

:::tip "The three numbers you will use most"
`644` for ordinary data files (owner writes, everyone reads), `600` for private data (only the
owner), and `755` for directories and programs that everyone may use. Start from those and widen
only with a reason.
:::

## `chmod` in numeric mode

The numeric form **sets** all nine bits at once; it does not add or subtract. That is its strength
and its danger.

```transcript
$ umask 022
$ printf '#!/usr/bin/env bash\necho hello\n' > tool.sh
$ printf 'agenda\n' > agenda.txt
$ chmod 754 tool.sh
$ chmod 640 agenda.txt
$ stat -c '%A %a %n' tool.sh agenda.txt
-rwxr-xr-- 754 tool.sh
-rw-r----- 640 agenda.txt
```

If you run `chmod 600 agenda.txt` later, the group and other bits are gone — not "kept and
adjusted". Numeric mode is a photograph of the whole mode, not an edit.

## `chmod` in symbolic mode

Symbolic mode describes a **change**. Its grammar is:

```text
[ugoa...][[+-=][rwxXst...]]...
```

- **Who**: `u` owner, `g` group, `o` other, `a` all three. If you omit the who, `a` is assumed,
  but for `+` the process umask filters the result (see the warning below).
- **Operator**: `+` add, `-` remove, `=` set exactly (clearing anything not listed).
- **Permissions**: `r`, `w`, `x`, plus `X`, `s` and `t` for special cases.

Several clauses can be separated by commas. Each clause acts on the result of the previous one:

```transcript
$ printf 'draft\n' > report.txt
$ chmod 640 report.txt
$ chmod u+x,g+w,o-r report.txt
$ stat -c '%A %a' report.txt
-rwxrw---- 760
```

Read it as a sequence: start at `640` (`rw-r-----`), add execute for the owner (`740`), add write
for the group (`760`), remove read from other (no change, it was already absent).

The `=` operator is useful for resetting a class unambiguously:

```transcript
$ printf 'public\n' > public.txt
$ chmod 777 public.txt
$ chmod u=rw,go=r public.txt
$ stat -c '%A %a' public.txt
-rw-r--r-- 644
$ chmod a=r public.txt
$ stat -c '%A %a' public.txt
-r--r--r-- 444
```

`u=rw,go=r` says "owner gets exactly read and write; group and other get exactly read". `a=r`
sets all three classes to read only.

:::warning "`chmod +x` is filtered by the umask; `chmod a+x` is not"
With no `who`, GNU `chmod` behaves like `a` but does not set bits that are masked out by the
current umask. Under `umask 022`, the execute bits are not masked, so `chmod +x file` gives all
three classes execute (`644` becomes `755`). Under `umask 077`, the same command gives only the
owner execute (`644` becomes `744`). `chmod a+x file` adds it for all three regardless of the
umask. When you mean "everyone", write `a+x` explicitly — it is clearer to the next reader and
independent of the umask.
:::

## `-R` is a recursive promise you must mean

`chmod -R` walks a directory tree and applies the mode to every entry. That includes data files
that should never be executable and directories that need different bits from files.

```transcript
$ mkdir -p project/src
$ printf 'read me\n' > project/README
$ printf '#!/bin/sh\necho hi\n' > project/src/main.sh
$ chmod -R 755 project
$ stat -c '%A %a %n' project project/README project/src/main.sh
drwxr-xr-x 755 project
-rwxr-xr-x 755 project/README
-rwxr-xr-x 755 project/src/main.sh
```

The README is now executable. Nothing breaks immediately, but the mode is wrong and the mistake
spreads every time the tree is copied. The safer pattern is to fix directories and files
separately:

```bash
find project -type d -exec chmod 755 {} +
find project -type f -exec chmod 644 {} +
```

The capital `X` permission was invented for this problem: `chmod -R a+rX project` adds read to
everything, but adds execute only to directories (and to files that already had execute for
somebody). It is the one recursive mode worth memorising.

:::mistake "`chmod: invalid mode: ‘u+rwx,’`"
A trailing comma is invalid. Symbolic clauses are separated by commas **between** clauses, not
after the last one. The fix is `chmod u+rwx file`, or `chmod u+rwx,g+rx file` when there really are
two clauses. The same message appears for a typo such as `chmod u=rwx,,g=rx file`.
:::

:::mistake "`chmod: cannot access 'file': No such file or directory`"
`chmod` changes an existing object; it does not create one. If the path is wrong you get this
error. Check `pwd` and `ls -l` first. On the other hand, `chmod` on a **symbolic link** usually
follows the link and changes the target; use `chmod -h` only if you really mean the link itself,
and remember that Linux ignores the link's own mode during access checks.
:::

## Reading a mode aloud for the exam

When a question says *"Interpret `-rwxr-xr--`"*, answer in this order:

1. First character `-`: a regular file.
2. Owner `rwx`: read, write and execute.
3. Group `r-x`: read and execute, no write.
4. Other `r--`: read only.
5. Numeric equivalent: `754`.

For a directory, replace the first character with `d` and translate the bits using the directory
meanings from section 01. A complete answer mentions both the symbolic reading and the octal
number, because examiners award marks for each.

:::exam "Exam tip — chmod questions"
Typical questions: *"Interpret `-rwxr-xr--`"*, *"What do 755, 644 and 700 mean?"*, *"Write chmod
commands to add execute for the owner, remove write from the group, and give the owner read and
write"*, and *"Compare symbolic and numeric modes"*. For the last one, say that numeric mode sets
all nine bits at once while symbolic mode changes selected bits and can express intent such as
`u+x`. Give one example of each: `chmod 640 file` and `chmod u=rw,g=r,o= file`.
:::

:::checkpoint "Check yourself (answers in section 06)"
1. Convert `-rw-r-----` to octal, and `750` back to a symbolic directory mode.
2. What does `chmod g-w file` do if the group already has no write permission?
3. Why is `chmod -R 777 project` a bad habit, and what should you use instead?
4. What is the difference between `chmod +x file` and `chmod a+x file`?
5. After `chmod 640 f`, what does `chmod o+r f` produce in octal?
:::
