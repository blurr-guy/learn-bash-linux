:::why "Most filters work on one line, one field or one character"
Text in Unix is a stream of lines. Some jobs are about the **whole stream** (`wc` counts), some about **fields** inside each line (`cut` selects), some about **characters** (`tr` translates) and some about **arranging lines side by side** (`paste`). Together with `sort` and `uniq` these cover a surprising share of every text-processing question, and they are all tiny, predictable filters.
:::

## wc: lines, words, bytes

`wc` with no options prints three numbers per input: **lines**, **words**, **bytes** (padded with spaces). Use `wc -l`, `wc -w`, `wc -c` to select one. With a file argument it also prints the filename; reading from stdin prints only the numbers.

```transcript
$ printf 'alice,30,admin\nbob,25,dev\ncarol,35,ops\n' > staff.csv
$ wc -l staff.csv
3 staff.csv
$ cut -d, -f2 staff.csv | wc -l
3
```

## cut: select fields or characters

- `cut -d, -f1,3 file` — fields 1 and 3 when the delimiter is comma (the default delimiter is Tab).
- `cut -f2-4 file` — fields 2 through 4; `cut -c1-3 file` — the first three characters of each line.
- `cut` does **not** understand CSV quoting: a comma inside quotes still splits the field.
- `cut` does not reorder fields, and by default it prints a line even if it contains no delimiter at all.

```transcript
$ printf 'alice,30,admin\nbob,25,dev\ncarol,35,ops\n' > staff.csv
$ cut -d, -f1,3 staff.csv
alice,admin
bob,dev
carol,ops
$ cut -d, -f2 staff.csv | paste -sd, -
30,25,35
$ cut -d, -f1,2 staff.csv | tr ',' ':'
alice:30
bob:25
carol:35
```

## tr: translate or delete characters

`tr` reads stdin, maps characters from `SET1` to `SET2`, and writes stdout. It never takes filenames.

- `tr 'a-z' 'A-Z'` — uppercase ASCII letters.
- `tr -d '[:space:]'` — delete spaces, tabs and newlines (joining lines into one).
- `tr -s ' '` — squeeze runs of spaces into one; `tr -s '[:space:]' '\n'` splits words onto lines.
- `tr -d '\r'` — strip Windows carriage returns.
- Ranges like `a-z` use the locale; `LC_ALL=C tr` makes them predictable byte ranges.

## paste: put lines side by side

- `paste a.txt b.txt` joins corresponding lines with a Tab.
- `paste -d' ' a.txt b.txt` uses a space delimiter instead.
- `paste -s -d, -` serialises all input lines into one comma-separated line.

```transcript
$ printf 'alice,30,admin\nbob,25,dev\ncarol,35,ops\n' > staff.csv
$ printf 'a\nb\n' > a.txt
$ printf '1\n2\n' > b.txt
$ paste -d' ' a.txt b.txt
a 1
b 2
$ printf 'a   b\t\tc\n' | tr -s ' \t' ' '
a b c
```

:::exam "Exam tip — choose the tool by unit"
Whole lines? `wc -l`, `head`, `tail`. Whole line content? `sort`, `uniq`. Fields? `cut` (simple separators) or `awk`. Characters? `tr`, `cut -c`, `rev`. Side by side? `paste`. Lining up columns? `column -t`. If a question says "change commas to colons", the expected answer is `tr ',' ':' < file`, not `cut`.
:::
