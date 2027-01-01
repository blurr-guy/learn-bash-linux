:::why "Every command in this lab — even a ten-stage pipeline — has this shape"
If you can point at a command line and say "that is the command, that is an option, that is its
argument", error messages stop being mysterious. `ls: cannot access '-l': No such file or
directory` is not a broken system; it is `ls` politely telling you that you accidentally asked it
to list a file called `-l`. This section gives you the grammar that everything else reuses.
:::

## First, the prompt is not part of the command

When you open a terminal you see something like:

```transcript
student@unix-lab:~$ 
```

That string is the **prompt**. The shell prints it when it is ready for input; you do not type it.
Everything in the lab's transcripts after the `$ ` is what you type, and the lines underneath are
what the terminal prints back. If you copy `$ ls` literally including the dollar sign, the shell
will try to expand `$` and complain. (On the other hand, `$HOME` inside a command *is* a variable —
more on that in section 03.)

The standard prompt has four pieces:

| Piece | Example | Meaning |
|---|---|---|
| Username | `student` | the account you are logged in as |
| Hostname | `unix-lab` | the machine you are connected to |
| Current directory | `~` | your current working directory; `~` is shorthand for your home directory |
| Prompt character | `$` | `$` for an ordinary user, `#` for the root (administrator) account |

Your own prompt will show your real username, host and directory. This lab always shows
`student@unix-lab:~$` so that the examples are predictable. The prompt is configurable (that is the
`PS1` variable, module 16), but it never changes what a command does.

## The grammar of a command line

Almost every command you type follows this template:

```text
command [options] [arguments]
```

Take the example `ls -l /home` and label every piece:

| Part | In `ls -l /home` | What it does |
|---|---|---|
| **Command** (program name) | `ls` | the tool to run — here, "list directory contents" |
| **Option** (flag) | `-l` | modifies *how* the tool behaves — here, "long listing" |
| **Argument** (operand) | `/home` | tells the tool *what* to act on — here, the directory `/home` |

The same command with two options:

| Part | In `ls -la /home` | Notes |
|---|---|---|
| Command | `ls` | |
| Options | `-l` and `-a` | written together as `-la`, which means exactly the same as `-l -a` |
| Argument | `/home` | the directory to list |

Options are themselves a kind of argument at the system-call level, but in everyday speech we
separate the two: **options change behaviour, arguments are the things the command works on.**
Some options also take their own value, written either attached or as the next word — for example
`date -u -d '2026-12-19' +%A` (you will meet `date` properly in section 05).

### Short options and long options

- **Short options** are one letter with a single dash: `-l`, `-a`, `-h`, `-r`. Several can be packed together: `ls -la` = `ls -l -a`.
- **Long options** are whole words with two dashes: `--all`, `--human-readable`, `--reverse`. They are easier to read inside scripts.
- `--` on its own means "stop reading options": everything after it is treated as a filename, even if it starts with a dash. `ls -- -l` lists a file literally named `-l`, if one exists.
- A dash can be part of a filename. That is why `ls - l` (with a space after the dash) is not an option at all — it is the argument `-` followed by the argument `l`.

:::tip "Order in practice"
Options normally come before arguments: `ls -l /home` reads naturally. GNU tools often accept
`ls /home -l` too, but BSD/macOS tools and many other commands do not. Stick to
`command [options] [arguments]` and your commands will work everywhere.
:::

## Case matters — everywhere

UNIX is case-sensitive in two separate ways, and beginners trip over both:

1. **Command names are case-sensitive.** `ls` exists; `LS` does not. `Date` does not exist; `date` does.
2. **File and directory names are case-sensitive.** `Report.txt`, `report.txt` and `REPORT.TXT` are three different files in the same directory. On Windows and default macOS filesystems they would usually be the same file; on Linux they are not.

<!-- verify: skip error wording differs between shells and versions -->
```transcript
$ LS
bash: LS: command not found
```

Options are case-sensitive too: `ls -l` (long listing) and `ls -L` (dereference symbolic links)
mean different things, and `date +%m` (month number) is not `date +%M` (minute).

:::mistake "The three most common first-day syntax errors"
- `ls - l` — a space between the dash and the letter. `ls` receives `-` and `l` as two operands and complains about missing files.
- `ls- l` or `ls-L` — no space between the command name and its option; the shell looks for a command literally called `ls-`.
- Typing `$ ls` including the dollar. The `$` in a transcript is a prompt, not part of the command. (In the shell, `$` starts a variable expansion, and `$ ls` tries to run the value of an empty variable.)
:::

## Builtins, external commands, and `type`

When you type a command, the shell first checks whether the name is something it can do itself. A
**builtin** is a command implemented inside the shell process itself — it has to be, because it
changes the shell's own state. `cd` cannot be an external program: a child program cannot change
its parent shell's current directory. `echo` and `pwd` also exist as builtins.

An **external command** is a file on disk, found by searching the directories listed in your `PATH`
variable. `ls`, `date`, `man` and `cat` are external programs. A third kind, **keywords**, are part
of the shell's grammar (`if`, `for`, `while`).

The `type` builtin tells you which kind a name is:

```transcript
$ type -t cd
builtin
$ type -t echo
builtin
$ type -t if
keyword
$ type -t ls
file
$ type -t man
file
```

`type -t` prints a short type word: `builtin`, `keyword`, `file`, `alias` or `function`. Plain
`type cd` is more talkative:

```transcript
$ type cd
cd is a shell builtin
```

:::note "Why `type` beats `which`"
`which` is an old external program that only searches `PATH`. Ask it about `cd` and it finds
nothing, even though `cd` works perfectly. Ask it about an alias and it usually has no idea. `type`
is a shell builtin, so it knows about aliases, functions, keywords and builtins as well as ordinary
files. In scripts, `command -v name` is the portable way to ask "would this name run, and how?".
:::

If you have configured an alias for `ls` (many desktops do, to switch on colours), your interactive
shell may answer `alias` for `type -t ls` where the transcripts above show `file`. That is
expected: the alias is a shortcut defined in your startup files (module 16).

## Quoting in one minute: why `echo` sometimes "eats" your spaces

`echo` prints its arguments separated by single spaces. That is why the shell's splitting of your
line into arguments is visible even in a one-word command:

```transcript
$ echo Hello    World
Hello World
$ echo "Hello    World"
Hello    World
$ echo 'Single quotes keep $HOME literal'
Single quotes keep $HOME literal
$ echo "Double quotes expand $USER"
Double quotes expand student
```

On line 1 the shell splits the line at the runs of spaces, so `echo` receives *two* arguments and
puts one space between them. On line 2 the double quotes make it *one* argument, spaces included.
Single quotes preserve everything literally; double quotes expand variables such as `$USER` and
command substitutions such as `$(date +%Y)`. Quoting is a big topic with its own module (04), but
the habit to start today is: **put double quotes around anything that contains spaces or a `$`.**

## Reading a few command lines

Use the grammar to predict what each line does before you run it:

| Command | Command name | Options | Arguments | Meaning |
|---|---|---|---|---|
| `ls -l /home` | `ls` | `-l` | `/home` | long listing of `/home` |
| `ls -la /home` | `ls` | `-l`, `-a` | `/home` | long listing including hidden (dot) files |
| `ls -lh /home` | `ls` | `-l`, `-h` | `/home` | same, with sizes in human units (K, M) |
| `uname -a` | `uname` | `-a` | none | all system information |
| `date +%A` | `date` | none | `+%A` is a format operand | weekday name |
| `echo "one two"` | `echo` | none | `one two` (one argument) | prints `one two` |

Notice the `date` row: a word starting with `+` is not an option (it has no dash). It is an
argument with a special meaning to `date`. Every command has its own idea of what its arguments
mean — which is exactly why you need the manual.

:::gnu "GNU vs BSD — same shape, different flags"
`ls` has the same grammar on Linux (GNU coreutils) and macOS (BSD), but some flags differ: GNU
`ls --color=auto` and `ls -h` have no identical BSD spelling, and macOS uses `ls -G` for colour.
The *shape* from this section never changes — only the option names. When you meet a flag that
works in one place and not the other, check `man <command>` on that machine.
:::

:::exam "Exam tip — command anatomy"
Be ready to identify the components of `ls -la /home` and to explain why `LS` fails.
Answer with the three named parts: command `ls`, options `-l` and `-a` combined, argument `/home`;
and explain that command names are case-sensitive, so the shell searches for a program named
`LS`, finds none on `PATH`, and reports "command not found".
:::

:::checkpoint "Check yourself"
1. In `ls -lh /var/log`, which part is the command, which are the options, and which is the argument?
2. Rewrite `ls -l -a /home` in the compact short-option form.
3. Why can `cd` not be an external program?
4. What does `type -t grep` print, and what does `type -t pwd` print? (Think before running.)
5. Why does `echo "a    b"` keep the spaces while `echo a    b` does not?
:::
