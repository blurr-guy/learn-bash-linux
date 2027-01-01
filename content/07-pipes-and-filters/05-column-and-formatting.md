:::why "Readable output is part of the job"
Plain pipeline output is ugly when columns have different widths or CSV commas jam fields together. `column -t` turns delimiter-separated text into a neat aligned table in one command, and `nl` adds line numbers without leaving the shell. These small formatters are frequently asked in lab exams and make script output look professional — while reminding you never to parse the formatted table; parse the raw data instead.
:::

## column: align fields into columns

`column -t` reads lines, splits each into fields (whitespace by default, or the character given with `-s`), pads every field to the width of the widest entry in its column, and prints the table with two spaces between columns.

```transcript
$ printf 'name,port\nalpha,8080\nbeta,9090\n' > ports.csv
$ column -t -s, ports.csv
name   port
alpha  8080
beta   9090
$ printf 'red 3\nblue 12\ngreen 7\n' | column -t
red    3
blue   12
green  7
```

Useful options:
- `-s,` — input field separator is comma (without `-s`, only whitespace separates fields).
- `-t` — create a table (determine column widths).
- `-o ' | '` — output separator between columns (for example a pipe look).
- `-N name,count -R 2` — add headers and right-align numeric column 2 (GNU `column`).
- With **no** `-t`, `column` fills down then across; for listings that is rarely what you want in reports.

## nl and other presentation filters

`nl` numbers lines. Unlike `cat -n`, it can skip blank lines by default and lets you control width and separator:

```transcript
$ printf 'alpha\nbeta\ngamma\n' | nl -w2 -s': '
 1: alpha
 2: beta
 3: gamma
```

Other small formatters you will meet:
- `fmt -w 60` re-wraps paragraphs to a width.
- `fold -w 40` hard-wraps long lines at a width.
- `expand` converts tabs to spaces; `unexpand` does the reverse.
- `rev` reverses each line's characters (useful to extract a last field with `cut`).

```transcript
$ printf 'one two three\n' | rev
eerht owt eno
$ printf 'a\tb\n' | expand -t 4 | cat -A
a   b$
$ printf 'a\tb\n' | expand -t 4
a   b
```

`cat -A` shows control characters (`$` marks end of line, `^I` a Tab), which is handy when debugging invisible whitespace. Do not use formatted output as input to another program: column spacing is for humans.

:::exam "Exam tip — column -t -s, is the CSV-beautifier"
When a question says "display a comma-separated file as aligned columns", the expected answer is `column -t -s, file`. Plain `column -t file` only works for whitespace-separated input. Remember `-s` takes the input delimiter; `-o` sets the output separator.
:::
