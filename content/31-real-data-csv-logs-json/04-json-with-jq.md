:::why "Parse, filter, transform and validate JSON without grep or sed"

JSON is structured data, not line-oriented text, so parse it with `jq` instead of `grep`/`sed`. Basic filters: `.name` reads a field, `.tags[]` iterates an array, `.[]` iterates all elements, `select(.port > 6000)` filters, `length` counts, and string interpolation `"\(.name):\(.port)"` formats output. `-r` (raw output) prints strings without JSON quotes, `-c` prints compact one-line JSON, `-s` slurps a stream of values into one array, and `-e` sets the exit status from the last value (useful in tests: status 1 for `false`/`null`, 0 otherwise). `jq empty file` validates syntax with exit status 0 or non-zero.

```transcript
$ printf '%s\n' '{"name":"api","port":8080,"tags":["web","edge"]}' > svc.json; jq -r '"service=\(.name) port=\(.port) tags=\(.tags | join(","))"' svc.json
service=api port=8080 tags=web,edge
$ jq -e '.port == 8080' svc.json >/dev/null; echo "check=$?"
check=0
$ printf '%s\n' '{"name":"db","port":5432}' '{"name":"api","port":8080}' > svcs.jsonl; jq -r 'select(.port > 6000) | .name' svcs.jsonl
api
$ jq -s 'length' svcs.jsonl
2
$ printf '{"broken": }\n' > broken.json; jq empty broken.json 2>/dev/null; echo "invalid-status=$?"
invalid-status=5
$ jq -n --arg env prod '{env: $env, ports: [80, 443]}' | jq -c .
{"env":"prod","ports":[80,443]}
```

Use `jq -n` to build JSON from shell variables safely (`--arg` passes a string, `--argjson` a JSON value, `--rawfile` file contents) instead of string concatenation, which breaks on quotes and newlines. `jq -e` in an `if` or `||` is the clean way to test a document. Prefer `@tsv` or `@csv` with `-r` when feeding downstream awk/sort pipelines. Check syntax and schema early (`jq -e 'type == "array"'`) and print deterministic output; remember `jq` numbers lose precision beyond typical double ranges, so keep IDs as strings.
:::
