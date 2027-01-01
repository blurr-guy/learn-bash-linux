:::why "Treat host and port arguments as untrusted strings: allow-list shapes and check numeric ranges"

Scripts that accept host names, IP addresses, ports or URLs must validate them before building requests or looping over endpoints. Prefer an allow-list regex over a deny-list: hostnames use letters, digits, dots and hyphens, begin and end with an alphanumeric character, and contain no whitespace, `@`, `/`, `:` or shell metacharacters; ports are plain decimal integers that convert to a value from 1 through 65535. Bash arithmetic on a string with a leading zero treats it as octal, so strip the base with `$((10#$port))` after checking `^[0-9]+$`. Build URLs with `printf`, never `eval`.

```transcript
$ for p in 80 08080 0 65536 abc; do if [[ $p =~ ^[0-9]{1,5}$ ]] && (( 10#$p >= 1 && 10#$p <= 65535 )); then printf 'port=%d ok\n' "$((10#$p))"; else printf 'port=%s bad\n' "$p"; fi; done
port=80 ok
port=8080 ok
port=0 bad
port=65536 bad
port=abc bad
$ for h in api.example.com 192.0.2.10 'bad host' 'http://x' '-evil.com'; do if [[ $h =~ ^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$ ]] && [[ $h != *..* ]]; then printf 'host=%s ok\n' "$h"; else printf 'host=%s bad\n' "$h"; fi; done
host=api.example.com ok
host=192.0.2.10 ok
host=bad host bad
host=http://x bad
host=-evil.com bad
$ host=192.0.2.10; port=8080; name=health; printf 'http://%s:%d/%s\n' "$host" "$((10#$port))" "$name"
http://192.0.2.10:8080/health
$ bash -c 'case http://192.0.2.5/x in http://*|https://*) echo scheme-ok;; *) echo scheme-bad;; esac; case ftp://192.0.2.5/x in http://*|https://*) echo scheme-ok;; *) echo scheme-bad;; esac'
scheme-ok
scheme-bad
```

Whitelisting schemes with a `case` prevents `file://`, `gopher://` or unexpected protocols from being passed to curl when only HTTP(S) is intended. For IPv4, check four dot-separated octets each 0–255; for hostnames, also reject labels longer than 63 characters if you want DNS correctness. Validate every argument and every line of an input list before issuing requests or printing success, and report the first invalid line with its line number. Never interpolate an unvalidated value into `eval`, `sh -c`, or a pipeline that treats it as an option—use `--` and argument arrays.
:::
