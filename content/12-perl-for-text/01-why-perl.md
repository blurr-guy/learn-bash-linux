:::why "When one-liners stop being enough"
`grep` finds lines, `sed` edits them, `awk` summarises fields — and for ninety percent of shell
work that is all you need. Then a task arrives that wants **several regexes, a hash of counts,
a captured date and an in-place edit in the same breath**, and writing it as three `sed`
scripts and two `awk` programs becomes harder than writing one Perl program. Perl is the
general-purpose language that grew up around exactly this job, and it is the third
text-processing tool after `grep`/`sed` and `awk`.
:::

## Where Perl sits in your toolbox

The **text-processing tools** are `grep`, `sed`, `awk` and `perl`, and
students regularly ask which one to use. The honest answer is a ladder: start with the smallest
tool that does the job, and climb only when you must.

| Tool | Model | Strength | Reach for it when… |
|---|---|---|---|
| **grep** | line selector | "does this line contain X?" | finding lines, counting matches, `-v`, `-c`, `-r` |
| **sed** | stream editor | scripted `s///`, delete, print | straight text transformations on a stream or in place |
| **awk** | record/field report language | fields, arithmetic, associative arrays | column totals, averages, reports from tables |
| **perl** | general-purpose language with regex at its core | arbitrary regex, captures, hashes, modules, one-liners | multi-step parsing, captures, non-trivial data in one program |

Perl was created by **Larry Wall in 1987** (the name is not an acronym; "Practical Extraction
and Report Language" came later). Its two ancestors are `sed` and `awk`, and it borrowed the
best of both, then added proper variables, real data structures and the most expressive regular
expressions of any mainstream language. Perl 5 is installed on practically every Linux and
macOS machine, so a Perl one-liner is as portable as a shell pipeline.

## The same problem in four tools

The lab's `students.txt` has lines like `Amit CSE 85`. Suppose you want the CSE students. Here
are the four ways to ask, and notice carefully what each one really tests:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya DIGITAL 88\n' > students.txt
$ grep CSE students.txt
Amit CSE 85
Rahul CSE 74
$ awk '$2 == "CSE" { print $0 }' students.txt
Amit CSE 85
Rahul CSE 74
$ perl -ne 'print if /CSE/' students.txt
Amit CSE 85
Rahul CSE 74
$ perl -lane 'print if $F[1] eq "CSE"' students.txt
Amit CSE 85
Rahul CSE 74
```

The first three commands agree only because no other field contains `CSE`. Add `Priya DIGITAL 88`
and ask for `IT` or `DIG` and the difference bites: `grep IT` matches `DIGITAL` too, and
`perl -ne 'print if /CSE/'` would match a line whose **name** or a comment contained `CSE`.
`awk '$2 == "CSE"'` and `perl -lane 'print if $F[1] eq "CSE"'` test **field 2 only**. That is
the key comparison to write in an exam: `grep` and `perl -ne 'print if /re/'` scan the whole
line unless you restrict them, while `awk '$3 == "CSE"'` and `perl -lane` (or an explicit
`split`) test one field.

:::note "A classic typo: the match operator is =~, not ="
A common mistake is writing a regex match with a single equals sign, as if it were
`$line = /pattern/`. **That is a typo.** Perl's binding operator is **`=~`**, an equals sign
followed by a tilde: `$line =~ /pattern/`. A lone `=` is ordinary assignment, so
`$line = /CSE/` throws away the line and stores `1` or `""` in `$line`. The match is still
evaluated (in scalar context `/CSE/` matches against `$_`), which is why the broken form
sometimes appears to "work" while printing `1` instead of the line — see the Mistakes section.
:::

## Perl's three variable types in one glance

Perl marks the **type** of a variable with a sigil, and its **name** with an identifier:

| Sigil | Type | Example | You use it for |
|---|---|---|---|
| `$` | **scalar** — one value (number, string, or reference) | `$name = "Amit"; $mark = 85;` | a single value, or one element `$a[0]`, `$h{key}` |
| `@` | **array** — ordered list of scalars | `@names = ("Amit", "Neha");` | ordered data, split fields |
| `%` | **hash** — associative array: string key → scalar | `%marks = (Amit => 85, Neha => 92);` | counts, lookup tables, grouped totals |

The sigil tells you what kind of *thing* you are touching, and it is part of the name:
`$x`, `@x` and `%x` are three unrelated variables. Arrays are indexed from **0** (`$names[0]`),
hashes are looked up by key (`$marks{Amit}`), and both are declared with `my` in modern Perl.

## The `perl -e` habit and the flags you will actually use

The interpreter is `perl`. The option that unlocks everything is **`-e`**: run the program
that follows instead of reading a script file.

```transcript
$ perl -e 'print "Hello, Perl!\n"'
Hello, Perl!
$ perl -e '$x = 5; $y = 3; print $x + $y, "\n"'
8
```

From there a few flags turn Perl into a one-liner text tool, each equivalent to something you
already know from modules 07–11:

| Flag | Meaning | Shell cousin |
|---|---|---|
| `-e 'code'` | run the code | `awk 'program'` |
| `-n` | wrap your code in `while (<>) { … }` — read each line, no auto-print | `awk` main loop without printing |
| `-p` | like `-n`, but print `$_` after each line | `sed` default print |
| `-l` | chomp input lines and add newline to `print` | saves `chomp` / `"\n"` |
| `-a` | split each line into `@F` on whitespace (with `-n` or `-p`) | awk's field splitting |
| `-i` | edit files in place (optionally `-i.bak` keeps a backup) | `sed -i` |
| `-w` | warn (older way; prefer `use warnings;`) | `set -u` for variables |

So `perl -ne 'print if /CSE/' students.txt` means: loop over the lines of `students.txt`, and
for each line (in `$_`), print it if it matches the regex `CSE`. That single pattern is the
Perl you will use most.

:::story "Why Perl became the sysadmin's Swiss army knife"
In the late 1980s systems programmers were stitching together `sed`, `awk`, and shell with
`cut`, `sort` and `tr` to parse log files and reports. Larry Wall wanted one language that
could read a file, match a regex, capture pieces of it into variables and build a report
without leaving the program. Perl's `$1`, `$2` capture variables and its `%hash` made that so
pleasant that an entire generation of one-liners, CGI scripts and system tools was written in
it. Python later took over much of Perl's general-purpose work, but Perl remains installed
everywhere and its regex syntax is the ancestor of PCRE, Python `re`, JavaScript regexes and
`grep -P`.
:::

:::exam "Exam tip — definitions and comparisons"
Expect questions like *"What is Perl? Write the difference between grep, sed and awk"*, *"What
is the use of `=~` in Perl?"*, *"Explain any four operators/features of Perl"* and *"How does
Perl handle regex?"*. Give the ladder table and the three sigils. For `=~`, write: "the
binding operator `=~` applies a pattern match to the variable on its left; `$line =~ /abc/` is
true when `$line` contains `abc`." If the question shows `=~`, use `=~` in your answer; if the
question shows `=`, mention it is a typo for `=~` and explain what a plain `=` would do.
:::

:::checkpoint "Check yourself"
1. Name the three variable sigils in Perl and the kind of value each introduces.
2. Which Perl flag makes the program loop over input lines and print each line automatically?
3. What is the difference between `grep CSE students.txt` and `awk '$2 == "CSE"' students.txt`?
4. What does `=~` do, and what does a lone `=` do?
5. Who created Perl, when, and which two text tools are its ancestors?
:::
