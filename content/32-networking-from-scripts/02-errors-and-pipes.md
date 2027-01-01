:::why "Check curl's exit status, validate payloads and avoid pipelines that hide failures"

A zero exit from curl only means the transfer completed—not that the response is the JSON you expected. Use `-f` so HTTP 404/500 responses do not silently become "successful" output, check curl's status, and validate the payload before using it. When curl pipes into `jq`, the pipeline's status is normally the last command's status: add `set -o pipefail`, save the body to a temporary file, or use `curl ... | jq ...` with `pipefail` enabled so a failed fetch fails the whole pipeline.

```transcript
$ printf '{"name":"api","port":8080}\n' > api.json; curl -fsS "file://$PWD/api.json" | jq -r '"service=\(.name) port=\(.port)"'
service=api port=8080
$ curl -fsS "file://$PWD/ghost.json" 2>/dev/null | wc -c >/dev/null 2>&1; echo "no-pipefail=$?"
no-pipefail=0
$ bash -c 'set -o pipefail; curl -fsS "file://$PWD/ghost.json" 2>/dev/null | wc -c >/dev/null 2>&1; echo "pipefail=$?"'
pipefail=37
$ printf 'not json\n' > bad.txt; curl -fsS "file://$PWD/bad.txt" | jq empty >/dev/null 2>&1; echo "invalid-json=$?"
invalid-json=5
$ tmp=$(mktemp); if curl -fsS --max-time 5 -o "$tmp" "file://$PWD/api.json" && jq -e 'type == "object"' "$tmp" >/dev/null; then echo "valid payload"; fi; rm -f -- "$tmp"
valid payload
```

Validating into a temporary file means one fetch feeds both validation and parsing and avoids downloading twice. `jq -e` sets a useful exit status: 0 when the last output is neither `false` nor `null`, 1 when it is, and non-zero for invalid JSON, so `jq -e 'type == "object"'` is both a syntax and schema check. For endpoints that return large bodies, stream curl directly into jq only when `pipefail` is active; otherwise you may process an error page as if it were data. Keep response files private with `mktemp` and clean them in a trap.
:::
