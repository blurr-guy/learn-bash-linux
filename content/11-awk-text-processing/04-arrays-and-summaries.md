:::why "Real awk tasks are summaries, not lines"
Look at the kind of awk task you will meet: *total and average marks, highest score, branch-wise
average, number of unique values, which region sold most.* None of them can be answered while
looking at one line in isolation. They all need a **place to keep information between lines**.
awk's associative arrays are that place, and they take one line to create.
:::

## Arrays in awk are dictionaries

An awk array is indexed by **strings**, not by positions 0…n-1. You do not declare its size and
you do not create it: the first time you write `total["CSE"] += 85`, awk creates the element.
Any key that has never been assigned has the value `0` in numeric context (and `""` as a
string), which is why counters and sums "just work":

```awk
count[$2]++          # add one to the bucket named by field 2
sum[$2] += $3        # add field 3 to the same bucket
```

## Counting, summing, averaging

Start from the canonical dataset, `students.txt` — one student per line with
name, branch and marks:

```text
Amit CSE 85
Neha IT 92
Rahul CSE 74
Priya IT 88
Ankit ECE 79
Riya CSE 91
```

Total, average and highest marks come from three variables carried across the six records:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\nAnkit ECE 79\nRiya CSE 91\n' > students.txt
$ awk '{ total += $3 } END { printf "total %d\n", total }' students.txt
total 509
$ awk '{ total += $3 } END { printf "average %.4f\n", total / NR }' students.txt
average 84.8333
$ awk '$3 > max { max = $3; who = $1 } END { print "highest", who, max }' students.txt
highest Neha 92
```

The highest-mark rule is a classic **running maximum**. On each record the pattern `$3 > max`
is tested; the first time it is true (85 > 0) `max` becomes 85 and `who` becomes `Amit`; later
records only update the pair when they beat it. `Neha 92` survives to `END`. Change `>` to `>=`
and the **last** student with the top mark wins instead — useful to know, and a favourite
examiner trick when two students tie.

The running minimum uses the same shape, but you must start from a value that anything can
beat. Either initialise in `BEGIN { min = 9999 }` or test the first record separately:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\nAnkit ECE 79\nRiya CSE 91\n' > students.txt
$ awk 'NR == 1 || $3 < min { min = $3; who = $1 } END { print "lowest", who, min }' students.txt
lowest Rahul 74
```

`NR == 1 || $3 < min` reads "always take the first record, and afterwards only something
smaller". It avoids inventing a sentinel such as 9999.

## Associative arrays for grouping

To summarise *by branch*, make the branch name the key. This is the single most useful awk
report pattern and the one worth mastering:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\nAnkit ECE 79\nRiya CSE 91\n' > students.txt
$ awk '{ sum[$2] += $3; cnt[$2]++ } END { split("CSE IT ECE", order); for (i = 1; i <= 3; i++) { b = order[i]; printf "%s %d %.4f\n", b, cnt[b], sum[b] / cnt[b] } }' students.txt
CSE 3 83.3333
IT 2 90.0000
ECE 1 79.0000
```

Check the arithmetic: CSE is Amit 85 + Rahul 74 + Riya 91 = 250 over 3
students = **83.3333**; IT is Neha 92 + Priya 88 = 180 over 2 = **90.0000**; ECE is Ankit's
**79.0000**. These are the numbers the exam expects for "branch-wise average".

Why `split("CSE IT ECE", order)`? Iterating an associative array with `for (b in cnt)` visits
keys in an **unspecified order** — gawk's order can differ from mawk's and from run to run.
To print a report in a fixed order, loop over an explicit list instead. If any order is fine,
sort the output or accept the arbitrary order. Note that `split(s, a)` without a third argument
splits on the current `FS`; in a `-F,` program pass the separator explicitly
(`split("CSE IT ECE", order, " ")`) or the whole string becomes one element.

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\nAnkit ECE 79\nRiya CSE 91\n' > students.txt
$ awk '{ cnt[$2]++ } END { for (b in cnt) print b, cnt[b] }' students.txt | sort
CSE 3
ECE 1
IT 2
```

And if you genuinely want the array keys in sorted order *inside* awk, GNU awk has `asorti`;
portable scripts pipe through `sort` or keep an explicit order array as above.

:::gnu "`for (k in a)` is not sorted"
Neither GNU awk, mawk nor BSD awk promises any particular iteration order for `for (key in
array)`. GNU awk has `PROCINFO["sorted_in"]` and `asort`/`asorti`, but those are extensions.
For marks, sort outside awk (`| sort`) or loop over a fixed key list; never let an unsorted
`for (k in a)` decide the row order of a graded report.
:::

## The `!seen[...]++` idiom for unique values

Counting distinct values is a one-liner built from the same array idea. Post-increment returns
the **old** value, so `!seen[$1]++` is true only the first time a key is seen; later visits
return 1 and 2, whose negation is false:

```transcript
$ printf 'CSE\nIT\nCSE\nECE\nIT\nCSE\n' > branches.txt
$ awk '!seen[$1]++ { n++ } END { print n " distinct branches" }' branches.txt
3 distinct branches
```

The same trick removes duplicate lines while keeping the first occurrence:
`awk '!seen[$0]++' file`. It has largely replaced `sort -u` when you need to preserve input
order.

## Two variables that seem to work but do not

:::mistake "Using NR as the count of matched rows"
In `awk '$2 == "CSE" { total += $3 } END { print total / NR }' students.txt` the filter selects
only 3 rows, but `NR` is **6** at `END` — it counts every record read, selected or not. The
average comes out as 250 / 6 = 41.67 instead of 83.33. Keep your own counter inside the action:
`$2 == "CSE" { total += $3; n++ } END { print total / n }`.
:::

:::mistake "Summing a column that is not a number"
`awk '{ total += $2 } END { print total }' students.txt` adds the **branch** column. Branch
names are non-numeric strings, so each counts as `0` and the total prints `0` (gawk may add
`warning: attempt to use non-numeric string`). Always confirm the field number from the header
or by printing `$1, $2, $3` on line 1. In `students.txt` marks are `$3`; in `students.csv` they
are `$4`; in `sales.csv` revenue is `$5 * $6`.
:::

:::mistake "Forgetting that /re/ looks at the whole line"
`awk '/IT/ { c++ } END { print c }' students.txt` counts lines containing the letters `IT`
anywhere — including a name or branch such as `IT` inside `DIGITAL`. Use a field test
`$2 == "IT"` when you mean the branch column, and `/IT/` only when you mean "anywhere on the
line".
:::

:::tip "Build reports from the inside out"
Write the grouping loop first with one `print` for every key, confirm the numbers, then add
`printf` formatting and the fixed-order loop. Debugging a one-line awk program is easy if you
temporarily add `{ print "DEBUG", NR, $0 }` — and because awk reads stdin, you can pipe that
debug program the same input.
:::

## A small scratch pipeline

Here is the whole idea in one pipeline on the dataset, counting how many students scored at
least 80 and printing their names:

```transcript
$ printf 'Amit CSE 85\nNeha IT 92\nRahul CSE 74\nPriya IT 88\nAnkit ECE 79\nRiya CSE 91\n' > students.txt
$ awk '$3 >= 80 { n++; names = names " " $1 } END { print n " scored 80+: " names }' students.txt
4 scored 80+:  Amit Neha Priya Riya
```

String concatenation with no operator builds the list; `n` counts the selected rows without
using `NR`. (The double space comes from `" scored 80+: "` ending in a space plus `names`
starting with one — trivial to tidy by dropping one of them.)

:::exam "Exam tip — read the expected output backwards"
When a question gives expected output such as `CSE 3 83.3333`, identify: the key (`$2`), the
counter (`cnt[$2]++`), the sum (`sum[$2] += $3`), the format (`%s %d %.4f`), and the order
(explicit key list). Marks are usually given for each of those five steps. State clearly that
associative arrays are indexed by strings and must be iterated with `for (key in array)`, and
that the iteration order is unspecified unless you sort or use an order array.
:::

:::checkpoint "Check yourself"
1. What is the value of an array element that has never been assigned, in a numeric context?
2. Write the rule that counts each branch into `cnt[$2]`.
3. Why does the CSE branch average come out as 83.3333 rather than 84.8333?
4. What does `!seen[$0]++` do on the second occurrence of a line?
5. What is wrong with `awk '$3 > 80 { s += $3 } END { print s / NR }' students.txt`?
6. How do you print an associative array's keys in alphabetical order portably?
:::
