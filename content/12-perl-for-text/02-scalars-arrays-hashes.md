:::why "Variables are what grep and sed never gave you"
`sed` has one pattern space and `grep` has none; both forget everything after the line. Perl
gives you named storage that survives from line to line: a scalar for one value, an array for a
list and a hash for a lookup table. Learn the three sigils and the quoting rules and you can
read almost any Perl one-liner or script you meet in the wild.
:::

## Scalars: one value, two flavours

A **scalar** starts with `$` and holds a single value: a number, a string, or (later) a
reference. Perl converts between numbers and strings automatically depending on the
**operator**, not the variable's type. That is why the same `$x` can be added and concatenated:

```transcript
$ perl -e '$x = 5; $y = 3; print $x + $y, "\n"'
8
$ perl -e '$a = "5"; $b = "3"; print $a . $b, "\n"; print $a + $b, "\n"'
53
8
```

- `.` is **string concatenation**: `"5" . "3"` is `"53"`.
- `+` is **numeric addition**: `"5" + "3"` is `8`.
- `print` takes a comma-separated list and prints each item with no separator between them. That
  is why almost every example ends with `, "\n"` — Perl does not add a newline by itself.

The same split exists for comparisons:

| Operation | Numeric | String | Example |
|---|---|---|---|
| equal | `==` | `eq` | `$a == $b`, `$a eq $b` |
| not equal | `!=` | `ne` | `$a != $b` |
| less / greater | `<` `>` | `lt` `gt` | `$mark < 50`, `$name lt "M"` |
| less-or-equal / greater-or-equal | `<=` `>=` | `le` `ge` | `$name le "M"` |
| compare (three-way) | `<=>` | `cmp` | `sort { $a <=> $b } @nums` |

Mixing them up is the classic Perl bug: `"10" == "9"` is **false** because `==` compares as
numbers (10 versus 9), while `"10" lt "9"` is **true** because `lt` compares as strings
("1" sorts before "9"):

```transcript
$ perl -e 'print "10" == "9" ? "numeric: true\n" : "numeric: false\n"'
numeric: false
$ perl -e 'print "10" lt "9" ? "string: true\n" : "string: false\n"'
string: true
```

Arithmetic operators are the familiar ones: `+ - * / % **`, plus `int` to truncate. String
operators include `.` for joining and `x` for repetition:

```transcript
$ perl -e 'print 7 / 2, "\n"; print int(7 / 2), "\n"; print 7 % 2, "\n"; print 2 ** 5, "\n"'
3.5
3
1
32
$ perl -e '$x = 10; $x += 5; print "$x\n"; print "ab" x 3, "\n"'
15
ababab
```

`<=>`, `**`, `x`, `.`, `=~` and `//` are the Perl operators worth remembering.

## Quoting and interpolation

Perl has its own quoting rules, separate from the shell's. Inside the Perl program:

| Form | Interpolates variables? | Escapes (`\n`, `\t`)? | Note |
|---|---|---|---|
| `'single quoted'` | no | only `\\` and `\'` | the literal string |
| `"double quoted"` | **yes** | yes | `"$name scored $mark\n"` |
| `q{text}` | no | no | same as `'…'`, handy when the text has quotes |
| `qq{text}` | yes | yes | same as `"…"` |
| `` `cmd` `` / `qx{cmd}` | yes | — | runs a command and returns its output |

```transcript
$ perl -e '$name = "Amit"; $mark = 85; print "$name scored $mark\n"'
Amit scored 85
$ perl -e '$name = "Amit"; print q{Hello, $name}, "\n"'
Hello, $name
```

Inside double quotes, `$name` and `$mark` are replaced by their values; inside single quotes or
`q{}` the dollar sign is just a character. Two interpolation details matter in reports:

- An **array** interpolates in double quotes joined by spaces: `@names = ("Amit","Neha"); print "@names\n"` prints `Amit Neha`.
- A **hash** does not interpolate; `"$marks{Amit}"` does not work as you hope (Perl sees `$marks`). Use `$marks{Amit}` on its own or `"${marks}{Amit}"` or concatenation / `printf`.

Also remember that the **shell** expands double-quoted `$name` before Perl ever sees it. When a
one-liner is wrapped in shell single quotes, as in `perl -e '…'`, the shell passes `$name`
through untouched. Mixing shell double quotes with Perl variables is the fastest way to an
empty output — see the mistakes section.

## Arrays: ordered lists

An **array** starts with `@`. Assign a list with parentheses, index with `$array[n]` (note the
`$` because a single element is a scalar), get the length with `scalar @array` or `$#array + 1`,
and the last index with `$#array`:

```transcript
$ perl -e '@names = ("Amit", "Neha", "Riya"); print scalar(@names), "\n"; print $names[1], "\n"; print $#names, "\n"'
3
Neha
2
```

`push` and `pop` add and remove at the right-hand end; `shift` and `unshift` do the same on
the left. `split` turns a string into an array, and `join` glues an array back into a string
(module 11's `split` has the same name, but Perl's returns the list directly):

```transcript
$ perl -e '@a = (1, 2); push @a, 3; print "@a\n"; my $last = pop @a; print "$last / @a\n"'
1 2 3
3 / 1 2
$ printf 'Amit,CSE,85\n' | perl -ne 'chomp; @f = split /,/; print join(" | ", @f), "\n"'
Amit | CSE | 85
```

Why `chomp` before `split`? Each line read from a file still ends in `\n`, so the last field
would be `"85\n"`. `chomp` removes that trailing newline; `-l` does it for you in one-liners.

## Hashes: lookup tables and counters

A **hash** (associative array) starts with `%` and maps string keys to scalar values. Declare
it as a list of `key => value` pairs, read one element with `$hash{key}`, and list its keys
with `keys %hash`. `=>` is just a fancy comma that quotes the word on its left.

```transcript
$ perl -e '%m = (Amit => 85, Neha => 92, Riya => 91); print $m{Neha}, "\n"; print join(", ", sort keys %m), "\n"'
92
Amit, Neha, Riya
```

Like awk, a hash entry that has never been assigned reads as `undef`, which acts as `0` in
arithmetic. So counting and summing work the same way as in module 11:

```transcript
$ perl -e '%cnt = (); for my $b ("CSE", "IT", "CSE", "CSE", "IT") { $cnt{$b}++ } for my $b (sort keys %cnt) { print "$b $cnt{$b}\n" }'
CSE 3
IT 2
```

`keys %h` returns the keys in an unspecified order — always wrap it in `sort` when the output
order matters. `values %h` gives the values, `exists $h{key}` tests a key, and `delete
$h{key}` removes it. Iterating an associative array in sorted key order is such a common exam
answer that it is worth memorising: `for my $k (sort keys %h) { print "$k $h{$k}\n" }`.

:::tip "Use `my` and know when you can skip it"
In a full script, declare every variable with `my` (`my $count = 0; my @rows; my %seen;`) and
put `use strict; use warnings;` at the top. In a throw-away one-liner, `my` is optional and
often omitted for brevity, as in the `split` example above. Both forms are valid Perl; modern
style always uses `strict` and `warnings` in files you keep.
:::

:::warning "Truthiness: not everything non-empty is true"
In Perl only these are false: `undef`, `0`, `"0"`, `""` and the empty list. Everything else is
true — including the string `"0.0"` and `"00"`! That trips up C programmers and shell
programmers alike. Test with `defined`, `length` or an explicit comparison when `"0"` is a
legitimate value:

```transcript
$ perl -e '$x = "0"; if ($x) { print "true\n" } else { print "false\n" }'
false
$ perl -e '$x = "0.0"; if ($x) { print "true\n" } else { print "false\n" }'
true
```
:::

:::mistake "Using == to compare strings"
`if ($name == "Amit")` warns `Argument "Amit" isn't numeric in numeric eq (==)` and compares
both as numbers: `"Amit"` becomes 0 and `"Amit"` becomes 0, so the test is **true for every
non-numeric name**. Use `eq` for strings and `==` for numbers. This is the Perl twin of awk's
string-versus-number comparison: the operator decides, not the value.
:::

:::exam "Exam tip — sigils, lists and interpolation"
Short-answer favourites: *"What are scalars, arrays and hashes in Perl?"* (one value with `$`,
ordered list with `@`, associative lookup with `%`), *"Differentiate `==` and `eq`"* (numeric
versus string comparison), *"What is interpolation?"* (variables replaced by their values
inside double quotes, not inside single quotes or `q{}`), and *"What does `chomp` do?"* (removes
a trailing newline from its argument, usually `$_`). Give a one-line example with each.
:::

:::checkpoint "Check yourself"
1. Which sigils do scalars, arrays and hashes use, and how do you access one element of an array or hash?
2. What do `"10" == "9"` and `"10" lt "9"` evaluate to, and why do they differ?
3. What is the output of `perl -e '$n = "Riya"; print "Hi $n\n"; print '\''Hi $n'\'', "\n"'`? (Write it with `q{}` if quoting is awkward.)
4. How do you print the keys of `%count` in alphabetical order with their values?
5. Why is `chomp` needed before `split /,/` in a `-ne` one-liner?
6. Which strings are false in Perl? Is `"0.0"` true or false?
:::
