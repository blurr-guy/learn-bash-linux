:::why "Cap every network wait and retry a bounded number of times with validation between attempts"

Networks are flaky: connections time out, servers briefly return 503, and CDN nodes hand back truncated bodies. Set **both** `--connect-timeout` (how long to wait for the connection) and `--max-time` (total attempt limit) so a single request cannot hang. curl's built-in `--retry N --retry-delay 2 --retry-all-errors` retries transient transfer failures, but application-level problems (HTTP 200 with invalid JSON or a mismatched payload) require a shell retry loop that validates each attempt. Always bound retries and delay between them; never loop forever.

```transcript
$ for i in 1 2 3; do if curl -fsS --max-time 5 "file://$PWD/nope.json" -o /dev/null 2>/dev/null; then echo "ok on attempt $i"; break; fi; echo "attempt $i failed"; done
attempt 1 failed
attempt 2 failed
attempt 3 failed
$ bash -c 'printf "{\"ok\":true}\n" > good.json; for i in 1 2; do if curl -fsS --max-time 5 "file://$PWD/good.json" -o resp.tmp 2>/dev/null && jq -e ".ok == true" resp.tmp >/dev/null 2>&1; then echo "validated on attempt $i"; rm -f -- resp.tmp; break; fi; echo "attempt $i invalid"; done'
validated on attempt 1
$ curl -fsS --max-time 5 --retry 2 --retry-delay 0 "file://$PWD/nope.json" 2>/dev/null; echo "status=$?"
status=37
$ bash -c 'sleep 0; echo bounded-backoff-demo'
bounded-backoff-demo
```

In production, add `sleep` with a short delay (or exponential backoff) between attempts, and write each attempt to a temporary file in the destination directory so an existing good file survives failed attempts. Only `mv` the temporary file into place after the fetch and validation succeed. Close a retry loop with an explicit "gave up after N attempts" error and non-zero exit status. `--retry` covers curl-level errors such as timeouts and 5xx responses; it will not retry a 200 response whose JSON fails validation, and it does not retry local `file://` errors like the missing file above.
:::
