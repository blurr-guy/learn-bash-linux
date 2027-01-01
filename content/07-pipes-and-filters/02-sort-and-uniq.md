:::why "uniq only sees neighbours"
`uniq` removes or counts **adjacent** duplicate lines. Point it at an unsorted file and duplicates hidden between other lines survive — the single most common pipeline bug in exams and real scripts. The fix is always `sort ... | uniq ...`, and once you know that pair you can produce frequency tables, deduplicate lists and find the most common value in one line.
:::

## sort options worth knowing

| Option | Effect |
|---|---|
| `sort` | ascending lexicographic order according to the locale; numbers sort as text (`10` before `2`) |
| `sort -n` | numeric ascending order |
| `sort -r` | reverse order |
| `sort -u` | sort and remove duplicate lines (same as `sort | uniq`) |
| `sort -k N` | sort by field N (fields separated by whitespace; use `-t` to change the separator) |
| `sort -t, -k 2,2n` | comma-separated, sort numerically by the second field |
| `sort -f` | ignore case |
| `sort -h` | human-readable sizes (`2K` before `1M`) |
| `LC_ALL=C sort` | byte order, independent of locale |

## uniq options

- `uniq` — remove **adjacent** duplicates from sorted input.
- `uniq -c` — prefix each line with its count (padded with spaces).
- `uniq -d` — print only lines that occur more than once, once per run.
- `uniq -u` — print only lines that occur exactly once.
- `uniq -i` — ignore case while comparing adjacent lines.

```transcript
$ printf 'pear\napple\npear\nbanana\napple\npear\n' > list.txt
$ sort list.txt
apple
apple
banana
pear
pear
pear
$ sort list.txt | uniq -c
      2 apple
      1 banana
      3 pear
$ sort list.txt | uniq -c | sort -nr
      3 pear
      2 apple
      1 banana
$ sort -u list.txt
apple
banana
pear
```

"Top three most frequent lines" is the classic `sort | uniq -c | sort -nr | head -n 3`. For a deterministic tie order, sort by count descending **and** line ascending: `sort -k1,1nr -k2,2`. Note that when the input goes through `uniq -c`, field 1 is the count and field 2 is the value (with leading spaces in field 1 ignored by `sort -n`/`-k1,1nr`).

:::exam "Exam tip — feed uniq sorted input"
If an exam question asks why `cat file | uniq -c` gives wrong counts, the answer is that `uniq` compares only consecutive lines, so the file must be sorted first. Also remember `sort -u` deduplicates more efficiently than `sort | uniq`.
:::
