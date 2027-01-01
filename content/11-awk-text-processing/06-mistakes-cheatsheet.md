:::why "Most awk reports fail for one of five reasons"
The language is small, so the same handful of mistakes accounts for nearly every wrong answer:
a shell-quoted field, the wrong field number, a forgotten header, an array printed in random
order, or a comma-split CSV. Recognising the symptom takes seconds once you have seen it. This
section collects the mistakes with their real messages, the cheat sheet for revision, and a
checkpoint whose answers are right below it.
:::

## Common mistakes and their real symptoms

| # | What you typed | What you see | The fix |
|---:|---|---|---|
| 1 | `awk "{ print $1 }" students.txt` | blank lines — the shell replaced `$1` with nothing | single-quote the program: `awk '{ print $1 }'` |
| 2 | `awk { print $1 } students.txt` | awk tries to read `{` as a file or a syntax error | braces are part of the program, so quote them |
| 3 | `awk '{ print $2, $3 }' students.txt` | branch twice, no marks | print `$3` once for marks; re-check fields against the data |
| 4 | `awk '{ s += $2 } END { print s }' students.txt` | `0` (and a gawk warning about non-numeric string) | the branch is `$2`; marks are `$3` |
| 5 | `awk -F, 'NR>1 { s+=$4 } END { print s }' employees.csv` | a payroll that silently omits the quoted-comma rows | check `NF` against the header; reject shifted rows |
| 6 | `for (b in cnt) print b, cnt[b]` | rows in a different order each time | loop over a fixed key list or pipe through `sort` |
| 7 | `$NF-1` | `73` or `-1`, never the previous field | `$(NF-1)` |
| 8 | `awk '$2 = "CSE"'` | every line printed | `==` compares, `=` assigns |
| 9 | `awk 'END { print s/NR }'` after filtering rows | average too small | count matched rows with your own `n++` |
| 10 | `awk '{ print $1 }'` with no file | terminal appears frozen | awk is reading **stdin**; press `Ctrl+D` or give it a file |

The real error messages from GNU awk for the syntax slips look like this:

```text
$ awk 'BEGIN { print "hi"'
awk: cmd. line:1: BEGIN { print "hi"
awk: cmd. line:1:                   ^ unexpected newline or end of string
$ awk '{ if ($3 >= 90) print "A" else print "B" }' students.txt
awk: cmd. line:1: { if ($3 >= 90) print "A" else print "B" }
awk: cmd. line:1:                           ^ syntax error
$ awk '{ print $1 }' missing.txt
awk: fatal: cannot open file `missing.txt' for reading: No such file or directory
```

In the first two the caret points at the spot where the parser gave up. `else` must follow a
complete statement inside braces (`if ($3 >= 90) { print "A" } else { print "B" }`), and an
unclosed single quote makes bash ask for more input (a `>` continuation prompt) — ending with a
lone `'` or pressing `Ctrl+C` recovers.

:::mistake "Watching awk hang with no file argument"
`awk '{ print $1 }'` with no file and no pipe waits for input on standard input. In a terminal
it looks frozen. Press `Ctrl+D` to send end-of-file or `Ctrl+C` to abandon it. In a script,
redirect a file into awk or pass the filename, and remember that a pipeline like
`cat file | awk '{ print $1 }'` is fine because stdin is the pipe. The exam's *"awk waits for
input from…"* answer is **standard input**, one record at a time.
:::

:::mistake "Editing the input with the wrong pattern"
`awk '$2 == "CSE" { $3 = $3 + 5; print }' students.txt` changes the printed copy only; the file
is untouched. awk never modifies its input files unless you redirect into a new file or use an
in-place extension. If an exercise asks to "write the result to `report.txt`", end the command
with `> report.txt`; printing to the terminal is not writing the file.
:::

## Exam tips: how questions are phrased

- **"What is the output of …?"** — trace `BEGIN`, each record, then `END`, writing fields down
  one record at a time. Watch for `-F`, `NR`/`FNR`, `$NF`, `=` versus `==`, and the default
  `print` action.
- **"Write an awk command to print the last field of every line."** — `awk '{ print $NF }'`.
- **"Print lines containing ERROR."** — `awk '/ERROR/'` or `awk '/ERROR/ { print }'` (same).
- **"Print the total of column 3."** — `awk '{ s += $3 } END { print s }' file`.
- **"Branch-wise average from a file with name, branch, marks."** — `awk '{ s[$2]+=$3; c[$2]++ } END { for (b in s) printf "%s %.4f\n", b, s[b]/c[b] }' file`; add that `for (b in s)` order is unspecified, or loop over a fixed list.
- **"Highest marks and the student."** — `awk '$3 > m { m = $3; who = $1 } END { print who, m }'`.
- **"Why does awk -F, fail on CSV with quoted commas?"** — commas inside quotes are still split,
  shifting fields and changing `NF`.
- **"Difference between awk and sed/grep."** — fields/records/programming versus stream editing
  versus line selection; awk adds variables, arithmetic, arrays and formatted output.

## Cheat sheet

### Program shape

| Piece | Syntax | Notes |
|---|---|---|
| rule | `pattern { action }` | run for each record matching pattern |
| no pattern | `{ action }` | every record |
| no action | `pattern` | prints matching records (`$0`) |
| before input | `BEGIN { action }` | headers, set `FS`/`OFS`, initialise |
| after input | `END { action }` | totals, averages, summaries |
| range | `/start/, /stop/` | records from start match through stop match |

### Fields and records

| Expression | Meaning |
|---|---|
| `$0` | whole current record |
| `$1` … `$n` | n-th field; `$4` empty if absent |
| `$NF` | last field of the current record |
| `$(NF-1)` | second-to-last field (parentheses required) |
| `NF` | number of fields in current record |
| `NR`, `FNR` | record number overall / in current file |
| `FILENAME` | current input filename |
| `FS`, `OFS` | input / output field separators |
| `RS`, `ORS` | input / output record separators |

### Invocation

| Command | Meaning |
|---|---|
| `awk 'prog' file…` | run program on files (or stdin if none) |
| `awk -F: 'prog' file` | set input field separator to `:` |
| `awk -F, 'prog' data.csv` | comma-separated (only without quoted commas) |
| `awk -v x=80 'prog' file` | set awk variable `x` before `BEGIN` |
| `awk -f report.awk file` | run program stored in a file |
| `awk '{ print }'` | same as `cat` (reads stdin or files) |
| `awk -F, 'NR>1 && NF!=5' f` | list rows whose field count disagrees with the header |

### Patterns and operators

| Operator / form | Meaning |
|---|---|
| `/re/` | `$0 ~ /re/` — record matches regex |
| `$2 ~ /re/`, `$2 !~ /re/` | field matches / does not match regex |
| `== != < <= > >=` | comparison (numeric when both look numeric) |
| `&&`, `\|\|`, `!` | and, or, not |
| `!seen[$0]++` | first occurrence of each line only |
| `=`, `+=`, `-=`, `*=`, `/=`, `++`, `--` | assignment and update |
| `cond ? a : b` | ternary expression |
| `a " " b` | string concatenation by adjacency |

### Built-in variables, functions, printf

| Item | Meaning |
|---|---|
| `length(s)` / `length()` | string length / length of `$0` |
| `toupper`, `tolower` | upper / lower case |
| `sub(/re/, "rep")`, `gsub(/re/, "rep")` | replace first / all; returns count; edits `$0` by default |
| `index(s, t)`, `substr(s, m, n)` | position of `t` in `s`; substring from `m`, length `n` |
| `split(s, arr, sep)` | split string into array; returns number of pieces |
| `sprintf(fmt, …)` | formatted string without printing |
| `printf "%s %d %.2f %-8s\n", …` | string, integer, two-decimal float, left-aligned width 8 |
| `print a, b` | fields separated by `OFS`, newline at end |

### Report recipes

| Task | Recipe |
|---|---|
| skip header | `NR > 1 { … }` |
| sum a column | `{ s += $3 } END { print s }` |
| average | `{ s += $3 } END { print s / NR }` |
| average of filtered rows | `$2=="CSE" { s+=$3; n++ } END { print s/n }` |
| highest / lowest | `$3 > m { m=$3; w=$1 } END { print w, m }` |
| group count | `{ c[$2]++ } END { for (k in c) print k, c[k] }` |
| group average (fixed order) | `{ s[$2]+=$3; c[$2]++ } END { split("CSE IT ECE", o, " "); for (i=1;i<=3;i++) printf "%s %.4f\n", o[i], s[o[i]]/c[o[i]] }` |
| distinct count | `!seen[$1]++ { n++ } END { print n }` |
| revenue per row | `-F, 'NR>1 { rev[$3] += $5 * $6 } END { … }'` |

## Checkpoint answers

### Section 01 — Why awk?

1. Count occurrences of `ERROR`: `grep -c ERROR log` (line count) or `awk '/ERROR/ { n++ } END { print n }' log`. Average a numeric column: **awk**, because counting alone has no arithmetic across records.
2. `NR` is the number of records read so far across all input. In `END` it holds the total number of records, the denominator for an overall average.
3. A single space — the default `OFS` — because `print $1, $3` separates its arguments with `OFS`.
4. awk prints the whole record (`$0`) for every record where the pattern is true.

### Section 02 — Program structure and fields

1. The separator is a comma (`-F,`). `$NF` is the last field of the current record, whatever its position, so `print $2, $NF` prints the second and last columns.
2. `BEGIN` for the heading (runs before input); `END` for the grand total (runs after the last record).
3. `FNR` is the record number **within the current file** and resets to 1 for each new file; `NR` keeps counting across all files.
4. `$(NF-1)` — the field one before the last. `$NF-1` means "the value of `$NF` minus one", which is arithmetic, not field indexing.
5. `print $1, $2` separates the fields with `OFS` (a space), while `print $1 $2` concatenates them with nothing between.

### Section 03 — Patterns and conditions

1. `/CSE/` tests the whole record (`$0 ~ /CSE/`); `$2 ~ /CSE/` tests only field 2.
2. `!~` (for example `$2 !~ /CSE/`). `!` alone negates a truth value; `!~` is the not-match operator.
3. It is an **assignment**: `$3` becomes 80 on every record, the assignment's value `80` is true, so every record runs the default print action.
4. `NR >= 2 && NR <= 4`, or the range pattern `NR == 2, NR == 4`.
5. `$2 == "CSE"` is **exact equality**, while `$2 ~ /CSE/` is a **substring regex match** that would also accept `CSE-2026` or `MYCSE`. The anchored `$2 ~ /^CSE$/` gives the same answer as `==` for that value, but `==` is clearer for whole-field equality.

### Section 04 — Arrays and summaries

1. `0` in numeric context (and `""` as a string).
2. `{ cnt[$2]++ }` — increment the bucket named by field 2 in the current record.
3. 83.3333 is the **CSE average**: (85 + 74 + 91) / 3 = 250 / 3; 84.8333 is the average of all six students (509 / 6).
4. On the second occurrence, `seen[$0]` is already 1; the post-increment returns 1, `!1` is false, and the default print action is skipped — so duplicates are not printed.
5. `NR` counts all six records, not only the four that passed `$3 > 80`; divide by a counter incremented inside the action (`n++`) instead.
6. Pipe the output through `sort`, or loop over an explicit array of keys (`split("CSE IT ECE", order)`). `for (k in a)` itself is unordered.

### Section 05 — printf, scripts, substitution, CSV

1. `Riya   91.00` — `Riya` left-aligned in 6 columns is `Riya  ` (two trailing spaces), then the literal space in the format, then `91.00` which already fills the 5-column width.
2. `awk -v limit=80 -f report.awk data.csv` (the `-v` assignment is available in `BEGIN` and everywhere else).
3. `sub` replaces only the **first** match; `gsub` replaces **all** matches. Both return the number of replacements and, without a target argument, edit `$0`.
4. Include the action: `awk '{ print length($0) }' file` or `awk '{ print length }' file` (length with no argument means `length($0)`; with no action it would print the record, not the length).
5. `-F,` splits at the comma inside `"Doe, Jane"`, so `$1` is `2`? For the row `2,"Doe, Jane",Marketing,58000,2020-11-03`, the fields are `2`, `"Doe`, ` Jane"`, `Marketing`, `58000`, `2020-11-03`; the salary is `$5`, not `$4`, and the row has six fields.
6. `NF = 6` (one more than the header's 5) flags the row; in general any `NF` different from the header count.

## Where to go next

You can now turn tabular text into totals, averages, groups and formatted reports, write them
as `.awk` scripts, and tell honestly when a file is too CSV-shaped for `-F,`.

**Practice time.** Take the quiz, then work through `workspace/11-awk-text-processing/ex01` …
`ex06` with `./check 11-awk-text-processing/exNN`. The fixtures `students.txt`, `students.csv`,
`sales.csv` and `employees.csv` are copied into your scratch directory for you.

:::tip "Five-minute revision drill"
In a scratch directory, create `students.txt` from the six rows in section 04 and run, from
memory, one command for each row of the report-recipes table: total, average, highest, CSE
average, branch counts, distinct count. If you can type all six without looking, you can handle
an awk summary question. Then open **Module 12 · Perl for Text Processing** to meet the third text tool
and see when a full scripting language beats a one-line awk program.
:::
