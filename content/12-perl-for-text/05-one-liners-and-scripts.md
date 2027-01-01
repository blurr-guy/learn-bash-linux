:::why "One-liners are how Perl is actually used"
You rarely write a large Perl application on the command line. You write a short filter that replaces a five-stage `grep`/`sed`/`awk` pipeline with one readable command: count words, sum a column, rewrite files in place, pick fields out of a log. Perl's command-line switches — `-e`, `-n`, `-p`, `-l`, `-a`, `-i` — turn its loop and print defaults into exactly those filters. When a task outgrows one line, the same code moves into a script with `strict` and `warnings` at the top.
:::

## The switches that matter

| Switch | Meaning |
|---|---|
| `-e 'code'` | run this code |
| `-n` | wrap the code in `while (<>) { ... }` (read lines, do not auto-print) |
| `-p` | same as `-n` but auto-print `$_` after each iteration |
| `-l` | process line endings: chomp input and add newline on output |
| `-a` | autosplit each input line on whitespace into `@F` (use with `-n`/`-p`) |
| `-F,` | split on a different separator (for example comma) with `-a` |
| `-i` / `-i.bak` | edit files in place, optionally saving a backup extension |
| `-E 'code'` | like `-e` but enables newer features such as `say` |

```transcript
$ printf 'alpha\nbeta\ngamma\n' > words.txt
$ perl -ne 'print "$.: $_" if /^b/' words.txt
2: beta
$ printf 'a 2\nb 3\nc 4\n' > nums.txt
$ perl -lane 'next unless $F[0] eq "b" || $F[0] eq "c"; $sum += $F[1]; END { print "sum=$sum" }' nums.txt
sum=7
```

`$.` is the current line number, `$_` is the current line and `@F` is the auto-split list. `-l` chomps the newline on input and ensures `print` adds one, so formatted output does not get doubled newlines.

## In-place editing and angle brackets

```transcript
$ printf 'teh cat\nteh dog\n' > notes.txt
$ perl -pi.bak -e 's/\bteh\b/the/g' notes.txt
$ cat notes.txt
the cat
the dog
$ cat notes.txt.bak
teh cat
teh dog
```

`perl -pi.bak -e '...' files...` is the reliable cross-platform "sed -i with a backup". The empty diamond `<>` reads from the files named on the command line, or from stdin when there are none — that is what lets the same script work as `script.pl file1 file2` or `cat f | script.pl`.

## Scripts worth keeping

A real Perl script starts with `use strict;` and `use warnings;` so undeclared variables and silent mistakes become errors. Declare variables with `my`, read files with a lexical filehandle and check `open`:

```transcript
$ printf 'red blue red\n' | perl -e 'use strict; use warnings; my %c; while (my $line = <>) { chomp $line; $c{$_}++ for split /\s+/, $line; } for my $w (sort keys %c) { print "$w $c{$w}\n" }'
blue 1
red 2
```

Inside a script that reads named files, `<>` uses `@ARGV`, and `$ARGV` tells you the current file name. Open files explicitly with `open my $fh, '<', $path or die "..."`, then `while (my $line = <$fh>)`. Always `close $fh;`.

:::exam "Exam tip — read the switches in order"
When asked what a one-liner does, decode it left to right: `-n` or `-p` chooses the implicit loop, `-l` fixes newlines, `-a` fills `@F`, and `-i` changes where output goes. Then read the code with `$_` as the current line. "What does `perl -lane 'print $F[1]'` do?" prints the second whitespace-separated field of each line.
:::

:::checkpoint "Check yourself"
1. What implicit loop does `-n` add? What does `-p` add on top of it?
2. What is the difference between `-e` and `-E`?
3. What files does `<>` read when no file arguments are given?
4. What does `perl -pi.bak -e 's/foo/bar/g' file` change on disk?
:::
