:::why "Brace expansion writes loops for you"
Before a command even runs, Bash can expand `{a,b,c}` into three separate words. That turns a long list of repetitive arguments into one short expression: `mkdir -p project/{src,bin,docs}`, `cp file.txt{,.bak}`, `report-{2025,2026}.csv`. Unlike filename globs, brace expansion does **not** check whether the results exist — it is pure text generation and runs first in the expansion order.
:::

## Brace expansion basics

```transcript
$ printf '%s\n' file-{a,b,c}.txt
file-a.txt
file-b.txt
file-c.txt
$ printf '%s\n' {1..3}
1
2
3
$ printf '%s\n' report-{2025,2026}-{jan,feb}.csv
report-2025-jan.csv
report-2025-feb.csv
report-2026-jan.csv
report-2026-feb.csv
$ printf '%s\n' {a..e..2}
a
c
e
```

- **Lists:** `{one,two,three}` produces three words. Spaces after commas are significant, so do not add them unless you want leading spaces in the word.
- **Sequences:** `{1..5}` counts 1 2 3 4 5; `{a..z}` counts letters; `{01..12}` keeps two-digit zero padding; a third `..step` sets the increment (including negative steps).
- **Prefix and suffix:** any text around the braces is attached to each generated word: `dir/{a,b}/x` → `dir/a/x dir/b/x`.
- **Empty alternative:** `file{,.bak}` produces `file file.bak` — the idiom behind `cp notes.txt{,.bak}`.
- **Brace expansion happens before variable expansion**, so `{$a,$b}` does not expand variables inside the braces unless you write `{"$a","$b"}` or avoid braces around them.

## Extended globs (extglob)

For patterns beyond `*`, `?` and `[...]`, Bash has **extended globbing**, disabled by default and turned on with `shopt -s extglob`:

| Extglob | Matches |
|---|---|
| `?(pattern)` | zero or one occurrence |
| `*(pattern)` | zero or more occurrences |
| `+(pattern)` | one or more occurrences |
| `@(pattern|other)` | exactly one of the alternatives |
| `!(pattern)` | anything **except** the pattern |

```text
$ shopt -s extglob
$ printf '%s\n' *.@(jpg|png)       # files ending in .jpg or .png
$ printf '%s\n' !(*.tmp)           # every name that does not end in .tmp
$ printf '%s\n' +(ab).txt          # ab.txt, abab.txt, ...
```

Extglobs only work after `shopt -s extglob` in the current shell, so put that line near the top of a script that relies on them.

## Globs versus braces

| Feature | Brace expansion `{a,b}` | Bracket glob `[ab]` |
|---|---|---|
| Generates | two separate words, whether or not files exist | matches existing filenames with one character |
| Runs | before variable and command expansion | after word splitting and variable expansion |
| Typical use | build names, paths, backups | select files already on disk |

:::exam "Exam tip — predict the word count"
Questions often ask how many arguments `printf '%s\n' {a,b}{1,2}` receives. The answer is four: `a1 a2 b1 b2`. Brace expansions multiply left to right, with the rightmost brace changing fastest. Also remember `{1..5..2}` means step 2, producing `1 3 5`.
:::
