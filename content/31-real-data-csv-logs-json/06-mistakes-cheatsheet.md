:::why "CSV CRLF, awk quoting limits, jq quoting and locale-dependent sorting"

Review these before building reports from real data.

## Common mistakes

:::mistake "Forgetting carriage returns in CRLF files"
The last CSV field becomes `90\r`, breaking numeric tests and printing stray characters. Strip it with `sub(/\r$/, "", $field)` or `line=${line%$'\r'}`.
:::

:::mistake "Using grep/sed/cut on JSON"
JSON whitespace, escaping and nesting break line-based tools. Validate with `jq empty` and extract values with jq filters; use `jq -r` for raw strings.
:::

:::mistake "Sorting text as numbers or without a locale"
`sort -k2,2` compares lexically (`10` before `9`) and locale-dependent tie order varies. Use `-t, -k2,2nr` for numeric descending columns and prefix `LC_ALL=C`.
:::

:::mistake "Bash loops for every log line"
`while read` with `awk`/`grep` per line forks thousands of processes. Use one awk program or a pipeline (`awk | sort | uniq -c`), keeping Bash for orchestration.
:::

## Cheat sheet

| Task | Command |
|---|---|
| Strip CRLF field | `awk -F, '{ sub(/\r$/, "", $NF) }'` |
| Split one CSV line | `IFS=, read -r -a f <<< "${line},"` |
| Header lookup in awk | `NR == 1 { for (i=1;i<=NF;i++) h[$i]=i; next }` |
| Top-N by numeric column | `LC_ALL=C sort -t, -k3,3nr -k1,1` |
| Status counts from log | `awk '{ n[$9]++ } END { for (s in n) print s, n[s] }'` |
| JSON validate | `jq empty file.json` |
| Raw field extraction | `jq -r '.name' file.json` |
| Filter JSON stream | `jq -r 'select(.port > 6000) | .name'` |
| Slurp values | `jq -s 'length' file.jsonl` |
| Boolean test | `if jq -e '.ok' file.json >/dev/null; then ...` |
| Build JSON from variables | `jq -n --arg env prod '{env: $env}'` |
| UTC epoch to ISO | `date -u -d @1791626400 +%Y-%m-%dT%H:%M:%SZ` |
| Elapsed seconds | `$(( $(date -u -d "$end" +%s) - $(date -u -d "$start" +%s) ))` |

## Checkpoint answers

1. `jq -r` prints raw strings without JSON quotes or escaping.
2. `read -a` drops a trailing empty field, so `a,b,` yields 2 fields; append a sentinel comma to keep the trailing empty field as field 3.
3. In the lesson's access-log format, field 9 (`$9`) holds the three-digit status code; `$10` holds response bytes.
4. `jq -e` sets exit status 0 when the last output is neither `false` nor `null`, 1 when it is, and non-zero on invalid JSON or error.
5. `-s` (`--slurp`) reads a stream of JSON values into one array, so `length` counts the records.
6. `LC_ALL=C sort -t, -k3,3nr -k1,1` sorts by column 3 numeric descending then column 1 ascending in byte order.
7. ISO 8601 UTC timestamps are fixed-width and timezone-free, so C-locale lexicographic sort matches chronological order.
8. Convert both endpoints to Unix seconds with `date -u -d ... +%s` and subtract; GNU `date` uses `-d`, macOS uses `-j -f` / `-r`.

:::
