:::why "diff shows edits; comm intersects sorted lists"

`sed` transforms one stream; comparing two versions or two lists has its own tools.

`diff FILE1 FILE2` prints the edits that would turn FILE1 into FILE2. Normal format marks lines with `a` (add), `d` (delete), `c` (change) and `<`/`>` lines. `diff -u` prints a unified patch with context, and `diff -q` just says whether files differ. Exit status: **0 identical, 1 differences, 2 trouble**.

```transcript
$ printf 'alpha\nbeta\ngamma\n' > old.txt
$ printf 'alpha\nbeta changed\ngamma\ndelta\n' > new.txt
$ diff -q old.txt new.txt
Files old.txt and new.txt differ
$ diff -u old.txt new.txt | tail -n +3
@@ -1,3 +1,4 @@
 alpha
-beta
+beta changed
 gamma
+delta
```

`comm` reads two **sorted** files and produces three tab-separated columns: lines only in FILE1, lines only in FILE2, and lines in both. `-1`, `-2`, `-3` suppress columns: `comm -12 a b` prints common lines, `comm -23 a b` only in a, `comm -13 a b` only in b.

```transcript
$ printf 'apple\nbanana\ncherry\n' > a.txt
$ printf 'banana\ncherry\ndate\n' > b.txt
$ comm -12 a.txt b.txt
banana
cherry
$ comm -23 a.txt b.txt
apple
$ comm -13 a.txt b.txt
date
```

If input is not sorted in the same locale, comm's result is garbage. Pipe both through `LC_ALL=C sort -u` first. `diff` also compares directories recursively (`diff -r`), and `cmp` compares byte-by-byte (`cmp -s` is quiet and status-driven).

:::exam "Exam tip — pick the comparison tool by question"
"Which lines are common / only in one file?" → sorted input + `comm -12/-23/-13`. "Show what changed in a file?" → `diff -u`. "Are these two files identical in a script?" → `cmp -s a b` or `diff -q a b` and test `$?`. "Unified diff format marker" → `---` old, `+++` new, `@@` hunk header.
:::

:::
