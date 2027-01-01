:::why "Raw output is not a report"
A total printed as `84.83333333333333` or an average with twelve decimals loses marks in a lab
record and looks unprofessional in a real report. awk's `printf` gives you columns that line up,
fixed decimal places, and reusable scripts stored in a file instead of retyped one-liners. This
section also shows the one thing awk is **not** good at — real CSV — so you never lose data to a
silent field shift.
:::

## printf: columns that line up

`print` joins fields with `OFS` and adds a newline. `printf FORMAT, expr…` gives you C-style
control over every value:

| Conversion | Meaning | Example output |
|---|---|---|
| `%s` | string | `Amit` |
| `%d` | integer | `92` |
| `%f` | fixed-point float (6 decimals by default) | `84.833333` |
| `%.2f` | fixed-point with 2 decimals | `84.83` |
| `%5s` | string right-aligned in 5 columns | ` NAME` |
| `%-8s` | string left-aligned in 8 columns | `Amit    ` |
| `%5.2f` | float, 2 decimals, minimum width 5 | `84.83` |
| `%%` | a literal percent sign | `%` |

The `-` left-aligns; the number is the minimum width; `.N` after `%f` is the precision. You
must supply one argument per conversion — unlike `print`, `printf` does not add a newline, so
end the format with `\n`.

```transcript
$ awk 'BEGIN { printf "%-8s %5s\n", "NAME", "MARK"; printf "%-8s %5.2f\n", "Amit", 84.8333 }'
NAME      MARK
Amit     84.83
```

`printf` is the right tool in `END`: one header line in `BEGIN`, one formatted line per row, a
separator and a total in `END`.

## Reusable scripts: -f and variables via -v

Once a program no longer fits comfortably in a quoted one-liner, put it in a file and run it
with **`-f file`**. The file contains the same `BEGIN`, rules and `END`, one per line, with `#`
comments allowed:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\n' > students.txt
$ printf '%s\n' '# report.awk — average marks' 'BEGIN { print "NAME MARK" }' '{ total += $3 }' 'END { printf "average %.4f\n", total / NR }' > report.awk
$ awk -f report.awk students.txt
NAME MARK
average 83.6667
```

`total` is 85 + 92 + 74 = 251 over 3 records, and `251 / 3 = 83.6667`. Compare with the full
six-student dataset, where the total is 509 and the average is 84.8333: the script does not
change, only the input does. That is the point of writing report logic in a `.awk` file.

Pass shell values into an awk script with **`-v name=value`**. The assignment happens before
`BEGIN`, and the value is available as an awk variable (not as `$name`):

```bash
awk -v min=80 -F, 'NR > 1 && $4 >= min { n++ } END { print n, "students at or above", min }' students.csv
```

Remember that `-v` does escape sequences in the value; for values with backslashes use
`-v 'x=...'` carefully or pass via `ENVIRON["VAR"]`.

:::tip "Quote the whole -f file, not the program"
With `-f report.awk` there is no program text on the command line, so nothing is exposed to
shell expansion. That is one reason scripts are more robust than one-liners: `$1`, `$NF` and
regex slashes cannot be eaten by bash. Keep the shebang-less `.awk` file out of `chmod +x`; run
it with `awk -f`.
:::

## String functions you will actually use

awk's built-in string functions cover most text clean-up without leaving the program:

| Function | What it does | Example |
|---|---|---|
| `length(s)` | number of characters in `s` | `length("hello")` → 5 |
| `toupper(s)`, `tolower(s)` | change case | `toupper($2)` → `CSE` |
| `sub(/re/, "new", target)` | replace the **first** match, returns count | `sub(/unix/, "Linux")` |
| `gsub(/re/, "new", target)` | replace **all** matches, returns count | `gsub(/unix/, "Linux")` |
| `index(s, t)` | position of substring `t` in `s` (0 if absent) | `index($0, "CSE")` |
| `substr(s, start, len)` | slice of `s`; positions start at 1 | `substr("2026-11-02", 6, 2)` → `11` |
| `split(s, a, fs)` | split string `s` into array `a` | `split("CSE IT ECE", order)` |
| `sprintf(fmt, …)` | build a formatted string instead of printing | `label = sprintf("%s(%d)", $1, $3)` |

Without a third argument, `sub` and `gsub` edit `$0`; the return value is the number of
replacements, which is a neat counter:

```transcript
$ echo 'unix unix UNIX' | awk '{ n = gsub(/unix/, "Linux"); print n, $0 }'
2 Linux Linux UNIX
$ echo 'unix unix' | awk '{ sub(/unix/, "Linux"); print }'
Linux unix
$ echo 'one two' | awk '{ print length($0), length($2) }'
7 3
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\n' > students.txt
$ awk 'length($1) > 4 { print $1 }' students.txt
Rahul
Priya
```

The last command selects names longer than four letters. `gsub` is case-sensitive here, so
`UNIX` stayed untouched — add `tolower()` or `IGNORECASE = 1` (gawk-only) if you need
case-insensitive replacement. For case-insensitive matching portably, test `tolower($0) ~ /unix/`.

:::warning "`gsub` mutates the record"
Because `gsub(/unix/, "Linux")` rewrites `$0`, awk re-splits the fields afterwards. If you run
`gsub` in the middle of a program, `$2` and `NF` reflect the **new** record. That is usually what
you want, but do arithmetic or save fields first if the replacement changes separators.
:::

## Computing a sales summary

Now a realistic report on the lab's `sales.csv`: header
`order_id,date,region,product,units,unit_price`, revenue per row is `units * unit_price`. With
`-F,` every field is simple (no quoted commas in this fixture):

```transcript
$ printf 'order_id,date,region,product,units,unit_price\nSO-1001,2026-11-02,East,Backpack,5,1500\nSO-1002,2026-11-04,East,Water Bottle,9,375\nSO-1003,2026-11-06,North,Backpack,7,1525\n' > sales.csv
$ awk -F, 'NR > 1 { rev[$3] += $5 * $6 } END { for (r in rev) printf "%s %.0f\n", r, rev[r] }' sales.csv | sort
East 10875
North 10675
```

`NR > 1` skips the header row; `rev[$3]` groups revenue by region; `$5 * $6` is units times
unit price. With the full 40-row `data/sales.csv` fixture the same program prints:

| Region | Revenue | Units |
|---|---:|---:|
| East | 41690 | 93 |
| North | 27895 | 90 |
| South | 49675 | 72 |
| West | 4065 | 29 |
| **Total** | **123325** | **284** |

and grouping by `$4` instead of `$3` gives product revenue: Backpack 75720, Water Bottle 19800,
Planner 17820, Notebook 6675, Pen Set 3310. Those are the numbers your exercises should
reproduce.

## The CSV trap: -F, is not a CSV parser

`-F,` splits at **every** comma. Real CSV allows a comma inside a quoted field —
`"Doe, Jane"` — and then the field count changes and every later column is off by one. The
lab's `data/employees.csv` is deliberately messy: it has a quoted comma in row 2, a name padded
with spaces, a blank line, and a quoted apostrophe:

```transcript
$ printf 'id,name,department,salary,start_date\n2,"Doe, Jane",Marketing,58000,2020-11-03\n1,Amit Sharma,Engineering,65000,2021-04-12\n' > employees.csv
$ awk -F, '{ print NF, $1, $4 }' employees.csv
5 id salary
6 2 Marketing
5 1 65000
```

Look at the second data row: `"Doe, Jane"` became **two** fields (`"Doe` and ` Jane"`), so the
record has `NF = 6` instead of 5, `$3` is ` Jane"`, and `$4` is `Marketing` where the salary
should be. The symptom is not always an error message; it is a **missing employee** or a
nonsense value:

```transcript
$ printf 'id,name,department,salary,start_date\n2,"Doe, Jane",Marketing,58000,2020-11-03\n1,Amit Sharma,Engineering,65000,2021-04-12\n' > employees.csv
$ awk -F, 'NR > 1 && $4 > 60000 { print $2, $4 }' employees.csv
"Doe Marketing
Amit Sharma 65000
```

Doe Jane's row is not filtered out — it sneaks **in** with `Marketing` as its "salary", because
a non-numeric string compared with a number becomes a string comparison and `"Marketing"` sorts
after `"60000"`. `$2` prints as `"Doe` because the name was cut at the comma. On the full
fixture the same shift hits `13,"D'Souza, Maria",HR,49000,2020-10-22` as well.

How to defend:

- **Know your data.** For files with no quoted commas (`students.csv`, `sales.csv`) `-F,` is
  fine and fast.
- **Detect the damage**: `awk -F, 'NR > 1 && NF != 5 { print "bad row", NR }' employees.csv`.
  Both quoted rows show up with `NF = 6`.
- **Clean before awk** when you control the format, or use a real CSV parser: Python's `csv`
  module, `mlr --icsv`, `csvkit`, or `awk` with a more careful FPAT approach
  (`gawk 'BEGIN { FPAT = "([^,]*)|(\"[^\"]*\")" }'` is GNU-only). For this lab, validate
  field counts first and mention the limitation rather than pretending `-F,` is robust.

:::mistake "Trusting NF without checking"
A pipeline that assumes every row has five fields produces a plausible but wrong payroll:
`awk -F, 'NR>1 { s += $4 } END { print s }' employees.csv` skips the shifted salaries silently
and also adds nothing for the blank line. Any report built on a messy file must first count or
reject rows whose `NF` differs from the header's. That validation step is exactly what the
Challenge exercise asks for.
:::

:::exam "Exam tip — CSV and printf questions"
Two phrasings recur: *"Write an awk command to print the name and salary (2 decimals) from a
comma-separated file"* → `awk -F, 'NR>1 { printf "%-15s %10.2f\n", $2, $4 }' employees.csv`,
and *"Why does awk -F, fail on some CSV files?"* → because commas inside quoted fields are
treated as separators, shifting fields and increasing `NF`; show `"Doe, Jane"` splitting into
`"Doe` and ` Jane"`. Mention `printf` conversions (`%s`, `%d`, `%.2f`, `%-10s`) precisely;
each correct conversion often earns a mark.
:::

:::checkpoint "Check yourself"
1. What does `printf "%-6s %5.2f\n", "Riya", 91` print?
2. How do you run a program stored in `report.awk` and pass it `limit=80`?
3. What is the difference between `sub` and `gsub`, and what do both return?
4. Write the awk rule that prints the length of each line.
5. Why does `awk -F, '{ print $4 }'` on `"Doe, Jane",Marketing,58000` print something other than `58000`?
6. Which `NF` value flags a shifted row in a five-column CSV?
:::
