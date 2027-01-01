:::why "Pipelines fail silently in predictable ways"
A pipeline is only as good as its weakest stage: an unsorted `uniq`, a numeric column sorted as text, `cut` mangling quoted CSV, or a hidden `cat` that hides which command failed. This section collects those traps, a cheat sheet for the whole module, and the checkpoint answers you need before the quiz.
:::

## Common mistakes

:::mistake "uniq before sort"
`uniq -c` only collapses identical **adjacent** lines. Running `cat access.log | uniq -c` on an unsorted log counts almost everything once. Always sort first when combining with `uniq` (unless the data is already grouped).
:::

:::mistake "Sorting numbers as text"
`printf '10\\n2\\n1\\n' | sort` prints `1 10 2` because the comparison is lexicographic. Add `-n` for numeric order, `-h` for sizes such as 2K/1M, or `-V` for version strings.
:::

:::mistake "Useless use of cat"
`cat file | grep foo | wc -l` spawns an extra process for nothing. Prefer `grep -c foo file` or `grep foo file | wc -l`. More importantly, `cat` hides which stage failed when you inspect `$?` under `pipefail`.
:::

:::mistake "Expecting cut to parse CSV"
`cut -d, -f2` splits on every comma, including commas inside quoted fields. For real CSV with quotes, use a parser such as `awk` (with care), `python3`, or Perl's `Text::CSV`; `cut` is only for simple delimiter-separated data.
:::

:::mistake "Variable assigned inside a pipeline disappears"
By default the last stage of a pipeline runs in a subshell. `printf 'a\\nb\\n' | while read -r l; do n=$((n+1)); done; echo $n` prints empty. Use `while ... done < <(command)` (process substitution) or `shopt -s lastpipe` so the loop runs in the current shell.
:::

:::mistake "Piping stderr by accident or missing it"
`cmd | grep ERROR` pipes only stdout. Add `2>&1` before the pipe to merge error messages into the stream: `cmd 2>&1 | tee run.log`. Conversely, do not merge stderr into data if it will corrupt the processing.
:::

## Cheat sheet

| Task | Pipeline or command |
|---|---|
| Unique sorted lines | `sort -u file` |
| Count occurrences | `sort file \| uniq -c` |
| Most frequent first | `sort file \| uniq -c \| sort -nr` |
| Deterministic top N | `... \| sort -k1,1nr -k2,2 \| head -n 5` |
| Numeric sort | `sort -n`, `sort -k2,2n`, `sort -t, -k2,2nr` |
| Select columns | `cut -d, -f1,3`, `cut -c1-10`, `cut -f2-` |
| Change/delete/squeeze chars | `tr 'a-z' 'A-Z'`, `tr -d '\\r'`, `tr -s ' '` |
| Split words one per line | `tr -s '[:space:]' '\\n'` |
| Join files side by side | `paste a b`, `paste -d' ' a b` |
| Flatten lines to one | `paste -sd, -` |
| First/last N lines | `head -n 5`, `tail -n 5` |
| Skip first line (header) | `tail -n +2 file` |
| Print lines N..M | `tail -n +N file \| head -n $((M-N+1))` |
| Save and pass through | `cmd \| tee log.txt \| next` |
| Align delimiter table | `column -t -s, file` |
| Number lines | `nl -ba`, `nl -w2 -s': '` |

## Checkpoint answers

**Section 01**

1. A pipe connects the stdout of the left command to the stdin of the right command; stderr stays separate.
2. By default a pipeline exits with the status of its last command; `set -o pipefail` makes it return the last non-zero status among the stages.
3. `false | true` is status 0; with `pipefail` it is status 1.
4. By default the `while` loop runs in a subshell, so its variable assignments vanish after the pipe. Use a redirect with process substitution (`done < <(cmd)`) or `shopt -s lastpipe`.

**Section 02**

1. `uniq` only compares consecutive lines, so unsorted input leaves separated duplicates intact. Sort first.
2. `sort -u` sorts and removes duplicates in one step; `sort | uniq` is equivalent but extra stage.
3. `sort` uses lexicographic order where `10` comes before `2`; `sort -n` compares numbers so `2` comes before `10`.
4. Key 1 is the count, so `sort -k1,1nr` reverses numerically by count and `-k2,2` breaks ties by the word in ascending order.

**Section 03**

1. `wc -l` counts newline characters — lines; `wc -w` counts whitespace-separated words; `wc -c` counts bytes.
2. `cut -d, -f2` takes the second comma-separated field; `-f1,3` takes fields 1 and 3 in that order.
3. `tr` reads only standard input and translates or deletes characters; it does not accept filename arguments.
4. `paste -d' ' a.txt b.txt` joins corresponding lines with a space; `paste -sd, -` joins all lines into one comma-separated line.

**Section 04**

1. `tail -n +3 file` prints from line 3 to the end.
2. `head -n 10 file | tail -n 1` or `sed -n '10p' file` prints only line 10.
3. `tee` writes its stdin to stdout and to the named file(s); `-a` appends instead of overwriting.
4. Put `2>&1` before the pipe: `cmd 2>&1 | tee all.log`.

**Section 05**

1. `column -t -s, file` uses comma as the input field separator and aligns the columns.
2. `nl -ba` numbers all lines including blank ones; plain `nl` skips blank lines by default.
3. `expand` turns tabs into spaces; `cat -A` displays them as `^I` so they become visible.
4. No — alignment depends on terminal widths and the data; parsing program output should rely on stable delimiters from the raw command, not cosmetic spacing.
