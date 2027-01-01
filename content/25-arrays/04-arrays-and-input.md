:::why "mapfile, read -a and quoted split results turn text into arrays safely"

`mapfile -t array` (synonym `readarray -t`) reads stdin into an array with one element per line, stripping trailing newlines; `-t` is essential or elements keep their newline characters. `read -r -a array` splits a single line into fields using `IFS`. Command substitution in `arr=($(...))` is risky because it splits on all whitespace and globs, so prefer `mapfile -t` or a `while read` loop.

```transcript
$ printf 'alpha\nbeta gamma\n' | { mapfile -t lines; echo "count=${#lines[@]}"; printf '[%s]\n' "${lines[1]}"; }
count=2
[beta gamma]
$ printf 'a,b,,c\n' | { IFS=, read -r -a parts; echo "fields=${#parts[@]} third=[${parts[2]}]"; }
fields=4 third=[]
$ printf 'one\n\nthree\n' | { mapfile -t arr; echo "${#arr[@]}"; }
3
$ shopt -s nullglob; files=(*.txt); echo "first=${files[0]:-none}"
first=none
```

`mapfile -t` also supports `-n COUNT` to limit lines and `-O ORIGIN` to start at an index. `read -a` keeps consecutive delimiters as empty fields when the delimiter is non-whitespace like a comma, which is exactly what CSV-style parsing needs. For file names from `find`, use `-print0` and `while IFS= read -r -d '' f; do files+=("$f"); done < <(...)`, which survives spaces and newlines.
:::
