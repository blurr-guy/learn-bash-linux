:::why "Records and fields are the whole vocabulary"
Every awk question is really *"which records, and which fields of those records?"* Once you can
point at `$1`, `$NF` and `$0` with confidence, and know how awk decides where fields begin, the
rest of the language is just small additions. This section gives you that vocabulary and the
two special blocks, `BEGIN` and `END`, that wrap a report.
:::

## The shape of an awk program

An awk program is one or more rules:

```text
pattern { action }
```

| Part | Meaning | Example |
|---|---|---|
| **pattern** | selects which records the action runs on | `$3 >= 85`, `/CSE/`, `NR > 1`, `END` |
| **action** | statements in braces, run once per selected record | `{ print $1, $3 }` |
| **BEGIN** | pattern matched **before** any input is read | `BEGIN { FS=":" }` |
| **END** | pattern matched **after** the last record | `END { print total }` |

Common shortcuts:

- **No pattern** → the action runs for every record: `awk '{ print $1 }'`.
- **No action** → awk prints the whole record (`$0`): `awk '$3 >= 85'`.
- **Only BEGIN/END** → no per-record work at all: `awk 'BEGIN { print "hi" }'` (reads no input).

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\n' > students.txt
$ awk 'BEGIN { print "NAME MARK" } { print $1, $3 } END { print "rows:", NR }' students.txt
NAME MARK
Amit 85
Neha 92
Rahul 74
rows: 3
```

`BEGIN` printed the header before the first record was touched, the normal rule printed two
fields for each of the three records, and `END` printed the count after the last one. Notice
that `BEGIN` did not see any fields — no file is open yet at that point.

:::tip "Every report has the same skeleton"
`BEGIN` for headers, one main rule for rows, `END` for totals. If you remember this skeleton
you can sketch almost any assignment answer in under a minute:

```bash
awk 'BEGIN { print "NAME MARKS" } { print $1, $3 } END { print "TOTAL", total }' file
```
:::

## Records: one line at a time

By default a **record** is one line (up to the newline, which is not part of `$0`). `$0` is the
whole record; `NR` is the record number across all input; `FILENAME` is the current file's name.
This is how you print a line with its number:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\n' > students.txt
$ awk 'NR == 2 { print "line " NR " is: " $0 }' students.txt
line 2 is: Neha IT 92
```

`NR == 2` is a pattern; `{ print "line " NR " is: " $0 }` is the action. Strings and fields are
glued together by writing them next to each other — there is no `+` for concatenation in awk
(`+` always means addition).

## Fields: $0 is the record, $1 … $NF are its pieces

When awk reads a record it splits it into **fields**. The field separator `FS` decides where
the cuts fall. The default is *runs of whitespace* (spaces and tabs), and leading/trailing
whitespace is ignored. The special variable `NF` is the number of fields in the **current**
record.

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\n' > students.txt
$ awk '{ print NF, "[" $1 "]", "[" $NF "]", "[" $(NF-1) "]" }' students.txt
3 [Amit] [85] [CSE]
3 [Neha] [92] [IT]
3 [Rahul] [74] [CSE]
```

- `$1` is the first field, `$3` the third.
- `$NF` is the **last** field, whatever its number — perfect when trailing columns vary.
- `$(NF-1)` is the field **before** the last. The parentheses are required: `$NF-1` means
  *"the last field, minus one"*.
- `$0` is the whole record.
- `$4` on a three-field record is the empty string; it is not an error.

Because fields are re-split whenever `$0` changes, awk can also rewrite a record. Assigning to
a field rebuilds `$0` using the **output field separator** `OFS` (a space by default).

```transcript
$ printf 'Amit:CSE:85\nNeha:IT:92\n' > colon.txt
$ awk -F: 'BEGIN { OFS=" | " } { print $1, $3 }' colon.txt
Amit | 85
Neha | 92
$ awk -F: 'BEGIN { OFS=" | " } { $1=$1; print }' colon.txt
Amit | CSE | 85
Neha | IT | 92
```

In the second command `$1=$1` looks pointless, but it forces awk to rebuild `$0` with the new
`OFS`. That is the standard trick for changing a delimiter in the middle of a pipeline.

## Changing the field separator: -F and FS

Whitespace splitting is right for `students.txt` and wrong for `students.csv`, `sales.csv` and
`/etc/passwd`. Two equivalent ways to change it:

```transcript
$ printf 'Amit:CSE:85\nNeha:IT:92\n' > colon.txt
$ awk -F: '{ print $1, $2, $3 }' colon.txt
Amit CSE 85
Neha IT 92
$ awk -v FS=: '{ print $1, $2, $3 }' colon.txt
Amit CSE 85
Neha IT 92
$ awk -v FS=: 'BEGIN { print "FS is [" FS "]" }' colon.txt
FS is [:]
```

- **`-F:`** is short and idiomatic: the value is whatever follows `-F`. The comma in `-F,`
  is the separator, so `awk -F,` means "comma-separated"; `-F ,` and `-F ','` mean the same.
- **`-v FS=:`** assigns an awk variable before `BEGIN` runs, which is why `BEGIN` can see it.
  Use `-v` for any variable you want to set from the shell: `awk -v limit=80 '$3 >= limit'`.
- **`FS=":"` inside `BEGIN`** also works: `awk 'BEGIN { FS=":" } { print $1 }'`.

:::gnu "GNU awk extras you may meet"
`gawk` accepts multi-character separators (`-F'::'`), `\t` in `-F'\t'` (portable in POSIX awk
too), the `length(array)` extension, `asort()` for sorting arrays, and `gensub()`. `mawk` and
BSD `awk` reject or lack some of these. For exam answers stick to POSIX awk; for lab scripts
use `awk` and the portable features taught here.
:::

## NR versus FNR, and reading several files

A typical report combines two files. `NR` counts records across **all** files; `FNR` resets to
1 in each new file. The classic use is skipping the header of the **first** file only, or
printing a heading when `FNR == 1`:

```transcript
$ printf 'Amit:CSE:85\nNeha:IT:92\n' > colon.txt
$ printf 'one two\nthree four\n' > a.txt
$ awk '{ print NR, FNR, $2 }' colon.txt a.txt
1 1
2 2
3 1 two
4 2 four
```

Row 3 proves the point: `NR` kept counting (3) while `FNR` started again at 1 for the second
file. When there is only one file, `NR` and `FNR` are identical.

## Special variables at a glance

| Variable | Meaning | Set by |
|---|---|---|
| `$0` | the whole current record | awk, each record |
| `$1` … `$NF` | fields of the current record | awk, by splitting `$0` |
| `NF` | number of fields in the current record | awk, each record |
| `FS` | input field separator (default: whitespace runs) | `-F`, `-v FS=…`, or `BEGIN` |
| `OFS` | output field separator used by `print` and rebuilt `$0` | `BEGIN { OFS="…" }` |
| `ORS` | output record separator (default newline) | `BEGIN { ORS="…" }` |
| `NR` | record number over all files | awk |
| `FNR` | record number within the current file | awk |
| `FILENAME` | name of the current input file | awk |
| `RS` | input record separator (default newline) | `BEGIN { RS="…" }` |

:::mistake "Fields do not start at zero, and $NF is not arithmetic"
A very common exam slip is writing `$0` for "the first field". Remember: **`$0` is the whole
record**, and the first field is `$1`. The second classic is `$NF-1`: awk reads this as
`($NF) - 1`, arithmetic on the last field, not "one field back". On `Rahul CSE 74` it prints
`73`; on a text last field such as `CSE` the string counts as `0`, so it prints `-1` and GNU
awk adds a warning. Write `$(NF-1)` with parentheses.
:::

:::mistake "Forgetting that the program is shell-quoted"
`awk '{ print $1 }'` is correct because the braces are in single quotes. Typing `awk { print
$1 } file` lets the shell expand `$1` first and pass broken arguments to awk (usually
`awk: cmd. line:1: {` or a syntax error). Always wrap the program in single quotes unless you
deliberately need the shell to expand something inside it.
:::

:::exam "Exam tip — predicting output"
Questions of the form *"What is the output of `awk -F: '{ print $1, $NF }' file`?"* and *"Write
an awk command to print the last field of each line"* are near-certain. Practise reading for
three things: the separator (`-F`), the field list (`$1`, `$NF`, `$(NF-1)`), and whether a
pattern limits which rows run. For *"print the last field"* the expected answer is
`awk '{ print $NF }' file`.
:::

:::tryit "Five-second field experiments"
Run these on a file you create with `printf 'a:b:c\nd:e:f\n' > t.txt`:

```bash
awk -F: '{ print NF, $1, $NF }' t.txt
awk -F: -v OFS=- '{$1=$1; print}' t.txt
awk -F: 'BEGIN { OFS="\t" } { print $1, $3 }' t.txt
awk 'END { print NR, NF, $0 }' t.txt
```

Predict each line before pressing Enter. The last one shows that in `END`, `$0` still holds
the final record (`d:e:f`), which is one field because no `-F:` was given.
:::

:::checkpoint "Check yourself"
1. In `awk -F, '{ print $2, $NF }' data.csv`, what is the separator, and what does `$NF` mean?
2. Which special block would you use for a report heading, and which for a grand total?
3. What does `FNR` do that `NR` does not?
4. Write the expression for "the second-to-last field" and explain why `$NF-1` is wrong.
5. What is the difference between `awk '{ print $1, $2 }'` and `awk '{ print $1 $2 }'`?
:::
