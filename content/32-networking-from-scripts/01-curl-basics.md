:::why "curl is the default HTTP client inside scripts; learn its quiet, fail-safe flags and timeouts"

`curl` transfers data for many URL schemes and is preinstalled on most systems. In scripts you almost never want bare `curl URL`: progress meters pollute stderr, HTTP 404 pages are written to stdout unless `-f` is used, and a hung server can block forever. The workhorse flag set is `curl -fsS --connect-timeout 3 --max-time 10 URL`: `-f` (`--fail`) makes HTTP error statuses and transfer failures produce a non-zero exit status and no body, `-s` silences the progress meter, `-S` still shows error messages when combined with `-s`, and the timeouts bound connection and total transfer time. `-o FILE` writes the body to a file; `-w FORMAT` prints transfer metadata after the body. For learning and tests, `curl` also supports `file://` URLs pointing at local files, so pipelines can be exercised completely offline.

```transcript
$ printf '{"name":"api","port":8080}\n' > api.json; curl -fsS --max-time 5 "file://$PWD/api.json"
{"name":"api","port":8080}
$ curl -fsS --connect-timeout 3 --max-time 5 -o copy.json -w 'size=%{size_download}\n' "file://$PWD/api.json"; cat copy.json
size=27
{"name":"api","port":8080}
$ curl -fsS --max-time 5 "file://$PWD/ghost.json" 2>/dev/null; echo "status=$?"
status=37
$ curl -sS -o /dev/null -w 'http=%{http_code} exit=%{exitcode}\n' "file://$PWD/api.json"
http=000 exit=0
```

Always quote URLs and pass user-controlled values as arguments rather than building shell code. Validate the scheme before calling curl: only allow `https://` (and `http://` for local development or explicitly allowed hosts). A local-path practice helper can detect `*://*` or otherwise prefix `file://$PWD/`. `%{http_code}` is `000` for `file://` transfers because there is no HTTP response; `%{exitcode}` reports curl's exit status. Prefer `--fail-with-body` only when you deliberately need the error body; otherwise `-fsS` keeps failures clean and lets `set -e` react.
:::
