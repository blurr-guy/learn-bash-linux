:::why "Measure strings and slice them by character position"

`${#var}` gives the **length** in characters of the string (in bytes under `LC_ALL=C` for ASCII; multibyte depends on locale). `${#@}` and `${#*}` give the number of positional parameters; arrays use `${#arr[@]}`. Substring expansion takes the form **`${var:offset:length}`**, with offset 0-based:

- `${var:3}` — from character index 3 to the end.
- `${var:0:3}` — the first 3 characters (a safe prefix).
- `${var: -3}` — the last 3 characters. The **space before `-` is required** when the offset is negative after `:`; otherwise `:-` means default value!
- `${var:2:-1}` — from index 2 up to but not including the last character.
- If length is omitted in `${var:offset}`, it continues to the end; out-of-range offsets yield an empty string or shorter slice, never an error.

```transcript
$ s=abcdefgh; echo "${#s} ${s:0:3} ${s:3} ${s: -3} ${s:2:3}"
8 abc defgh fgh cde
$ s=abcdefgh; echo "${s:1:-2}"
bcdef
$ set -- one two three; echo "count=${#@} first=${1:0:1}"
count=3 first=o
$ empty=; echo "len=${#empty} slice=[${empty:0:2}]"
len=0 slice=[]
```

Substring expansion pairs well with tests: `${var:0:1}` is the first character, `${#var}` lets you reject strings that are too long, and `${var: -4}` can inspect a suffix such as a file extension. With `offset` negative, Bash counts from the end; negative length leaves that many characters off the end.
:::
