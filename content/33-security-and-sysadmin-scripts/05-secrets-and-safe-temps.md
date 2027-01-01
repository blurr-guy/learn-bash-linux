:::why "Keep secrets out of argv and logs; restrict temp files with umask and mktemp"

Command-line arguments are visible to other processes of the same user through `ps` and often end up in shell history and audit logs, so passwords and tokens must never be passed as arguments. Read secrets from a file with restrictive permissions, an environment variable you control carefully, or standard input. Set `umask 077` before creating sensitive files or use `mktemp`, which creates files mode 0600 and directories 0700; always clean them in an `EXIT` trap and never put them in a world-readable shared location with a predictable name. When logging, redact secret values and strip control characters so hostile input cannot forge log entries.

```transcript
$ umask 077; tmp=$(mktemp); printf 'token-123\n' > "$tmp"; stat -c '%a' "$tmp"; rm -f -- "$tmp"
600
$ printf 'super-secret\n' | bash -c 'IFS= read -r token; printf "token_len=%d\n" "${#token}"; unset token'
token_len=12
$ val=$'line1\nline2'; printf '%s' "$val" | tr '\n\r' '  '; echo
line1 line2
$ msg='user=ada result=ok'; printf '%s\n' "$msg" | sed -E 's/(password|token)=[^ ]+/\1=[REDACTED]/g'
user=ada result=ok
$ umask 077; d=$(mktemp -d); printf 'x\n' > "$d/state"; stat -c '%a' "$d" "$d/state"; rm -rf -- "$d"
700
600
```

Using `IFS= read -r` from a pipe or redirected file keeps the secret out of the process argument list; `-r` preserves backslashes and `IFS=` preserves leading/trailing spaces. Do not put real secrets in environment variables exported to untrusted child processes, and unset them as soon as possible. For redaction, prefer explicit key matching and never log whole request dumps by default. When generating a report, keep stdout for clean findings and stderr for diagnostics, and make sure error messages do not echo tokens or full config values. Cleanup traps should guard variables (`rm -rf -- "${dir:?}"`) so an empty variable cannot expand into a destructive path.
:::
