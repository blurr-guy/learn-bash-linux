:::why "Columns are where shell pipelines get painful"
`cut -d' ' -f3` gives you one column, and `sort | uniq -c` counts whole lines. The moment you need
*"the average mark of the CSE students"* or *"the region with the highest revenue"*, those tools
run out of words. **awk** is the standard tool that adds variables, arithmetic, conditions and
arrays to the pipeline — and it is on every UNIX system, so the answer to a text-report question
is usually one short awk program away.
:::

## The third text tool

There is a family of three tools, and students often mix them up. They are not
competitors; each answers a different question.

| Tool | Question it answers | Unit of work | Typical use |
|---|---|---|---|
| **grep** | *Which lines contain this?* | a line | search logs, filter output |
| **sed** | *How do I change this text?* | a line (a stream) | substitutions, deletions, in-place edits |
| **awk** | *What do these records add up to?* | a **record** split into **fields** | reports, totals, averages, field tests |

`grep` and `sed` see a line as a string. **awk sees a record as a row of fields** and gives each
field a name: `$1`, `$2`, `$3`, … This one idea is what makes awk a small programming language
rather than a filter. It has:

- **variables** (`total`, `count`, `max`) that keep values between lines;
- **arithmetic** (`+ - * / %`), comparisons and string concatenation;
- **control flow** (`if`/`else`, `while`, `for`);
- **arrays** that are automatically indexed by strings (associative arrays);
- **formatted output** (`printf`) so columns line up;
- **regular expressions** for pattern matching, the same dialect you met in module 09.

The name is not an acronym for "awkward": it comes from its authors **A**ho, **W**einberger and
**K**ernighan, who wrote it at Bell Labs in 1977. POSIX standardised it, and **GNU awk** (`gawk`)
adds convenient extras. On Debian and Ubuntu the `awk` command is usually `mawk` or `gawk`
depending on the install; for this module either works, and where GNU-only features appear you
will see a **GNU vs BSD** callout.

:::note "awk is a language, not a command with flags"
You can write awk as a one-liner (`awk '{ print $1 }' file`) or as a script file (`awk -f
report.awk file`). The program text is always the same language: `pattern { action }` rules,
optionally with `BEGIN` and `END` blocks. Learning five pieces of syntax buys you hundreds of
reports.
:::

## Your first awk program

An awk program is a list of **rules**. A rule is a *pattern* that selects records and an *action*
in braces that runs on each selected record:

```text
pattern { action }
```

If you omit the pattern, the action runs on **every** record. If you omit the action, awk prints
the whole record. The simplest useful program prints two fields:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\n' > students.txt
$ awk '{ print $1, $3 }' students.txt
Amit 85
Neha 92
Rahul 74
```

`print $1, $3` prints the first and third whitespace-separated fields, separated by the **output
field separator** (a space by default). Compare that with the same job using `cut`: `cut` needs a
delimiter and cannot combine fields with a label. awk can:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\n' > students.txt
$ awk '$3 >= 85 { print $1 " scored " $3 }' students.txt
Amit scored 85
Neha scored 92
```

Two things happened at once: the pattern `$3 >= 85` **tested a field numerically**, and the action
**built a string** by concatenating text and fields with no operator (juxtaposition means
concatenation in awk).

## Adding up a column

Variables in awk spring into existence when you assign them, and they keep their value from one
record to the next. The special pattern `END` runs once after the last record, which is where
totals belong:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\n' > students.txt
$ awk '{ total += $3 } END { printf "average %.4f\n", total / NR }' students.txt
average 83.6667
```

Read it left to right:

1. For every line, `total += $3` adds the third field to `total` (initially 0).
2. `NR` is the **number of records read so far**; in `END` it holds the total count (3).
3. `END` runs after the input is exhausted, so `total / NR` is the average.
4. `printf "average %.4f\n", value` prints four decimal places — awk's `printf` works like C's.

This is the moment awk stops being "fancy cut": the average depends on state that no single
`cut`/`sort`/`uniq` pipeline can carry.

## A tiny mental model of the main loop

Every awk program you will write runs inside the same implicit loop:

```text
run BEGIN rules once
for each input record:
    split the record into $1 … $NF
    run every rule whose pattern is true
run END rules once
```

That model explains almost every beginner surprise:

- A variable set in a normal rule is reset only if *you* reset it; awk keeps it between records.
- `BEGIN` runs before any file is opened, so `BEGIN { print $1 }` prints nothing useful.
- `END` sees the final values of variables but `$0` still holds the **last** record.
- A pattern with no action prints the record; an action with no pattern runs on every record.

:::story "Why the field model survived 50 years"
The original problem was scanning tabular text from telephone switches and accounting systems.
Fields and records matched the data, and the pattern/action shape meant a one-line program could
replace a page of C. That is why awk is still the fastest way to answer a question about a log
file in a job interview, and why it sits between `sed` and Perl in this lab.
:::

:::exam "Exam tip — where awk sits"
A common short-answer question is *"Differentiate grep, sed and awk"* or *"Why is awk called a
pattern-scanning and processing language?"* Answer with the table above: grep selects lines, sed
edits a stream, awk processes **records and fields** with variables, arithmetic and arrays. Add
that awk programs are `pattern { action }` rules run over every input record, with optional
`BEGIN`/`END` blocks. Mentioning the field model and associative arrays is what earns full marks.
:::

:::checkpoint "Check yourself"
1. Which tool would you reach for to count how many times `ERROR` appears in a log, and which to
   average a numeric column?
2. What does `NR` mean, and why is it useful in an `END` block?
3. In `awk '{ print $1, $3 }'`, what separates the printed fields?
4. What happens if a rule has a pattern but no action?
:::
