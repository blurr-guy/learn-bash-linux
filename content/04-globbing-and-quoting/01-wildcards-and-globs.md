:::why "The shell, not the command, expands patterns"
When you type `ls *.txt`, `ls` never sees the asterisk. The shell expands the pattern to a list of matching names and passes that list as separate arguments. The same is true for `rm`, `cp`, `grep` and your own scripts. Understanding which patterns exist and how they sort and expand prevents the two classic disasters: expecting a pattern to match when it does not, and matching far more files than you intended.
:::

## The three pathname globs

| Pattern | Matches | Example in a folder with `a.txt`, `b.txt`, `ab.txt`, `c.log` |
|---|---|---|
| `*` | any string, including the empty string, but not `/` | `*.txt` → `a.txt ab.txt b.txt` |
| `?` | exactly one character | `?.txt` → `a.txt b.txt` |
| `[...]` | one character from the set; ranges allowed | `[ab].txt` → `a.txt b.txt` |

```transcript
$ mkdir -p lab && cd lab && touch a.txt b.txt c.log ab.txt
$ printf '%s\n' *.txt
a.txt
ab.txt
b.txt
$ printf '%s\n' ?.txt
a.txt
b.txt
$ printf '%s\n' [ab].txt
a.txt
b.txt
$ printf '%s\n' [!a]*.txt
b.txt
```

- A **bracket expression** `[abc]` matches one of the listed characters; `[a-z]` matches one character in the range. `[!a]` or `[^a]` (both accepted by Bash) negates the set.
- A leading `.` in a filename (a dotfile) must be matched explicitly: `*` does not match `.hidden`, while `.*` does. `.` and `..` are special and never matched by `.[!.]*`-style patterns unless written out.
- `*` does not cross a `/`. `*` never matches path separators; use `**` only with globstar enabled or `find` for trees.
- **If nothing matches, Bash leaves the pattern unchanged.** `printf '%s\n' *.md` prints the literal `*.md` when no Markdown file exists. Guard with `nullglob` (no match expands to nothing) or `failglob` (no match is an error).

```transcript
$ mkdir empty && cd empty
$ printf '%s\n' *.md
*.md
$ shopt -s nullglob
$ printf '%s\n' *.md
$ shopt -u nullglob
```

:::exam "Exam tip — * and ? are not regex"
Shell globs are far simpler than regular expressions: `*` means any characters in a filename, `?` means one character, and `[abc]` is one character from a set. There is no `+`, `|` or `(...)` in plain globbing. If a question says "which command lists all files whose names start with `a` and end in `.sh`", the answer is `ls a*.sh` (or `printf '%s\n' a*.sh` for one per line).
:::
