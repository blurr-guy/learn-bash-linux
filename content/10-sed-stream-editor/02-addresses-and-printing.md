:::why "Point sed at exact lines, regex matches or blocks"

A sed command may be prefixed by an **address**: a line number, `$` for the last line, a `/regex/`, or a range `start,end`. Without `-n`, sed prints every line; `-n` suppresses automatic printing and leaves printing to an explicit `p`.

| Command | Meaning |
|---|---|
| `sed -n '1,3p' file` | print lines 1 through 3 |
| `sed -n '/BEGIN/,/END/p' file` | print from a BEGIN line through an END line |
| `sed '5d' file` | delete line 5 |
| `sed '/^#/d' file` | delete comment lines |
| `sed '1d' file` | drop header line 1 |
| `sed -n '$p' file` | print only the last line |
| `sed '2,4!d' file` | `!` negates the address: delete everything except 2–4 |

```transcript
$ printf 'one\ntwo\nthree\nfour\nfive\n' > nums.txt
$ sed -n '2,4p' nums.txt
two
three
four
$ sed '1d' nums.txt
two
three
four
five
$ sed -n '$p' nums.txt
five
$ sed -n '/BEGIN/,/END/p' nums.txt
```
:::
