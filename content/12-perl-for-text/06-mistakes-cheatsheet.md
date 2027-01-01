:::why "Perl rewards exactness and punishes vague knowledge"
Most Perl marks are lost in the same few places: confusing `=` and `=~`, comparing numbers as strings, forgetting `my` under `use strict`, using `$_` after a different loop overwrote it, or misreading `-n` versus `-p`. This section collects those traps, a cheat sheet and the answers to the checkpoints so you can revise the whole module in five minutes.
:::

## Common mistakes

:::mistake "if ($x = /foo/) instead of =~"
The single `=` assigns. The left side becomes the number of matches (1 or 0) and `$x` is clobbered. Always write `$x =~ /foo/` for matching and `$x !~ /foo/` for non-matching.
:::

:::mistake "Comparing numbers with eq or strings with =="
`"10" == "2"` is true? No: numeric comparison turns both into numbers, so `10 == 2` is false, but `"10" eq "2"` is string comparison and also false. The classic bug is `"01" == "1"` being true. Use `==`, `!=`, `<`, `>` for numbers; `eq`, `ne`, `lt`, `gt` for strings. `use warnings` catches non-numeric strings in numeric comparisons.
:::

:::mistake "Single-quoted strings do not interpolate"
`print '$name\n'` prints a literal `$name\n`. Use double quotes for interpolation (`"$name\n"`) or concatenation (`.`). Conversely, `@` and `$` in double quotes can expand unexpectedly — escape them or use single quotes when they should be literal.
:::

:::mistake "Modifying a list while looping over it"
A `for` loop aliases the loop variable to each element; changing it inside the loop changes the array. Prefer building a new list or iterating over a copy when filtering. Also, `next` and `last` replace `continue` and `break`.
:::

:::mistake "Forgetting strict and warnings"
Without `use strict;` a typo like `$cout++` silently creates a new variable. Without `use warnings;` printing an undefined value or comparing a non-number gives no clue. Put both at the top of every script.
:::

## Cheat sheet

| Task | Perl |
|---|---|
| Print matching lines | `perl -ne 'print if /pat/' file` |
| Case-insensitive match | `perl -ne 'print if /pat/i' file` |
| Substitute first / all on each line | `perl -pe 's/a/b/'` / `perl -pe 's/a/b/g'` |
| Edit file in place with backup | `perl -pi.bak -e 's/a/b/g' file` |
| Capture groups | `if (/(\d+)-(\d+)/) { print "$1/$2" }` |
| Transpose characters | `perl -pe 'tr/a-z/A-Z/'` |
| Sum a whitespace column | `perl -lane '$s += $F[1]; END { print $s }'` |
| Sum a CSV column | `perl -F, -lane 'next if $. == 1; $s += $F[1]; END { print $s }'` |
| Count words | `perl -lane '$c{$_}++ for @F; END { print "$_ $c{$_}" for keys %c }'` |
| Read files from `@ARGV` or stdin | `while (my $line = <>) { ... }` |
| Safe hash test | `if (exists $h{$k}) { ... }` |
| Sort keys | `for my $k (sort keys %h) { ... }` |
| Die with an error | `open my $fh, '<', $f or die "$f: $!\n";` |

## Checkpoint answers

**Section 04**

1. `/foo/` silently matches against `$_`; `$line =~ /foo/` matches the named variable and leaves `$_` alone.
2. `/g` finds or replaces every occurrence on the line; `/i` matches case-insensitively.
3. `$1` and `$2` hold the substrings captured by the first and second parenthesised groups; they are reset by the next match.
4. `\d` matches a digit; `\D` matches anything that is not a digit.

**Section 05**

1. `-n` runs `while (<>) { ... }` over input lines with no automatic print. `-p` also prints `$_` after the code, which is why substitutions work as filters.
2. `-E` enables newer language features (including `say`) on top of `-e`; both execute the code given on the command line.
3. `<>` reads the files named in `@ARGV` in order, or standard input when `@ARGV` is empty.
4. It replaces every `foo` with `bar` in the file in place and saves the original file as `file.bak`.

**Section 03 quick recall**

1. `elsif` is spelled without an `e` after `els`.
2. `last` exits the loop immediately; `next` skips to the next iteration.
3. `unless ($ok)` runs the block when `$ok` is false; it is `if (! $ok)`.
4. Statement modifiers let a simple statement carry its condition at the end: `print "$_\n" if /error/;`.
