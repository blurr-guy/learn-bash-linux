:::why "The same file has many names; you need to know which one you are using"
`cat notes.txt` and `cat /home/student/notes.txt` can open the same bytes, but only one of them keeps
working after you `cd` somewhere else. Most "file not found" errors are not about missing files at
all — they are about a relative path being resolved from an unexpected directory. This section
teaches you to say exactly where you are and exactly which route you mean.
:::

## Where am I? `pwd`

The shell keeps one piece of state that matters constantly: the **current working directory**
(CWD), sometimes just "the working directory" or "where you are". Every relative path is resolved
from it. The builtin `pwd` (print working directory) shows it as an absolute path.

```text
$ pwd
/home/student
```

`pwd` has two modes that matter when symbolic links are involved:

| Command | Meaning |
|---|---|
| `pwd` or `pwd -L` | **logical** path: the route you took, symlinks not resolved |
| `pwd -P` | **physical** path: every symlink resolved to the real directory |

If `/home/student/work` is a symlink to `/srv/projects`, then after `cd /home/student/work`,
`pwd` may print `/home/student/work` while `pwd -P` prints `/srv/projects`. Both name the same
directory. The shell prefers the logical form because it is shorter and matches what you typed.

:::note "PWD and OLDPWD"
The shell stores the current directory in the variable `PWD` and the previous one in `OLDPWD`.
`pwd` prints `PWD`; `cd -` uses `OLDPWD`. You can inspect them with `echo "$PWD"` and
`echo "$OLDPWD"`. They are ordinary variables, so quoting rules from module 04 apply.
:::

## Absolute paths: the full route from `/`

An **absolute path** always starts with `/`. It is complete on its own and means the same thing no
matter which directory you are standing in:

```text
/etc/hosts
/usr/bin/ls
/home/student/projects/main.c
```

Because it starts at the root, an absolute path is unambiguous. That is why scripts and
configuration files usually use absolute paths: a script may be started from any directory.

A single `/` is both the root directory and the separator. `/etc` means "the entry `etc` inside the
root", not "a directory called nothing followed by etc". Two consecutive slashes (`//etc`) are
treated as one by Linux, but writing them is a bad habit; it makes paths harder to read and behaves
differently on some network filesystems.

## Relative paths: the route from here

A **relative path** does not start with `/`. It is resolved from the current working directory:

| You are in | You type | You reach |
|---|---|---|
| `/home/student` | `notes.txt` | `/home/student/notes.txt` |
| `/home/student` | `projects/main.c` | `/home/student/projects/main.c` |
| `/home/student` | `../priya/cv.pdf` | `/home/priya/cv.pdf` |
| `/` | `etc/hosts` | `/etc/hosts` |

Relative paths are shorter and survive a move of the whole tree, which is why they are convenient
inside a project. Their weakness is that they depend on where you are: the same text can mean
different files in different directories.

### The three special components

| Component | Meaning | Example |
|---|---|---|
| `.` | this directory | `./script.sh` runs the script in the current directory |
| `..` | the parent directory | `../docs` is the sibling `docs` of the current directory |
| `~` | your home directory (shell expansion) | `~/notes.txt` |

`.` and `..` are real directory entries, present in every directory. That is why `ls -a` shows them
even in an empty directory. `~` is different: it is expanded by the **shell** before the command
runs, so the program never sees a tilde. `~` alone is your home; `~priya` is user `priya`'s home if
that account exists.

:::warning "`..` from the root stays at the root"
`/..` is `/`, because the root has no parent. Similarly, `cd ..` at `/` leaves you at `/`. Do not
expect an error; the kernel defines the root's parent as itself. This is also why a path like
`../../../..` is harmless once it reaches the root.
:::

## Moving with `cd`

`cd` (change directory) is a shell builtin. It must be a builtin: a child process cannot change its
parent shell's working directory. Its forms are worth learning as a table:

| Command | Where it takes you |
|---|---|
| `cd /var/log` | the absolute path `/var/log` |
| `cd logs` | the subdirectory `logs` of the current directory |
| `cd ..` | the parent directory |
| `cd ../..` | two levels up |
| `cd ~` or `cd` | your home directory (`$HOME`) |
| `cd -` | the previous directory (`$OLDPWD`), and it prints the new path |
| `cd /` | the root directory |
| `cd .` | nowhere — the current directory (useful in scripts to test access) |

`cd` with no argument is the shortest way home. `cd -` is the "back" button of the shell; it swaps
the current and previous directories, so typing it twice returns you where you started.

```transcript
$ mkdir -p work/logs
$ printf 'line\n' > work/logs/app.log
$ cd work
$ ls -1
logs
$ cd logs
$ ls -1
app.log
$ cd ..
$ ls -1
logs
```

Now use `cd -` to bounce between two directories. It prints the directory it moved to, so redirect
that line when you only want the listing:

```transcript
$ mkdir -p work/logs
$ printf 'line\n' > work/logs/app.log
$ cd work
$ cd logs
$ cd ../..
$ cd - >/dev/null
$ ls -1
app.log
```

After `cd ../..` we were two levels above `logs`; `cd -` returned to `logs`, and `ls` shows the file
again. Finally, `cd` with no argument goes home:

```transcript
$ cd
$ test "$PWD" = "$HOME" && echo "home: yes"
home: yes
```

The `test` command succeeds only when the two strings are equal; `&&` runs the `echo` only on
success. You will meet both properly in module 08, but they are useful for proving a claim now.

## Absolute or relative? Choosing deliberately

| Situation | Better choice | Reason |
|---|---|---|
| A script that must run from any directory | absolute, or compute the script's own directory | the caller's CWD is unknown |
| A path inside a project you may move | relative | the project stays self-contained |
| A one-off command in your home | relative (`cd docs`, `ls ../logs`) | shorter to type |
| A configuration file that points at a data directory | absolute | services start in unpredictable directories |
| A command that creates a file in the current directory | bare name (`report.txt`) | it means "here", which is what you want |

A useful habit: when a relative path fails, run `pwd` and then `ls` on the first component. You will
see immediately whether you are one level too deep or too shallow.

:::mistake "`cd..` without a space"
`cd..` is not a command. The shell reads the whole word as the command name and searches `PATH`:

```text
$ cd..
bash: cd..: command not found
```

`cd` is a command; `..` is its argument. They need a space: `cd ..`. The same applies to `cd/` and
`cd~`, which are also single unknown words. (In some shells a `cd..` alias exists; do not rely on it.)
:::

:::tip "Tab completion is a path debugger"
Type `cd wor<Tab>` and the shell completes `work/`. If completion beeps or shows several options,
the path component you typed does not match exactly one entry. That is faster than running `ls`
after every guess, and it catches typos and case errors before you press Enter.
:::

:::exam "Exam tip — absolute versus relative"
A standard question gives a directory and a relative path and asks for the absolute result, or the
reverse. Show the working: start at the given directory, apply each `..` by removing one component,
apply `.` by doing nothing, then append the remaining components. For example, from
`/home/student/projects/src`, the path `../../docs/./guide.md` becomes `/home/student/docs/guide.md`.
State that an absolute path begins with `/` and is independent of the CWD; a relative path is
resolved from the CWD.
:::

:::checkpoint "Check yourself"
1. What does `pwd` print, and what is the difference between `pwd` and `pwd -P`?
2. From `/home/student/projects`, what is the absolute path for `../notes/todo.txt`?
3. What do `.` and `..` mean, and why does `ls -a` show them?
4. Which command takes you home: `cd /`, `cd ~`, or both? Explain.
5. What does `cd -` do, and where does it get the directory name?
6. Why must `cd` be a shell builtin rather than an external program?
:::
