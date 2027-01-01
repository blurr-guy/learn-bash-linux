:::why "A report is mostly a filter with arithmetic"
Before you compute anything you have to choose the right rows. awk lets that choice be a regular
expression, a numeric test, a string comparison, or a combination — and it lets you put an
`if`/`else` inside the action when the decision needs more than one line. This section is the
bridge between module 09's regexes and the summary reports in the next section.
:::

## Three kinds of pattern

A pattern is any expression that produces a true or false value. In practice you will write
three kinds:

| Kind | Example | Selects records where… |
|---|---|---|
| **regex literal** | `/CSE/` | the whole record contains `CSE` |
| **field match** | `$2 ~ /^C/` | field 2 matches the regex |
| **comparison** | `$3 >= 80` | the numeric value of field 3 is at least 80 |

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\n' > students.txt
$ awk '/CSE/ { print $1 }' students.txt
Amit
Rahul
$ awk '$2 ~ /^C/ { print $1, $2 }' students.txt
Amit CSE
Rahul CSE
$ awk '$2 !~ /CSE/ { print $1 }' students.txt
Neha
Priya
```

- `/CSE/` is shorthand for `$0 ~ /CSE/`: it tests the **whole line**, so it would also match a
  name containing `CSE` or a comment. That is exactly the trap the Perl module revisits.
- `~` means **matches**, `!~` means **does not match**. The regex goes between slashes and the
  field on the left: `$2 ~ /^C/`.
- `^` and `$` anchor the match to the start and end of the **field**, because the field is the
  string being tested. `/^C/` means "begins with C"; `/C$/` means "ends with C".

:::warning "Regex vs fixed string"
`/CSE/` is a regex: `.` would match any character, `*` repeats, and `[` starts a character
class. If you mean a literal dot, escape it: `/192\.0\.2\.10/`. To match a fixed string without
regex rules, use `index($0, "CSE") > 0`, or escape the metacharacters. For whole-field equality
use `$2 == "CSE"`, not `$2 ~ /CSE/` — the latter also matches `CSE-2026`.
:::

## Numeric and string comparison

awk is generous about types: a field that *looks* like a number is compared numerically, and
anything else is compared as a string. That convenience has two sharp edges.

```transcript
$ printf '10 9\n9 10\n' > nums.txt
$ awk '$1 > $2 { print $1 " is greater than " $2 }' nums.txt
10 is greater than 9
$ awk 'BEGIN { print ("10" < "9") }'
1
$ awk 'BEGIN { print (10 < 9) }'
0
```

The first command compares numbers, because both fields look numeric, and prints the expected
line. In the next two, `"10" < "9"` compares **strings** (both operands are quoted): "1" comes
before "9" lexicographically, so it prints `1`. The unquoted `10 < 9` compares numbers, is
false, and prints `0`.

The practical rules:

| You want | Write | Avoid |
|---|---|---|
| numeric test on a field | `$3 >= 80` | `$3 >= "80"` (string compare) |
| string equality | `$2 == "CSE"` | `$2 = "CSE"` (assignment!) |
| regex test | `$2 ~ /^C/` | `$2 == /^C/` |
| case-insensitive match | `tolower($2) == "cse"` | `/cse/` (case-sensitive) |

:::mistake "= is assignment, == is comparison"
`awk '$2 = "CSE" { print }'` does **not** filter anything: it assigns `CSE` to field 2 of every
record, the assignment's value is the non-empty string `"CSE"`, which is true, so every line
prints — and each line has been rewritten. If your filter "prints everything", look for a single
`=`. The same mistake inside an action, `if ($3 = 90)`, silently overwrites the mark.
:::

:::mistake "Comparing a number to text"
`awk '$2 > 80'` compares the **branch name** to 80. A non-numeric string counts as 0, so no row
matches and the report is empty. Check the field number against the header: in `students.txt`
the mark is field 3, so the test is `$3 > 80`. When in doubt, print `$1, $2, $3` for the first
line before writing the filter.
:::

## Combining conditions

Use `&&` (and), `||` (or), `!` (not), and parentheses when the precedence is not obvious:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\n' > students.txt
$ awk '$3 > 80 && $2 == "CSE" { print $1 }' students.txt
Amit
$ awk '$2 == "CSE" || $2 == "IT" { print $1 }' students.txt
Amit
Neha
Rahul
Priya
$ awk '!(NR % 2) { print NR ": " $1 }' students.txt
2: Neha
4: Priya
```

The last one uses arithmetic as a truth value: `NR % 2` is the remainder, so `!(NR % 2)` is true
for even record numbers. This idiom ("every other line") appears in exams and in real scripts.

## if / else inside an action

A pattern can only choose *whether* to run the action. When the action itself has to branch —
for example to label each student with a grade band — use `if`, `else if` and `else`:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\n' > students.txt
$ awk '{ if ($3 >= 90) g = "A"; else if ($3 >= 80) g = "B"; else g = "C"; print $1, g }' students.txt
Amit B
Neha A
Rahul C
Priya B
```

Three details worth noticing:

1. Statements are separated by **semicolons** (or newlines). `if (...) g = "A"; else ...` is
   one long line but three statements.
2. Braces around a single statement are optional, but adding them makes long one-liners
   readable and is safer when you edit later.
3. awk has no `elif`: it is `else if`.

The same logic can often be written as a **ternary expression**, which is shorter but harder to
read in a report:

```bash
awk '{ print $1, ($3 >= 90 ? "A" : ($3 >= 80 ? "B" : "C")) }' students.txt
```

## Range patterns and the "between" idiom

A pattern of the form `start, stop` selects every record from the one matching `start` through
the one matching `stop`. It is handy for sections of a log:

```transcript
$ printf 'BEGIN\nkeep one\nkeep two\nEND\nignore\n' > block.txt
$ awk '/BEGIN/, /END/' block.txt
BEGIN
keep one
keep two
END
```

A range pattern keeps state for you, which is why `awk '/start/,/stop/'` is a standard answer to
"print the section between these two markers".

:::tip "Prefer readable predicates"
`$3 >= 80` is better than `$3+0 >= 80` (the `+0` forces numeric conversion and is occasionally
needed for fields with leading zeros), and `$2 == "CSE"` is better than `$2 ~ /^CSE$/`. Save
regexes for genuine patterns, and use comparisons for values. Your future self — and the marker
— will thank you.
:::

:::exam "Exam tip — 'write a command that…'"
For *"print the names of students in the CSE branch with marks above 80"* the expected answer is
`awk '$2 == "CSE" && $3 > 80 { print $1 }' students.txt`. State the field numbers and why they
are numbers. For *"print lines that do not contain ERROR"*, answer `awk '!/ERROR/' log` or
`grep -v ERROR log` — both are correct, but the awk form shows you understand patterns. If the
question asks for a regex match on a field, use `$2 ~ /^C/` and mention that `~` is the match
operator while `!~` negates it.
:::

:::checkpoint "Check yourself"
1. What is the difference between `/CSE/` and `$2 ~ /CSE/`?
2. Which operator negates a regex match?
3. Why does `awk '$3 = 80'` print every line?
4. Write a pattern that selects records 2 through 4 by number.
5. When would `$2 == "CSE"` and `$2 ~ /^CSE$/` give different answers?
:::
