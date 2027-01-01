:::why "Extract failed logins and top source addresses with awk, treating lines as data"

Authentication logs such as `/var/log/auth.log` or `/var/log/secure` record SSH attempts in semi-structured lines. A typical failure line is `Oct 10 10:00:01 host sshd[123]: Failed password for invalid user admin from 203.0.113.5 port 51234 ssh2`; an accepted line is the same shape with `Accepted password for ada from 192.0.2.10 port 40000 ssh2`. The fields are whitespace-separated, and the client address is the token immediately after `from`. Count in one `awk` pass with associative arrays: match `Failed password for` / `Accepted password for`, scan for the `from` field, and increment counters. Strip a trailing carriage return first so CRLF copies of logs still parse.

```transcript
$ printf 'Oct 10 10:00:01 web sshd[100]: Failed password for invalid user admin from 203.0.113.5 port 51234 ssh2\nOct 10 10:00:02 web sshd[101]: Accepted password for ada from 192.0.2.10 port 40000 ssh2\nOct 10 10:00:03 web sshd[102]: Failed password for root from 203.0.113.5 port 51235 ssh2\n' > auth.log; awk '/Failed password for/ { for (i = 1; i <= NF; i++) if ($i == "from") f[$(i + 1)]++ } END { for (ip in f) printf "ip=%s failed=%d\n", ip, f[ip] }' auth.log | LC_ALL=C sort
ip=203.0.113.5 failed=2
$ awk '/Accepted password for/ { for (i = 1; i <= NF; i++) if ($i == "from") a[$(i + 1)]++ } END { n = 0; for (ip in a) n++; printf "accepted_ips=%d\n", n }' auth.log
accepted_ips=1
$ grep -c 'Failed password for' auth.log
2
$ printf 'Oct 10 10:00:04 web sshd[103]: Failed password for bob from 198.51.100.9 port 4000 ssh2\r\n' > crlf.log; awk '{ sub(/\r$/, ""); if (/Failed password for/) { for (i = 1; i <= NF; i++) if ($i == "from") f[$(i + 1)]++ } } END { for (ip in f) printf "%s %d\n", ip, f[ip] }' crlf.log | LC_ALL=C sort
198.51.100.9 1
$ awk '/Failed password for/ { for (i = 1; i <= NF; i++) if ($i == "invalid" && $(i + 1) == "user") n++ } END { print "invalid_user_lines=" n + 0 }' auth.log
invalid_user_lines=1
```

Do not feed log text to the shell, `eval` or `grep` patterns built from log lines. Never use `sort | uniq -c` on an entire line when you only need an address—extract the field with awk first. Associative array iteration order is arbitrary, so pipe awk output through `LC_ALL=C sort` or sort keys inside awk for deterministic reports. For correlation, count failures per IP and compare with accepted logins or a threshold; always bound and compress reports (`top N`) rather than dumping millions of raw lines. If logs may be rotated or huge, stream the file once with `gzip -dc` for `.gz` inputs inside the same pipeline.
:::
