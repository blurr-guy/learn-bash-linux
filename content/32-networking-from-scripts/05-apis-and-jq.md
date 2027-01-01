:::why "Fetch APIs, validate schemas with jq, filter records and construct typed payloads safely"

Most HTTP APIs exchange JSON, so `curl` and `jq` form a complete client toolkit. A robust script fetches into a temporary file, checks the document shape with `jq -e` (for example `type == "array"` and required field types), then extracts with filters such as `.[] | select(.healthy == true) | .name`. Use `jq -r` for plain strings, `@tsv` for pipeline-friendly rows, `sort_by(.name)` for deterministic ordering and `jq -n --arg`/`--argjson` to build request bodies from shell values—string concatenation breaks on quotes and newlines.

```transcript
$ printf '[{"name":"web","port":8080,"healthy":true},{"name":"api","port":9000,"healthy":true},{"name":"auth","port":443,"healthy":false}]\n' > services.json; jq -r 'sort_by(.name)[] | "\(.name)=\(.port) healthy=\(.healthy)"' services.json
api=9000 healthy=true
auth=443 healthy=false
web=8080 healthy=true
$ curl -fsS "file://$PWD/services.json" | jq -r '.[] | select(.healthy) | .name' | LC_ALL=C sort
api
web
$ jq -e 'type == "array" and all(.[]; (.name | type == "string") and (.port | type == "number" and . >= 1 and . <= 65535) and (.healthy | type == "boolean"))' services.json >/dev/null; echo "schema=$?"
schema=0
$ jq -n --arg env prod --argjson replicas 3 '{env: $env, replicas: $replicas}' | jq -c .
{"env":"prod","replicas":3}
$ printf '[{"name":"web","port":8080,"healthy":true}]\n' | jq -r '.[] | [.name, (.port|tostring), (if .healthy then "up" else "down" end)] | @tsv'
web	8080	up
$ jq -r '.[] | select(.healthy) | .port' services.json | jq -s 'add'
17080
```

`jq -s` (slurp) collects a stream of numbers into an array so `add` sums them; `-e` turns a validation filter into an exit status; `-n` with `--arg`/`--argjson` safely serializes shell values. Guard against pagination traps by bounding page counts, and rate-limit loops with modest `sleep` values when talking to real services. Keep API base URLs and tokens in environment variables or configuration files with restrictive permissions—never hard-code secrets, and never echo them to logs or error messages.
:::
