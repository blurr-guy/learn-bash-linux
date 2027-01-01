:::why "The flags decide which lines, which part, and how many"

`grep -E PATTERN [FILE...]` is the default regex tool. Its options change what counts as a match and what is printed:

| Option | Effect |
|---|---|
| `-E` | extended regex (ERE) |
| `-i` | ignore case |
| `-v` | invert: print non-matching lines |
| `-n` | prefix each printed line with its line number |
| `-c` | print only the count of matching lines |
| `-o` | print only the matching part, one match per line |
| `-w` | match only whole words (word boundaries) |
| `-x` | match the whole line |
| `-q` | quiet: no output, use the exit status |
| `-r` / `-R` | recurse through directories |
| `-l` / `-L` | print names of matching files / non-matching files |
| `-m N` | stop after N matches per file |

Exit status is **0** when at least one line matches, **1** when none match, and **2** for an error. That makes `if grep -q ...` reliable.

```transcript
$ printf 'Error: disk full\nerror: retry\nInfo: ok\n' | grep -in '^error'
1:Error: disk full
2:error: retry
$ printf 'id=10 id=200\n' | grep -Eo '[0-9]+'
10
200
$ printf 'cat\nconcat\n' | grep -w cat
cat
$ printf 'abc\n123\n' | grep -cE '^[0-9]+$'
1
```
:::
