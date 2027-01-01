:::why "awk accumulates totals and maps headers; sort formats leaderboards"

Most CSV reporting tasks are three stages: **select** rows (`NR == 1` keeps the header, `$3 >= 80` filters data), **aggregate** with awk variables and arrays (`sum`, `max`, counts by key) and **format or sort** with `printf`, `column -t -s,` or `LC_ALL=C sort -t, -k2,2nr -k1,1`. Because awk field variables are strings, use `+` or `printf %d` for numeric work and remember that `NR` is the physical record number including the header.

```transcript
$ printf 'id,name,score\n1,Ada,90\n2,Bob,75\n3,Cy,90\n' > scores.csv; awk -F, 'NR > 1 { sum += $3; if ($3 > max) max = $3 } END { printf "count=%d sum=%d max=%d\n", NR - 1, sum, max }' scores.csv
count=3 sum=255 max=90
$ awk -F, 'NR > 1 { printf "%s,%d\n", $2, $3 }' scores.csv | LC_ALL=C sort -t, -k2,2nr -k1,1
Ada,90
Cy,90
Bob,75
$ awk -F, 'NR == 1 || $3 >= 80' scores.csv > high.csv; column -t -s, high.csv
id  name  score
1   Ada   90
3   Cy    90
$ awk -F, 'NR == 1 { for (i = 1; i <= NF; i++) h[$i] = i; next } { printf "%s scored %s\n", $h["name"], $h["score"] }' scores.csv
Ada scored 90
Bob scored 75
Cy scored 90
```

Mapping header names to column numbers with `h[$i] = i` makes reports readable and robust against reordered columns. Remember that `sort -t, -k2,2nr` needs `-t,` to split on commas, `n` for numeric and `r` for reverse; without `LC_ALL=C` tie-breaking and text order depend on the user's locale. When writing CSV output, keep `OFS=","` (set `FS=OFS=","` in `BEGIN`) and print header plus matching rows; quoting commas inside values is a job for a real CSV writer.
:::
