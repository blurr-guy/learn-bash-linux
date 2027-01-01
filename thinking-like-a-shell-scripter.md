# Think Like a Shell Scripter

Command syntax is the easy part. The harder skill — the one that separates someone who memorised
`grep` flags from someone who can sit down in front of an unfamiliar problem and solve it with the
shell — is a way of breaking work into small, testable steps. This guide describes that mental
model. Read it once now, then come back after Module 07 (pipes) and Module 19 (first script); it
will mean more each time.

:::why "Why a mental model beats a longer list of flags"
Real tasks never arrive pre-labelled "use `sed` here". They arrive as *"the nightly backup didn't
run"*, *"which students failed more than two assignments?"* or *"rename these 400 reports"*. A
mental model tells you how to turn that sentence into data flowing through commands, how to test
each step before trusting it, and when the shell is the wrong tool altogether.
:::

## 1. The shell is a text machine with four moving parts

Almost every command you type goes through the same four stages:

1. **Expansion** — the shell replaces `$var`, `$(cmd)`, `$((math))`, `~`, brace lists and globs
   with text. This happens *before* the command runs.
2. **Splitting into words** — after expansion, unquoted results are split on whitespace (more
   precisely, on `IFS`). This is where unquoted variables and spaces cause bugs.
3. **Connecting streams** — redirections and pipes wire the process's standard input (fd 0),
   standard output (fd 1) and standard error (fd 2) to files or to other processes.
4. **Running and reporting** — the shell asks the kernel to run the command and collects its
   **exit status** (`0` = success).

Once you see these four stages, most "mysterious" shell behaviour becomes predictable. `echo
"$HOME/My Files"` works because the expansion is quoted, so stage 2 does not split it. `cat *.log
> all.log` is dangerous when `all.log` already matches `*.log`, because stage 1 expands the glob
before `cat` even starts. `grep x file | wc -l` counts matches because stage 3 connects one
process's output to the next one's input.

**Rule of thumb:** when a command surprises you, ask *which stage produced this word or stream?*
The answer is almost always expansion or splitting.

## 2. Data has a shape: streams, lines, exit codes

In a language like Python you design classes and data structures. In the shell you design
**contracts between commands**, and there are only three kinds of contract:

| Channel | What travels on it | Contract |
|---|---|---|
| Standard output (fd 1) | the **data** the command produces | usually one record per line of plain text, so it can feed the next filter |
| Standard error (fd 2) | **diagnostics** for humans | never mixed into the data stream, so it cannot corrupt a pipeline |
| Exit status | one integer, `0`–`255` | `0` means "the job succeeded"; anything else means "it did not" |

Designing "the UNIX way" means making each command good at one thing and predictable at these
three boundaries. A filter reads lines, writes lines, sends complaints to stderr and sets an exit
status. When every tool obeys that contract, pipes compose without surprises: `grep` does not care
whether its input came from a file, `curl` or another `grep`.

Practical consequences:

- Put **data on stdout** and **messages on stderr**: `printf 'processed %d files\n' "$n" >&2`.
  Then `script.sh > report.txt` keeps the chatter on screen and only the report in the file.
- Make success and failure **mean something**: exit `0` only when the job really succeeded, and
  non-zero with a useful stderr message otherwise.
- Prefer **line-oriented text** between your own commands. "One record per line, fields separated
  by a single delimiter" is the universal interface that `cut`, `sort`, `awk`, `grep` and `while
  read` all understand.

## 3. The five-question method

Before writing any pipeline or script, answer these five questions — in writing if the task is
big enough:

1. **Input:** Where does the data come from, and what does one record look like? (A log line? A
   CSV row with a header? A list of file paths?)
2. **Transformation:** What is the smallest sequence of changes that turns the input into the
   output? Filter first (throw away what you do not need), then rearrange, then summarise.
3. **Output:** What exact shape must the answer have — a count, a sorted list, a file, a
   directory of renamed files? Does it need to be deterministic (sorted) so it can be compared?
4. **Failure:** What could go wrong — missing file, empty input, a line without the expected
   field, a permission error, an interrupted run — and what should the script do then?
5. **Proof:** How will I know it is right? A tiny hand-made input with a known answer, a count
   that should match, a second independent command that confirms the result.

Most failed scripts skip question 3 or 5. A script that produces "roughly the right output" but
cannot say what exact output it expects is not finished.

## 4. Build pipelines one elbow at a time

Do not write a six-stage pipeline in one go and hope. Type one stage, look at a few lines, then
add the next stage. Each `|` is an elbow where you can stop and check the data.

A real example using the lab's fake web-server log (`data/access.log`): **"Which client IPs
caused the most 404 responses?"**

```bash
# Stage 1 — filter: which lines are 404 responses? Look before going on.
grep '" 404 ' data/access.log | head -n 3

# Stage 2 — project: keep just the client IP (the first whitespace-separated field).
grep '" 404 ' data/access.log | awk '{print $1}' | head -n 3

# Stage 3 — count: sort identical lines so uniq can count them, then sort biggest first.
grep '" 404 ' data/access.log | awk '{print $1}' | sort | uniq -c | sort -rn | head -n 5
```

The last stage prints:

```text
    229 198.51.100.77
     20 203.0.113.45
     12 198.51.100.40
     12 192.0.2.23
     11 192.0.2.10
```

Notice the thinking visible in the command:

- **Filter early.** Only 353 of the 5000 lines are 404s; everything after stage 1 works on a
  smaller stream.
- **Project early too.** Stage 2 throws away everything except the IP, so stage 3 only compares
  short lines.
- **Sort before `uniq -c`.** `uniq` only collapses *adjacent* duplicates; without `sort` the counts
  would be wrong.
- **`sort -rn` last.** Numeric, reverse, so the biggest count is on top. `sort -rn` after `uniq -c`
  sorts on the count because it is the first field; for larger reports you can pipe through `tee`
  at any elbow to save an intermediate result:
  `... | sort | uniq -c | tee counts.txt | sort -rn | head`.

When a pipeline gives a surprising answer, put `head` or `wc -l` after each stage until the stage
that changes the data stops matching what you expected. That is debugging by observation instead
of guessing.

## 5. Quoting discipline: five rules that prevent most bugs

Expansion and splitting (stage 1 and 2) are where shell scripts break. Five habits cover nearly
everything:

1. **Quote every expansion.** Write `"$name"`, `"$HOME"`, `"$(command)"`, `"$@"`. An unquoted
   variable that happens to contain a space splits into two arguments; one that contains `*`
   expands into a list of files; an empty one can make an option vanish.
2. **`"$@"`, never `$@` or `$*`.** `"$@"` passes each positional parameter as its own argument,
   spaces and all. `$@` re-splits them; `"$*"` glues them into one word.
3. **Single quotes for literals, double quotes for expansions.** `'$HOME'` is six literal
   characters; `"$HOME"` is your home directory. When in doubt and you need no expansion, single
   quotes are the safest thing you can type.
4. **Pass data through variables and arrays, not through re-parsing text.** `files=(*.txt)`
   followed by `for f in "${files[@]}"` survives spaces and newlines in names; `for f in $(ls)`
   does not.
5. **`printf`, not `echo`, when data is arbitrary.** `printf '%s\n' "$line"` never treats `-n`,
   `-e` or a leading `-` as an option, and never interprets backslashes in the data.

Test your quoting with hostile input — spaces, `*`, a leading `-`, an empty string, a newline.
If your script survives those, it will survive real data.

## 6. Treat failure as data, not as an afterthought

A command tells you it failed in two ways: a **non-zero exit status** and a **message on stderr**.
A robust script watches both.

- **Check before you act.** `cd "$dir" || exit 1` — never assume `cd` worked; the next `rm` might
  then run in the wrong directory.
- **Use strict mode at the top of scripts:**
  `set -euo pipefail` — exit on an unhandled failure, error on an unset variable, and make a
  pipeline fail if any stage fails (without `pipefail`, `grep x missing | wc -l` silently prints
  `0`).
- **Know what strict mode does not catch.** `set -e` ignores failures in `if`/`while` conditions
  and on the left of `||` and `&&`; it also does not protect arithmetic like `((count++))` when
  `count` starts at 0. Where a command may legitimately fail, handle it explicitly:
  `if grep -q "$user" users.txt; then ...; fi`.
- **Write errors to stderr with context:** `printf 'error: cannot read %s\n' "$file" >&2; exit 1`.
- **Validate arguments up front:** check `$#`, test readability with `[[ -r $file ]]`, and print
  usage on failure.
- **Clean up on every exit path.** Create scratch space with `tmp="$(mktemp -d)"` and register
  `trap 'rm -rf "$tmp"' EXIT`; the trap runs whether the script succeeds, fails or is interrupted.

Robustness is not about never failing; it is about failing **loudly, early and safely** rather
than continuing with half-valid data.

## 7. Safety habits in the real shell

The shell will happily do exactly what you typed, including the destructive parts. Build reflexes
before you build scripts:

| Risk | Habit |
|---|---|
| `rm -rf "$dir/"` with an empty `dir` becomes `rm -rf /` | require non-empty input: `rm -rf -- "${dir:?directory must be set}"` |
| a variable starting with `-` becomes an option | put `--` before file operands: `rm -f -- "$file"`, `grep -- "$pattern" file` |
| `*.log` matches nothing and stays literal | check `[[ -e $f ]] || continue` in loops |
| overwriting a file by accident | use `set -o noclobber`, `cp -i`, or test `[[ -e $out ]]` first |
| half-written temporary files | write to `$tmp` in the same directory, then `mv` (atomic rename) |
| pipeline runs out of control | test with `head` first; preview destructive stages with `printf` |
| running as root | work as an ordinary user; never `sudo` inside a script unless the script's entire purpose is system administration |
| untrusted input reaching `eval` or unquoted expansion | never use `eval` on data; quote and validate instead |

The same principle applies to *where* commands run. This lab confines all your practice to
`workspace/` and throw-away scratch directories created by the checker. Make it a habit: before a
destructive command, know your current directory (`pwd`) and preview the file list (`ls` or
`printf '%s\n' ...`).

## 8. From one-liner to script

A command you can type in one line is already a script waiting to happen. Promote a pipeline to a
script when it needs any of these:

- **parameters** — a file name, a pattern, a limit that changes from run to run;
- **a name** — you type it more than twice;
- **validation and messages** — it must explain what it is doing and fail cleanly;
- **reuse or scheduling** — it will run from cron, a hook or another teammate.

The skeleton of a well-behaved script is always the same:

```bash
#!/usr/bin/env bash
# report-404.sh — count 404 responses per client IP in a web log.
# Usage: report-404.sh LOGFILE [TOP_N]
set -euo pipefail
IFS=$'\n\t'

usage() {
  printf 'Usage: %s LOGFILE [TOP_N]\n' "${0##*/}" >&2
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

main() {
  [ "$#" -ge 1 ] && [ "$#" -le 2 ] || { usage; exit 2; }
  local log="$1"
  local top="${2:-5}"
  [[ -r "$log" ]] || die "cannot read log file: $log"
  [[ "$top" =~ ^[0-9]+$ ]] && (( top > 0 )) || die "TOP_N must be a positive integer: $top"

  grep '" 404 ' -- "$log" \
    | awk '{print $1}' \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -n "$top"
}

main "$@"
```

Why it is shaped like this:

- A **shebang** that finds Bash anywhere (`#!/usr/bin/env bash`) and **strict mode** on line 3.
- A short **header comment** saying what the script does and how to call it.
- **`main`** keeps the whole script readable and makes calling `main "$@"` the only top-level
  action. `local` variables cannot leak out of a function.
- Inputs are **validated before** any work starts, and every failure goes to stderr with a
  non-zero exit code.
- The **pipeline is identical** to the one you prototyped at the prompt. That is the point of
  stage-by-stage construction: the script should contain no new logic you have not already seen
  work on real data.

Then test the script on three inputs: the real data, an **empty** file, and a hand-made **tiny**
example whose answer you know. Run `bash -n script.sh` for syntax and `shellcheck script.sh` for
the traps you did not think of. Only after that schedule it or share it.

## 9. When *not* to use the shell

The shell is a glue language, not a general-purpose programming language. Reach for something else
when:

- **The data has real structure** — nested JSON, quoted CSV fields containing commas and newlines,
  binary formats. Use `jq`, `python3` or a small C program; a shell pipeline over CSV breaks on the
  first field that contains a comma.
- **You need real data structures or floating-point maths** — associative arrays get you partway in
  Bash, but trees, sorting records by several keys and decimal arithmetic are clearer in `awk`,
  Python or Perl.
- **The job is CPU-heavy or processes millions of lines** — a pipeline of five tools is fast, but
  one `awk` or Python program is usually faster and easier to read.
- **You need concurrency, retries over network protocols, or cryptography** — use a language with
  libraries. Shell out to the shell for the parts it is good at.
- **The script would be longer than about 150 lines with functions, arrays and parsing** — it has
  outgrown Bash; rewrite it in Python and keep the shell wrapper small.

Knowing this boundary is part of thinking like a shell scripter: the goal is the smallest reliable
tool for the job, not the most shell syntax.

## 10. A checklist before you call it done

- [ ] One purpose, stated in the header comment and in `usage()`.
- [ ] Every expansion quoted; `"$@"` used to forward arguments; `printf` for data.
- [ ] Inputs validated; missing files, empty input, bad numbers and absent commands all handled.
- [ ] `set -euo pipefail` present, and legitimate failures handled explicitly in `if` / `||`.
- [ ] Errors printed to stderr with context, and a non-zero exit status returned.
- [ ] Temporary files created with `mktemp` and removed by an `EXIT` trap.
- [ ] Destructive commands guarded (`"${var:?}"`, `--`, previewed first).
- [ ] Output deterministic (sorted) wherever it will be compared or tested.
- [ ] Tested on real data, empty data and a tiny known example; `bash -n` and ShellCheck clean.

Build these habits from Module 01 onward and the advanced modules will feel like assembling
pieces you already trust.
