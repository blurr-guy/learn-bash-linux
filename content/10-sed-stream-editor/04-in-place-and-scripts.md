:::why "Change files safely with -i and backups, and keep edits readable"

`sed -i` writes the result back to each named file. `sed -i.bak` first renames the original to `file.bak` (or `file.bak` style suffix) and writes the edited stream to `file`. GNU sed accepts `-i.bak` with no space; BSD/macOS sed requires `-i ''` instead, one of the classic portability differences.

```transcript
$ printf 'teh cat\nteh dog\n' > notes.txt
$ sed -i.bak 's/teh/the/g' notes.txt
$ cat notes.txt
the cat
the dog
$ cat notes.txt.bak
teh cat
teh dog
$ printf 'line one\nline two\n' | sed -e 's/line/LINE/' -e 's/one/1/'
LINE 1
LINE two
```

Practical rules for in-place edits in scripts:

- Quote the sed program in **single quotes** so `$`, `*` and backslashes reach sed untouched.
- Put `--` before filenames so a file called `-n` is not parsed as an option.
- Test the expression with plain `sed` on a sample first, then switch on `-i.bak`.
- Keep multi-command scripts as `-e` options or a here-document script file (`sed -f`), one transformation per line.
- For literal strings with regex metacharacters use a different tool or escape them; sed patterns are regexes.

:::exam "Exam tip — know -n, p, d and g"
`sed -n '/^#/p'` prints comment lines (with `-n`, nothing else prints). `sed '/^#/d'` removes comment lines from the stream. `sed -n '10,20p'` prints an inclusive range. `g` is the only difference between changing one occurrence per line and all of them.
:::

:::
