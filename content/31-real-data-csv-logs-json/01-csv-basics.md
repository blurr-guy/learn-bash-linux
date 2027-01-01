:::why "Split, clean CRLF and handle empty fields without breaking on whitespace"

CSV looks simple: one record per line, fields separated by commas. Real files add a header row, Windows CRLF endings, spaces inside fields and empty fields (`a,b,,c`), so shell word splitting (`for x in $(cat file)`) is the wrong tool. Use `awk -F,` for reports or `IFS=, read -r -a fields` for one line. Strip a trailing `\r` from the last field when files come from Windows; otherwise numeric comparisons see `"90\r"` and string comparisons fail.

```transcript
$ printf 'name,city,score\r\nAda,London,90\r\nBob,New York,75\r\n' > team.csv; awk -F, 'NR > 1 { sub(/\r$/, "", $3); printf "%s|%s|%d\n", $1, $2, $3 }' team.csv
Ada|London|90
Bob|New York|75
$ printf 'a,b,,c\n' | { IFS=, read -r -a f; echo "fields=${#f[@]} third=[${f[2]}]"; }
fields=4 third=[]
$ line='a,b,'; IFS=, read -r -a f <<< "${line},"; echo "fields=${#f[@]} last=[${f[2]}]"
fields=3 last=[]
```

`read -a` drops a trailing empty field because there is nothing after the last comma; appending a sentinel comma (`"${line},"`) makes the final field real. `awk -F,` preserves empty fields naturally. Both approaches split naively on every comma: fields containing quoted commas (`"Doe, Jane"`) need a real CSV parser such as Python's `csv` module or `perl -MText::CSV`; never pretend `cut -d,` understands quoting. Always treat fields as data: validate numbers before arithmetic and never pass them to `eval`.
:::
