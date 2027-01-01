:::why "Decisions and repetition are where scripts begin"
A Perl one-liner with `print if /CSE/` already contains an `if`. The moment you need two
conditions, a branch per record, a loop over a list, or a "stop when you find the first match",
you are writing control flow. Perl's syntax here is small and very readable — `if`, `elsif`,
`unless`, `while`, `for`/`foreach`, with `next` and `last` to steer — and it reads close enough
to English that the exam's "write a Perl program to…" questions become transcription.
:::

## Branching: if, elsif, else, unless

The block form is what you expect, with one spelling quirk: the middle keyword is **`elsif`**
(no second `e`), and braces are **required** — Perl does not allow an unbraced body after
`if`:

```transcript
$ perl -e '$m = 85; if ($m >= 90) { print "A\n" } elsif ($m >= 80) { print "B\n" } else { print "C\n" }'
B
```

`unless (CONDITION) { … }` is exactly `if (!CONDITION) { … }` and reads better for negative
tests: `print "not found\n" unless @rows;` (an empty array is false). There is no `elsunless`.
Perl also has `given`/`when` and the ternary `?:` (the same as awk and C):

```transcript
$ perl -e '$x = 0; print "zero\n" unless $x;'
zero
$ perl -e '$m = 92; print $m >= 90 ? "distinction\n" : "pass\n"'
distinction
```

`&&`, `||`, `and`, `or`, `not` combine conditions. The symbolic forms bind tightly and are what
you should use inside `if (...)`; `and`/`or`/`not` are low-precedence forms used mostly for
flow control at the end of a statement (`open ... or die "cannot open: $!";`).

## Statement modifiers: the one-line if

A single statement can carry its condition **at the end**:

```perl
print "$n\n" if $n % 2 == 0;
print "empty\n" unless @rows;
next if /^\s*#/;          # skip comment lines
```

This is the form you will see in almost every Perl one-liner (`perl -ne 'print if /CSE/'`), and
it is a common form in Perl one-liners, for example `print if /unix/i`. There is no `elif` modifier; for more than
one branch use the block `if`/`elsif`/`else`.

## Loops: for, foreach, while, until

Perl has two `while`-style loops and the list loop:

| Loop | Reads as | Typical use |
|---|---|---|
| `while (COND) { … }` | repeat while condition is true | counters, reading records |
| `until (COND) { … }` | repeat until condition becomes true | same idea, negated |
| `for my $x (LIST) { … }` | for each item in LIST, set `$x` | walking an array or a range |
| `foreach my $x (LIST) { … }` | **identical to `for`** | older code often uses this keyword |

`for` and `foreach` are interchangeable in Perl; older code writes `foreach`, many programmers
write `for` for both the C-style and list-style loops. Perl also supports the C-style
`for (my $i = 0; $i < 10; $i++) { … }`.

```transcript
$ perl -e 'for my $n (1..4) { next if $n == 3; print "$n " } print "\n"'
1 2 4
$ perl -e 'for my $n (1..10) { last if $n > 3; print "$n " } print "\n"'
1 2 3
$ perl -e 'my $i = 1; while ($i <= 3) { print "$i\n"; $i++ }'
1
2
3
$ perl -e 'my @marks = (85, 92, 74, 88); for my $m (@marks) { print "$m\n" if $m >= 85 }'
85
92
88
```

`1..4` is the **range operator**: the list `(1, 2, 3, 4)`. `@marks` in list context is the list
of its elements. The loop variable (`my $m`) is freshly scoped to each iteration, so it is safe
to use inside nested loops.

### next, last and redo

Three loop-control keywords replace `continue`/`break` from C:

| Keyword | Effect | C equivalent |
|---|---|---|
| `next` | skip the rest of this iteration, start the next one | `continue` |
| `last` | leave the loop immediately | `break` |
| `redo` | restart this iteration without re-evaluating the condition | (rare) |

A very common pattern is reading a file line by line, skipping what you do not need, and
stopping when you have seen enough:

```perl
while (my $line = <>) {
    next if $line =~ /^\s*#/;     # skip comments
    last if $line =~ /^END/;      # stop at the END marker
    print $line;
}
```

`<>` is the **angle operator** (the "readline" or "diamond" operator): with no file handle
inside it, it reads the next line from the files named on the command line, or from standard
input when there are none. In a `while` condition, `<>` returns `undef` at end of input, which
is false and ends the loop. That is exactly what `-n` wraps around your one-liner — section 05
opens the wrapper up.

:::note "Looping over a hash"
`for my $k (keys %h)` walks the keys, but `keys %h` is unordered. For a stable report write
`for my $k (sort keys %h) { print "$k $h{$k}\n" }`. To walk keys and values together use
`each %h`, but `each` is also unordered and shares one iterator per hash, so avoid mixing it
with `keys` in the same loop.
:::

:::mistake "Forgetting braces or writing 'elseif'"
Perl is not C or PHP here. `if ($x > 0) print "yes";` is a syntax error (`syntax error at -e
line 1, near "print"`); the one-line form must be `print "yes" if $x > 0;`. Likewise `elseif`
is a syntax error — the keyword is `elsif`. And `elif` (from Python) is not a Perl keyword at
all. If the error message points at the token right after the `if (...)` condition, you almost
certainly forgot the opening brace.
:::

:::mistake "Using = in a condition"
`if ($x = 0)` assigns 0 to `$x` and is always false; `if ($x = 5)` assigns 5 and is always
true. Perl even warns `Found = in conditional, should be ==` when warnings are on. Check every
condition for a single `=`; that also applies to regex matches, where the operator is `=~`
(next section), not `=`.
:::

:::exam "Exam tip — 'write a Perl program/loop to…'"
A frequent question asks for a loop that prints numbers or sums an array, or a program that
filters lines. Structure the answer: shebang or `perl -e`, `my` declarations, the loop with
the condition, the action, and a one-sentence note on what `next`/`last` do. For *"what is the
difference between `for` and `foreach` in Perl?"* the correct answer is **none** — they are
synonyms (`foreach` was the traditional keyword, while `for` is common in modern code). For *"what
does `next` do?"* say it skips the remaining statements of the current iteration and moves to
the next one, like `continue` in C.
:::

:::checkpoint "Check yourself"
1. What is wrong with `if ($x > 0) print "yes";` and how do you fix it?
2. Rewrite `if (!$ok) { print "no\n"; }` using `unless`.
3. What are Perl's names for `break` and `continue`?
4. How do you loop over 1 to 5 in Perl, and how do you loop over the elements of `@names`?
5. Why should you write `sort keys %h` instead of `keys %h` in a report?
6. What does `while (my $line = <>) { … }` do?
:::
