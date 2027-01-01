:::why "The manual is installed on every UNIX machine — including the exam hall"
The internet is full of outdated blog posts and answers written for a different operating system.
The **manual pages** (`man`) that ship with the system describe the exact version of the command
in front of you: every option, every argument, and often worked examples. A student who can read a
man page is never blocked; a student who only memorises flags is blocked the moment a flag changes.
This section teaches the skill of finding out, which is worth more than any single command.
:::

## Three levels of help

Think of help as a ladder: start at the quickest rung and climb only as far as you need.

| Level | Tool | Best for |
|---|---|---|
| Quick reminder | `command --help`, `help builtin` | "What was that flag called again?" |
| Full reference | `man command` | Options, arguments, files, examples, related commands |
| Locate a command | `type`, `command -v`, `which`, `whatis`, `apropos` / `man -k` | "Which command copies files?" or "Is this a builtin?" |

## `man`: the manual pages

`man ls` opens the manual page for `ls`. Manual pages are grouped into numbered **sections**, so
the same name can have several different pages depending on what it refers to. The ones you will
actually use:

| Section | Contents | Example |
|---:|---|---|
| **1** | User commands — programs you run in the shell | `man 1 ls`, `man 1 date` |
| **2** | System calls — the C functions that ask the kernel for something | `man 2 open` |
| **3** | Library functions — C library routines | `man 3 printf` |
| **5** | File formats and configuration files | `man 5 passwd`, `man 5 hosts` |
| **7** | Conventions, standards and miscellany | `man 7 glob`, `man 7 signal` |
| **8** | System administration commands (usually root) | `man 8 shutdown` |

`man passwd` shows the *command* (section 1) because that is the first page found; `man 5 passwd`
shows the *file format* of `/etc/passwd` — a distinction that matters in module 05. Sections 2, 3
and 8 become important in the C and process modules.

### What a manual page looks like

A typical page has the same skeleton every time. Here is an abridged excerpt from `man 1 ls`
(layout varies slightly with the viewer width):

```text
LS(1)                            User Commands                           LS(1)

NAME
       ls - list directory contents

SYNOPSIS
       ls [OPTION]... [FILE]...

DESCRIPTION
       List information about the FILEs (the current directory by default).
       Sort entries alphabetically if none of -cftuvSUX nor --sort is specified.

OPTIONS
       -a, --all
              do not ignore entries starting with .

       -l     use a long listing format

SEE ALSO
       Full documentation at: <https://www.gnu.org/software/coreutils/ls>
```

| Part | What to look for |
|---|---|
| **NAME** | a one-line summary — perfect for a quick reminder |
| **SYNOPSIS** | the syntax template (see the next table) |
| **DESCRIPTION** | the plain-language explanation of what the command does |
| **OPTIONS** | every flag, with its long spelling and meaning |
| **EXAMPLES** | short real command lines (some pages have this section; always look for it) |
| **SEE ALSO** | related commands and pages |
| **EXIT STATUS**, **FILES**, **NOTES** | details worth reading once the basics make sense |

### Reading the SYNOPSIS like a pro

The synopsis is compressed notation, not literal syntax. You never type the square brackets or the
dots:

| Notation | Means |
|---|---|
| `command` in bold | literal word you type |
| *argument* in italics / capitals | placeholder you replace with your own value |
| `[ ... ]` | optional — may be left out |
| `...` | may be repeated |
| `a \| b` | one or the other (alternation) |
| `{ ... }` | a group, often with `\|` inside to choose one |

So `ls [OPTION]... [FILE]...` reads: *"run `ls`, optionally with any number of options, optionally
with any number of files or directories; with neither, it lists the current directory."* And
`date [OPTION]... [+FORMAT]` tells you that the `+FORMAT` argument is optional, which is why plain
`date` works.

### Moving around inside `man`

`man` hands the page to a *pager* (`less` by default). The keys you need are:

| Key | Action |
|---|---|
| `Space` or `Page Down` | scroll down one screen; `b` scrolls back |
| `↓` / `↑` or `j` / `k` | scroll one line |
| `/word` then `Enter` | search forward for `word` (for example `/recursive`) |
| `n` / `N` | jump to the next / previous match |
| `g` / `G` | jump to the top / bottom |
| `h` | pager help |
| **`q`** | **quit and return to your prompt** |

:::mistake "Stuck on a screen you cannot leave?"
If the terminal seems frozen after `man something`, you are probably inside the pager. Press `q`.
The same key quits `less`, `more` and most other viewers. (If you genuinely cannot tell, `Ctrl+C`
abandons the program — remember it for the rest of the lab.)
:::

## Quick help: `--help` and the `help` builtin

Most GNU commands accept `--help` and print a compact usage summary — the whole option list laid
out in one screenful, without a pager:

```transcript
$ ls --help | head -n 3
Usage: ls [OPTION]... [FILE]...
List information about the FILEs (the current directory by default).
Sort entries alphabetically if none of -cftuvSUX nor --sort is specified.
```

(The `| head -n 3` part means "send the output into `head` and show only its first three lines" —
pipes are module 06. For now, read it as "show just the top of the help".)

**Builtins do not have `--help`.** They are not separate programs, so the shell provides its own
`help` command instead:

```transcript
$ type -t cd
builtin
$ type -t ls
file
$ help -d cd
cd - Change the shell working directory.
```

`help` with no arguments lists every builtin; `help cd` prints the full entry for `cd`; `help -d cd`
prints only the one-line summary. Try `help help` to see the options.

:::tip "`--help`, not `-h`"
`-h` is *not* a universal help flag. In `ls`, `df` and `du`, `-h` means **human-readable** sizes
(`4.0K` instead of `4096`). In other tools `-h` really is help, and in some it means something else
entirely. When you want help, spell it out as `--help` (for GNU tools) or read `man`.
:::

## Locating a command: `type`, `which`, `command -v`

Sometimes you know a name and want to know what it is, or you remember a job and need its name.

| Command | Example | What it tells you | Good for |
|---|---|---|---|
| `type name` | `type cd` → `cd is a shell builtin` | what the shell will actually run: builtin, alias, function, keyword or file | interactive detective work |
| `type -t name` | `type -t ls` → `file` | just the type word: `builtin`, `alias`, `file`, `function`, `keyword` | scripts; decisions |
| `command -v name` | `command -v ls` → `/usr/bin/ls` | the path or name the shell would use; prints nothing if unknown | portable scripts (POSIX) |
| `which name` | `which ls` → `/usr/bin/ls` | searches only `PATH`; ignores builtins and aliases | quick look, not scripts |

The classic trap: `which cd` prints nothing, yet `cd` obviously works. That is because `cd` is a
builtin and `which` only looks for files in `PATH`. Use `type cd` or `command -v cd`.

## Finding a command by description: `whatis`, `apropos`, `man -k`

You do not need to remember the name of a command to find it.

```text
$ whatis ls
ls (1)               - list directory contents

$ apropos "copy a file"
cp (1)               - copy files and directories
```

- **`whatis name`** (equivalently `man -f name`) shows the one-line NAME summary from the manual, or reports that nothing was found.
- **`apropos word`** (equivalently `man -k word`) searches the summaries of *every* manual page for a keyword. Quote multi-word phrases: `apropos "remove directory"`.
- Both depend on a pre-built index of manual pages. If they say nothing was found and you suspect the index is missing, `man <command>` still works.

<!-- verify: skip depends on which manual pages are installed and on the man-db index -->
```transcript
$ whatis date
date (1)             - print or set the system date and time
$ apropos "list directory"
dir (1)              - list directory contents
ls (1)               - list directory contents
```

:::note "Beyond the basics"
`info command` shows GNU's hyperlinked manual for tools that have one (not every system installs the `info` reader). `command --version` tells you exactly which implementation you have, which is the first thing to check when an option behaves differently from a tutorial. `history` shows commands you have typed before (module 15) and `Ctrl+R` searches that history — often faster than any manual.
:::

## The help-seeking recipe

When you meet an unfamiliar command, work down this list before asking anyone:

1. **What is it?** `type -t name` — builtin, alias or file?
2. **Any quick usage?** `name --help`, or `help name` for a builtin.
3. **Read the manual.** `man name` — skim NAME and SYNOPSIS, then search inside with `/keyword` (for example `/recursive` or `/example`).
4. **Read the EXAMPLES section** if the page has one; it is usually near the end.
5. **Don't know the name?** `apropos keyword` or `man -k keyword`.
6. **Related tools:** look at **SEE ALSO** at the bottom of the page.
7. **Behaviour differs from a tutorial?** `name --version` — maybe the tutorial was written for GNU and you have BSD, or the other way round.

:::gnu "GNU vs BSD — help differs too"
GNU tools (Linux) almost always support `--help` and `--version`, and many accept long options
like `--all`. BSD tools (macOS) follow the older style: short options are reliable, long options
are patchy, and `--help` may print only a terse usage line. `man` exists on both and is the one
source you can trust everywhere. On a fresh macOS, `apropos`/`whatis` may print nothing until
their index is built.
:::

:::exam "Exam tip — man pages and command types"
Be ready to name the **sections of a man page** (NAME, SYNOPSIS, DESCRIPTION, OPTIONS, SEE ALSO),
give examples like `man ls`, `man date`, `man ps`, and explain the difference between a builtin and an
external command. Be ready to explain `ls [OPTION]... [FILE]...` symbol by symbol, and to say why
`type cd` reports a builtin while `type ls` reports a file.
:::

:::tryit "Two minutes with the manual"
Safe to run anywhere (they only read documentation):

```bash
man 1 ls
man 5 passwd
help -d cd
type -t grep
```

Inside `man 1 ls`, search for `/human`, read the entry, then press `q` to come back.
:::

:::checkpoint "Check yourself"
1. Which man section would you read for the file `/etc/passwd`? For the `ls` command?
2. Translate `date [OPTION]... [+FORMAT]` into an English sentence.
3. What does `type -t pwd` print? What does `which cd` print, and why is it different?
4. Which key quits a man page? Which key searches inside it?
5. You remember a command "prints the calendar" but not its name. Which command searches manual summaries?
:::
