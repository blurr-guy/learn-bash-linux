:::why "Arguments are a numbered list you can shift through"

A script or function receives its arguments as positional parameters. `$1`…`$9` are the first nine, `${10}` and above need braces. `$#` is the count, `"$@"` expands to all arguments as separate words, and `"$*"` joins them with the first character of `IFS`. `set -- args...` replaces the positional list in the current shell; `shift [N]` discards the first N (default 1) and fails (non-zero, list unchanged if N > `$#`? Bash leaves none? Actually shift returns non-zero and does not shift when N > $#).

```transcript
$ set -- a b c d; shift 2; echo "$# $1"; printf '<%s>\n' "$@"
2 c
<c>
<d>
$ set -- "a b" c; printf '[%s]\n' "$@"
[a b]
[c]
$ f() { echo "n=$# first=${1:-none}"; shift; echo "rest=$*"; }; f one two three
n=3 first=one
rest=two three
$ set -- one two; shift 2; echo "count=$#"; printf 'args=[%s]\n' "$@"
count=0
args=[]
```

Patterns for argument processing:

- Iterate without consuming: `for arg in "$@"; do ...; done`.
- Consume in a loop: `while [ "$#" -gt 0 ]; do case $1 in ...; shift; done`.
- After `getopts`, `shift $((OPTIND - 1))` removes parsed options and leaves operands in `"$@"`.
- Use `--` to stop option parsing: `cmd -- "$file"` protects filenames beginning with `-`.
- Check `$#` before referencing `${1}`; otherwise `set -u` aborts with "unbound variable".
- Copy `"$@"` to functions: `helper "$@"`; writing `$@` or `"$*"` unquoted breaks arguments with spaces.
:::
