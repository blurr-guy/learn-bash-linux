:::why "Use awk on whitespace fields and streaming tools, not Bash loops"

Log files are regular text: a typical access line has ten whitespace-separated fields — client IP (`$1`), timestamp parts (`$4`, `$5`), quoted request (`$6`–`$8`), status (`$9`) and response bytes (`$10`). `awk` tokenises each line with almost no overhead, so counting statuses, bytes or per-IP requests is a few lines of awk even for very large files. Save Bash `while read` loops for small control tasks; per-line Bash arithmetic and command forks are orders of magnitude slower on millions of lines.

```transcript
$ printf '192.0.2.10 - - [10/Oct/2026:10:00:01 +0000] "GET /index.html HTTP/1.1" 200 512\n203.0.113.5 - - [10/Oct/2026:10:00:02 +0000] "POST /login HTTP/1.1" 401 64\n192.0.2.10 - - [10/Oct/2026:10:00:03 +0000] "GET /about HTTP/1.1" 200 128\n' > access.log; awk '{ n[$9]++ } END { for (s in n) printf "status=%s count=%d\n", s, n[s] }' access.log | LC_ALL=C sort
status=200 count=2
status=401 count=1
$ awk '{ c[$1]++ } END { for (ip in c) printf "%d %s\n", c[ip], ip }' access.log | LC_ALL=C sort -k1,1nr -k2,2
2 192.0.2.10
1 203.0.113.5
$ awk '{ gsub(/"/, "", $6); gsub(/"/, "", $8); printf "%s %s %s -> %s\n", $1, $6, $7, $9 }' access.log
192.0.2.10 GET /index.html -> 200
203.0.113.5 POST /login -> 401
192.0.2.10 GET /about -> 200
$ awk '{ bytes += $10; n++ } END { printf "requests=%d bytes=%d avg=%.1f\n", n, bytes, bytes / n }' access.log
requests=3 bytes=704 avg=234.7
```

Associative arrays are unordered, so pipe awk's output through `sort` or sort keys inside awk when output must be deterministic; set `LC_ALL=C` for byte-order ties. Strip `\r` from CRLF logs before parsing (`sub(/\r$/, "")`). Guard numeric fields (`$10 == "-"` counts as zero) and treat log text as untrusted data — never `eval` a field. For multi-GB logs, keep everything in one streaming pipeline (`awk ... | sort -k1,1nr | head`) instead of storing lines in shell variables.
:::
