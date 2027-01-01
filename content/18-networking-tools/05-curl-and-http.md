:::why "curl is the network debugger you already have"
Every networking curriculum eventually points a browser at a URL. In a terminal or a script you do the same thing with `curl`. It speaks HTTP (and HTTPS, FTP and more), shows you the response, separates headers from body, saves files, sends custom methods, headers and JSON bodies, and returns an exit status your script can test. Learning six flags covers almost every exam and scripting question about it.
:::

## What HTTP actually exchanges

An HTTP conversation is a request followed by a response, both plain text with a header block, a blank line and an optional body:

```text
GET /status HTTP/1.1
Host: web1.example.com
User-Agent: curl/8.x
Accept: */*
```

The response starts with a status line `HTTP/1.1 200 OK`, then headers such as `Content-Type` and `Content-Length`, then the body. Status codes are grouped: `2xx` success (`200 OK`, `204 No Content`), `3xx` redirect (`301`, `302`), `4xx` client error (`400`, `401`, `403`, `404`), `5xx` server error (`500`, `502`, `503`). TLS wraps this exchange for `https://` URLs.

## The curl flags that matter

| Flag | What it does |
|---|---|
| `-s` | silent: hide the progress meter |
| `-S` | with `-s`, still show error messages |
| `-o FILE` / `-O` | save body to FILE / to the remote file name |
| `-i` / `-I` | include response headers with body / HEAD request (headers only) |
| `-w FORMAT` | print information such as `%{http_code}`, `%{size_download}`, `%{time_total}` |
| `-f, --fail` | exit non-zero on HTTP 4xx/5xx responses |
| `-X METHOD` | use a method such as POST or PUT |
| `-H 'Name: value'` | add a request header |
| `-d DATA` | send a request body (implies POST) |
| `--connect-timeout N` | give up connecting after N seconds |
| `-L` | follow redirects |
| `-k` | skip TLS verification (avoid in production) |

`curl` works on any URL scheme it supports, including local `file://` URLs, which makes it easy to test flags without a network:

```transcript
$ printf 'hello from curl\n' > page.txt
$ curl -s "file://$PWD/page.txt"
hello from curl
$ curl -s -o saved.txt -w '%{size_download}\n' "file://$PWD/page.txt"
16
$ cat saved.txt
hello from curl
```

For real HTTP endpoints, a standard probe loop is:

```text
$ curl -sS -o /dev/null -w '%{http_code}\n' --connect-timeout 5 https://web1.example.com/health
200
```

`-o /dev/null` throws the body away, `-w` prints only the status code and `--connect-timeout` keeps a dead host from hanging a script. In a script, `curl -fsS URL` combines failure detection (`-f`), quiet progress (`-s`) and visible error messages (`-S`), and its exit status can be tested with `if` or `set -e`.

:::exam "Exam tip — know the difference between -i, -I and -f"
`-i` includes headers with the normal GET response; `-I` sends a HEAD request and fetches headers only; `-f` does not print errors, it changes curl's **exit status** to non-zero for HTTP errors. "I want to check whether a URL returns 200 in a script" → `curl -fsS -o /dev/null -w '%{http_code}\n' URL` or `curl -f ...` and check `$?`.
:::

:::checkpoint "Check yourself"
1. Which curl flag silences the progress meter while still printing errors?
2. What is the difference between `curl -o page.html URL` and `curl -O URL`?
3. What does `curl -fsS -o /dev/null URL` do on an HTTP 404?
4. Which flag adds a custom request header like `Accept: application/json`?
:::
