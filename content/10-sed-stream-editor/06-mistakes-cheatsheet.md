:::why "Most sed mistakes are quoting, anchoring or forgetting -n"

sed is terse and silent: a pattern that matches nothing produces no error. This closing section lists the traps examiners test, gives a compact reference, and answers the checkpoints.

## Common mistakes

:::mistake "Forgetting -n when using p"
`sed '/error/p' log` prints every line, then prints matching lines again. Use `sed -n '/error/p' log`, or filter with `sed '/error/!d' log`.
:::

:::mistake "Expecting g to work with -n without p"
`s/foo/bar/g` on the default stream changes the line; with `-n` there is no automatic print, so add `p`: `sed -n 's/foo/bar/gp'`. Without `-n`, the command works without `p`.
:::

:::mistake "Using ERE parentheses in BRE"
`sed -E 's/([0-9]+)/(\1)/'` works because `-E` enables ERE. Without `-E`, write `sed 's/\([0-9][0-9]*\)/(\1)/'`. Inconsistent grouping is the usual cause of `invalid reference \1`.
:::

:::mistake "Forgetting to escape a regex metacharacter"
`.` matches any character and `*` repeats. To replace a literal dot use `\.` or choose `grep -F`/other tool; in replacement, `&` expands to the whole match — escape it as `\&` for a literal ampersand.
:::

:::mistake "Running sed -i on unsorted or unexpected input"
`-i` overwrites files immediately. Preview without `-i` or keep a backup (`-i.bak`). Remember GNU and BSD `sed -i` syntax differ; in portable scripts generate a temp file and `mv` it.
:::

:::mistake "Running comm on unsorted files"
comm compares line by line; unsorted files give nonsense. Use `LC_ALL=C sort -u file` for both inputs and the same locale for comm.
:::

## Cheat sheet

| Task | Command |
|---|---|
| Replace first / all per line | `sed 's/old/new/'` / `sed 's/old/new/g'` |
| Replace on matching lines only | `sed '/pat/s/old/new/g'` |
| Print range / regex range | `sed -n '10,20p'`, `sed -n '/start/,/end/p'` |
| Delete comment/blank lines | `sed '/^#/d; /^$/d'` |
| In-place edit with backup | `sed -i.bak 's/a/b/g' file` |
| Insert / append line (GNU) | `sed '1i header'`, `sed '$a footer'` |
| Prefix every line | `sed 's/^/> /'` |
| Add line numbers | `sed = file \| sed 'N;s/\n/: /'` |
| Transliterate | `sed 'y/abc/xyz/'` |
| Use alternate delimiter | `sed 's|/a|/b|g'` |
| Compare / unified diff | `diff -q a b`, `diff -u a b` |
| Common / unique sorted lines | `comm -12 a b`, `comm -23 a b`, `comm -13 a b` |

## Checkpoint answers

1. `s///` changes the first match on each line; `g` changes every non-overlapping match on the line.
2. `-n` suppresses automatic printing of pattern space, so `p` (or `s///p`) must print explicitly.
3. `2,4` is an inclusive line range; `!` negates it, so `sed '2,4!d'` prints only lines 2–4.
4. `&` inserts the whole match, `\1` the first capture group; with `-E` groups are `(...)`, without it `\(...\)`.
5. `sed -i.bak 's/a/b/g' file` edits file in place and saves the previous contents as `file.bak`.
6. `comm -12 a b` prints lines present in both sorted files; sort both with `LC_ALL=C sort -u` first.

:::
