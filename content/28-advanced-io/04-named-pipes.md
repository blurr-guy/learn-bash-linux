:::why "A FIFO is a file that connects a writer and a reader like a pipeline"

A **named pipe** created with `mkfifo path` looks like a file in the directory but carries a byte stream between processes. Opening a FIFO for reading blocks until a writer opens it, and opening for writing blocks until a reader opens it. That makes FIFOs useful for coordinating processes that do not share a pipeline, or for fan-out/fan-in, but it also means a script that opens the wrong end first can hang. Clean up FIFOs with `rm` or a temp-directory trap.

Named pipes are created with `mkfifo` and used with ordinary redirections: `cat fifo > out &` starts a reader in the background, then `cat data > fifo` feeds it; `wait` collects the background job. For temporary coordination:

```bash
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkfifo "$tmp/pipe"
cat "$tmp/pipe" > result &
pid=$!
cat input > "$tmp/pipe"
wait "$pid"
```

Prefer pipelines for simple one-to-one flow; use FIFOs when independent processes must rendezvous, or when a long-lived reader needs multiple writers over time. Never place a FIFO on a shared path with a predictable name in `/tmp` (use `mktemp -d`), and remember that a FIFO cannot be read twice or replayed—once bytes are consumed they are gone. Also avoid opening a FIFO in read-write mode unless you understand the hang-avoidance semantics.
:::
