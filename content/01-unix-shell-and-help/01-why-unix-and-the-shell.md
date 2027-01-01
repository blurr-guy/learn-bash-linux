:::why "History is not trivia — it explains the quirks"
You could memorise a list of commands and still feel lost the moment something behaves oddly. The
reason `LS` fails while `ls` works, why one tool prints error messages on a second channel, and why
both "System V" and "BSD" exist at all come from the same fifty-year story.
Learn the shape of UNIX once and the rest of the lab has somewhere to hang.
:::

## What UNIX actually is

**UNIX** is a family of **multiuser, multitasking operating systems** that began at **Bell Labs in
1969**. Ken Thompson wrote the first version for a little-used PDP-7; Dennis Ritchie and Thompson
then rewrote it in the **C programming language** (1972–1973). That rewrite was the accident that
changed computing: because C could be compiled for almost any processor, UNIX could be **ported**
to new machines instead of being rewritten for each one.

From those Bell Labs roots two big lineages grew:

| Family | Where it came from | Reputation |
|---|---|---|
| **System V** | AT&T's commercial UNIX releases | Heavyweight, formal, the "official" line; commands such as `sh`, `ps`, `tar` took one shape |
| **BSD** | Berkeley (California) | Academic, networked, adopted by Sun, macOS and the internet's early servers; some tools took different flags |

Because vendors drifted apart, the **POSIX** standard was written to define a common core of
behaviour. When people say a system is "UNIX-like", they usually mean it follows POSIX closely
enough that shell scripts and C programs behave the same way.

In **1991**, a Finnish student named **Linus Torvalds** released the first version of the **Linux
kernel**. A kernel is not a complete operating system: Linus's kernel was combined with the GNU
project's compiler, shell and utilities to produce **GNU/Linux** — the system that runs most web
servers, Android phones, cloud machines and, very likely, the computer you are learning on.

:::note "UNIX, Linux, and macOS in one breath"
- **UNIX** is the original operating system and the standards family it produced.
- **Linux** is a kernel written from scratch; a *Linux distribution* (Ubuntu, Fedora, Debian, Kali…) is Linux plus GNU tools, a package manager and a desktop.
- **macOS** is UNIX-certified: its core (Darwin) descends from BSD and Mach.
- This lab's commands work on Linux and macOS. Where GNU and BSD versions of a tool differ, you will see a **GNU vs BSD** callout like the one later in this module.
:::

## Characteristics you will be tested on

The defining features of UNIX are not just definitions — each one
shows up as a command you will use later in the lab.

| Feature | What it means | Where you meet it in the lab |
|---|---|---|
| **Multiuser** | Many people can use one machine at the same time, each with their own account and files | `whoami`, `id`, permissions, modules 03 and 05 |
| **Multitasking** | One user can run many programs at once | background jobs, `ps`, `kill`, module 13 |
| **Portability** | Written in C, so it runs on many kinds of hardware | almost every command here behaves the same on your laptop and a server |
| **Hierarchical file system** | Everything lives in one tree that starts at `/` | paths, `cd`, `ls`, module 02 |
| **Everything is a file** | Devices, directories and even process details are reached through the file system | `/dev/null`, `/proc`, modules 06 and 13 |
| **Plain-text configuration** | Settings live in readable text files, not hidden binary blobs | `/etc/passwd`, `.bashrc`, module 16 |
| **Small tools that compose** | Each command does one job well; pipes join them into bigger jobs | `grep`, `sort`, `wc`, modules 07–11 |
| **Security and permissions** | Every process runs as a user, and files carry owner/group/mode bits | `ls -l`, `chmod`, module 05 |
| **Command-line interface** | You can drive the whole system by typed commands, and script it | every module from here on |
| **Case sensitivity** | `Report.txt` and `report.txt` are two different files; `ls` and `LS` are two different commands | section 02 |

## The architecture: kernel, shell, and you

A UNIX system is built in layers. You sit at the top and type a command; the shell translates it;
the kernel makes the hardware do the work.

```text
            +---------------------------------------------------+
  YOU  ---> |  Applications and utilities   (ls, grep, awk, ...) |
            +---------------------------------------------------+
            |  Shell                        (bash, zsh, sh)       |
            |  a command interpreter: reads, parses, expands     |
            +---------------------------------------------------+
            |  Kernel                                            |
            |  manages processes, memory, files, devices         |
            +---------------------------------------------------+
            |  Hardware                                          |
            |  CPU, RAM, disks, network cards, keyboard, screen  |
            +---------------------------------------------------+
```

The two middle layers are easy to confuse, so keep their jobs separate:

| | Kernel | Shell |
|---|---|---|
| **What it is** | The core program loaded at boot; the only code that talks directly to hardware | An ordinary program that reads commands and asks the kernel to run them |
| **Main duties** | Process scheduling and memory management, file system access, device drivers, permissions and security enforcement | Parse the command line, perform expansions and redirection, set up pipes, find and launch commands, give you a prompt |
| **Sees your typing?** | No | Yes — this is what prints the prompt and reads what you type |
| **Can you replace it?** | No (the system stops without it) | Yes: `bash`, `zsh`, `sh`, `dash`, `ksh` are different shells with the same kernel underneath |

### Terminal, shell, Bash — three different words

- A **terminal** (more precisely a *terminal emulator*) is the window or app that shows text and sends your keystrokes to a program. GNOME Terminal, Konsole, iTerm2, VS Code's integrated terminal and the text console are terminals.
- A **shell** is the program running *inside* that terminal. It prints the prompt, reads your line, runs the command and shows the result.
- **Bash** (*Bourne-Again SHell*) is the most common shell on Linux and the shell this lab teaches. It is a modern successor to Stephen Bourne's original `sh`.
- A **command** is a single instruction to the shell. A **process** is a command that is running in memory. A **program** is the file on disk that a process is created from. (Module 13 goes deep on processes.)

:::story "Why 'everything is a file' matters"
When a program writes to a terminal it writes bytes to a file-like object; when it reads keyboard
input it reads from another one; the same functions that open a text file can open `/dev/null`, and
a disk's health can be read from `/proc`. Because the interface is uniform, small commands can be
chained almost anywhere. The *pipe* — sending one command's output straight into the next — is the
feature the rest of the lab builds everything on.
:::

## What happens when you press Enter

The command cycle, in the order the system performs it:

1. **The shell prints the prompt** and waits for a line.
2. **You type a command** and press Enter.
3. **The shell parses the line** into a command name, options and arguments, and performs expansions (variables, `$(...)`, wildcards).
4. **The shell looks up the command.** Is it a *builtin* like `cd` or `echo` that lives inside the shell itself, or an *external command* like `ls` that must be found on the `PATH`?
5. **A new process is created and the program is loaded** by the kernel. This is the famous *fork + exec* pair you will meet again in modules 13 and 38.
6. **The program runs**, reads or writes files, and prints output to the terminal.
7. **The program exits with a status** (0 means success), the shell stores it in `$?`, and the prompt comes back.

You do not need to manage any of those steps by hand yet. The point is that when a command fails,
the error message tells you *which* step went wrong: a typo in the command name is step 4; a file
that "does not exist" is often step 3 (you are in the wrong directory) or the program in step 6.

## Why learning the shell is not the same as learning a programming language

A programming language asks you to describe a computation; a shell asks you to **launch and connect
other programs**. Shell syntax is small and strange because it grew around the job of gluing tools
together. That is why this lab follows the pattern **understand the problem → run the stock tool →
then automate the tool with Bash**. By the time you reach Part B you will have used every utility
you later script.

Every lesson in this lab also follows a pattern: each section begins with **why** it matters, shows
**verified transcripts** (the `$` lines are commands you type, the lines below are their output),
and ends with callouts for exam tips, GNU vs BSD differences and checkpoints.

:::exam "Exam tip — definitions to know"
Expect short-answer questions such as *"Define UNIX and list four of its features"*, *"Differentiate
UNIX from Linux"*, *"Differentiate System V and BSD"*, *"Explain the architecture of UNIX"*, and
*"List the duties of the kernel and the shell"*. Use the vocabulary from this section: multiuser,
multitasking, portability, hierarchical file system, kernel, shell, utility, POSIX, GNU/Linux.
:::

:::checkpoint "Check yourself (answers in the last section)"
1. In one sentence, what is the difference between a kernel and a shell?
2. Who wrote the first UNIX, where, and in which year? What language was it rewritten in, and why does that matter?
3. Name four characteristics of UNIX.
4. What are the three layers between you and the hardware?
5. True or false: Linux is a UNIX-certified operating system.
:::
