:::why "Unsafe curl options, hidden pipeline failures, unbounded loops and unvalidated inputs"

Review these before writing scripts that talk to services.

## Common mistakes

:::mistake "Bare curl in scripts"
Without `-f`, HTTP 404/500 bodies are written to stdout and curl exits 0, so downstream code treats an error page as data. Use `curl -fsS --connect-timeout 3 --max-time 10`.
:::

:::mistake "Unbounded retries and no timeout"
`until curl ...; do sleep 5; done` can hang forever. Always set connect and total timeouts and cap the number of attempts.
:::

:::mistake "Trusting the URL or host from input"
Concatenating user input into a URL or shell command enables option injection and unexpected schemes. Validate scheme, host and port with allow-list regexes and pass values as quoted arguments.
:::

:::mistake "Ignoring pipeline status"
`curl URL | jq ...` reports jq's status unless `pipefail` is set, hiding a failed download. Save to a checked temp file or enable `set -o pipefail`.
:::

## Cheat sheet

| Task | Command / option |
|---|---|
| Quiet, fail, show errors | `curl -fsS URL` |
| Save body to file | `curl -fsS -o file URL` |
| Connection / total timeout | `--connect-timeout 3 --max-time 10` |
| Print status metadata | `-w 'http=%{http_code} exit=%{exitcode}\n'` |
| Built-in retries | `--retry 3 --retry-delay 2` |
| Pipe curl into jq safely | `set -o pipefail; curl -fsS URL | jq ...` |
| Validate JSON shape | `jq -e 'type == "array"' file` |
| Raw string output | `jq -r '.name'` |
| Filter records | `jq -r '.[] | select(.healthy) | .name'` |
| TSV rows for awk/sort | `jq -r '.[] | [.name, (.port|tostring)] | @tsv'` |
| Build JSON from shell vars | `jq -n --arg env prod '{env: $env}'` |
| Sum extracted numbers | `jq '[...] | add'` or `... | jq -s 'add'` |
| Check decimal port | `[[ $p =~ ^[0-9]{1,5}$ ]] && (( 10#$p >= 1 && 10#$p <= 65535 ))` |

## Checkpoint answers

1. `-f` makes curl exit non-zero and suppress the response body on HTTP errors (and transfer failures); without it curl exits 0 and prints error pages.
2. `-s` silences the progress meter and error messages; `-S` restores error messages when `-s` is used.
3. `--connect-timeout` limits establishing the connection; `--max-time` limits the whole transfer attempt.
4. `%{http_code}` reports `000` for non-HTTP transfers such as `file://` because no HTTP status exists.
5. `set -o pipefail` makes the pipeline return the rightmost non-zero status, so a failed curl is not hidden by jq.
6. Validate with `^[0-9]+$` (or bounded digits), convert with `$((10#$port))`, and require 1–65535; leading zeros otherwise risk octal interpretation.
7. Write each attempt to a temp file, validate the body, rename atomically only after success, bound attempts, and report a clear failure after the last attempt.
8. Use `jq -n --arg env "$env" --argjson n "$n" '{env: $env, n: $n}'` so jq quotes and escapes values and preserves JSON types.

:::
