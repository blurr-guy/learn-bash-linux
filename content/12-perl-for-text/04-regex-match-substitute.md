:::why "Regex is why Perl exists"
Perl's regular expressions are the reason it became the default text tool of an entire generation of system administrators. It has the same character classes and anchors you learned for grep, plus lazy quantifiers, alternation, capture groups that are easy to reuse, in-place substitution with `s///`, transliteration with `tr///`, and modifiers like `i`, `g` and `x`. The binding operator `=~` is the one new piece of syntax: it says "match this variable against this pattern" instead of the implicit `$_`.
:::

## Matching with =~ and captures

`$var =~ /pattern/` returns true when the pattern matches `$var`. Without `=~`, a bare `/pattern/` matches against `$_`, which is why one-liners are so short. Parentheses capture substrings into `$1`, `$2`, … as long as the match succeeds.

```transcript
$ printf 'Error: disk full\nInfo: all good\n' > log.txt
$ perl -ne 'print if /^error:/i' log.txt
Error: disk full
$ printf '2026-01-15 order 42\n' | perl -ne 'if (/order (\d+)/) { print "order number is $1\n" }'
order number is 42
```

- **Anchors:** `^` start of string, `$` end, `\b` word boundary. With `-n` (loop over lines), `^` and `$` act per line.
- **Character classes:** `\d` digit, `\w` word character, `\s` whitespace, `\D`/`\W`/`\S` their negations.
- **Quantifiers:** `*` zero or more, `+` one or more, `?` zero or one, `{2,4}` between two and four; append `?` for lazy matching (`+?`).
- **Alternation:** `cat|dog` matches either; group it with `(?:cat|dog)` when you do not need a capture.

## Substitution and transliteration

`s/pattern/replacement/` edits a variable in place. It changes `$_` by default, so `perl -pe 's/.../.../'` is a stream editor. Add `g` for every match on the line and `i` for case-insensitive matching.

```transcript
$ printf 'teh cat and teh dog\n' | perl -pe 's/\bteh\b/the/g'
the cat and the dog
$ printf 'a-b-c\n' | perl -pe 's/-/_/'
a_b-c
$ printf 'a-b-c\n' | perl -pe 'tr/a-z/A-Z/'
A-B-C
```

Captured groups are available in the replacement as `$1`, `$2`, …:

```transcript
$ printf '2026-01-15\n' | perl -pe 's/^(\d+)-(\d+)-(\d+)$/$3\/$2\/$1/'
15/01/2026
```

`tr///` transliterates characters (like `tr` in the shell). To write a literal `/` inside `s///` or a regex, escape it as `\/` or choose another delimiter: `s{/}{-}g` or `s#/#-#g`.

:::exam "Exam tip — =~ versus ="
In Perl, `=` is assignment and `=~` binds a regular expression to a variable. Writing `if ($line = /error/)` assigns the result of matching `$_` instead of `$line` and is almost always a mistake. Write `if ($line =~ /error/)`; modern Perl with `use warnings` warns about this. Quote question: "vector of features of Perl" — mention practical extraction and reporting, built-in regex, hashes, cross-platform, and CPAN without listing every feature.
:::

:::checkpoint "Check yourself"
1. What is the difference between `/foo/` and `$line =~ /foo/` inside a `-ne` loop?
2. What does the `/g` modifier do on `s///`? What does `/i` do?
3. What are `$1` and `$2` after a successful `/(\w+)=(\w+)/` match?
4. Which character class matches a digit, and which matches a non-digit?
:::
