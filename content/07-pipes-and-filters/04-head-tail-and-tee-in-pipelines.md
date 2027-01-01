:::why "Look at the ends and branch a copy"
Pipelines are streams, and often you want only the beginning (`head`), only the end (`tail`), or to watch data while also saving it (`tee`). These three commands make pipelines practical to debug and let you build top-N reports. `head` and `tail` also have offset options (`-n +N`) that are the standard way to skip headers or take "everything from line N onward".
:::

## head and tail

| Command | Prints |
|---|---|
| `head -n 5 file` | first 5 lines (default 10) |
| `head -c 20 file` | first 20 bytes |
| `tail -n 5 file` | last 5 lines (default 10) |
| `tail -n +3 file` | everything starting at line 3 (skip the first two lines) |
| `tail -f app.log` | last lines, then follow appended data (`-F` survives rotation) |
| `tail -c 100 file` | last 100 bytes |

```transcript
$ printf 'line1\nline2\nline3\nline4\nline5\n' > nums.txt
$ head -n 2 nums.txt
line1
line2
$ tail -n 2 nums.txt
line4
line5
$ head -n 3 nums.txt | tail -n 1
line3
$ tail -n +4 nums.txt
line4
line5
$ tail -n +2 nums.txt | head -n 2
line2
line3
```

The combination `head -n K | tail -n 1` prints the K-th line, and `tail -n +N | head -n M` prints M lines starting at line N. `tail -n +2` is the standard way to skip a CSV header.

## tee: save a copy while passing data on

`tee` reads stdin and writes it to **both** stdout and one or more files. Place it in the middle of a pipeline when you want to keep an intermediate result or show progress:

```transcript
$ printf 'x\ny\nz\n' | tee copy.txt | wc -l
3
$ cat copy.txt
x
y
z
$ printf 'first\n' > log.txt
$ printf 'second\n' | tee -a log.txt
second
$ cat log.txt
first
second
```

- **`tee file`** overwrites `file`; **`tee -a file`** appends.
- **`cmd | tee file | next`** saves exactly what the next stage receives (before any filtering `next` does).
- To capture **both stdout and stderr**, redirect first: `cmd 2>&1 | tee run.log`.
- With `set -o pipefail`, remember a downstream `head` that closes early can make the upstream writer exit with status 141 (SIGPIPE) in very large streams.

:::exam "Exam tip — head as a pipeline terminator"
In "show the five largest files", the pipeline ends with `head -n 5` or `sort ... | head -n 5`. To print only the first and last line of a file: `head -n 1 file; tail -n 1 file` (not a pipe). Remember `head -n -2` prints all but the last two lines on GNU systems.
:::
