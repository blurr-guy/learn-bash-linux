:::why "Avoid eval, grep patterns from data, automatic chmod and leaked temp files"

Review these habits before writing security or sysadmin automation.

## Common mistakes

:::mistake "Passing hostile values through eval or unquoted expansions"
`eval "grep $pattern $file"` or `for f in $(cat list)` lets spaces, globs and `;` change the command. Use arrays, quote everything and validate allow-list shapes.
:::

:::mistake "Trusting checksum results without checking format or exit status"
A failed `sha256sum -c` prints `FAILED` and exits non-zero; `--quiet` hides success, `--status` hides everything. Validate manifest lines and handle missing versus mismatched files explicitly.
:::

:::mistake "Following symlinks or scanning virtual filesystems in audits"
`find -L` can leave the target tree or loop forever, and scanning `/proc` or `/sys` produces noise and errors. Use `-xdev`, `-type f` and `-print0`.
:::

:::mistake "Auto-remediating permissions or leaving secret temps behind"
A script that silently runs `chmod -R` or leaves `/tmp/token.$$` world-readable can cause outages or leaks. Report findings, use `umask 077`/`mktemp`, and clean up in an `EXIT` trap.
:::

## Cheat sheet

| Task | Safe idiom |
|---|---|
| Quote and end options | `grep -F -e "$pat" -- "$file"` |
| Build command safely | `cmd=(printf '%s\n' "$v"); "${cmd[@]}"` |
| Literal pattern | `grep -F -e "$pat"` |
| Count failed logins by IP | `awk '/Failed password for/ { for (i=1;i<=NF;i++) if ($i=="from") f[$(i+1)]++ } END { ... }'` |
| Strip log CR | `awk '{ sub(/\r$/, "") }'` |
| Check a file hash | `sha256sum -- "$file"` |
| Verify manifest quietly | `sha256sum -c --quiet manifest.sha` |
| Verify manifest status only | `sha256sum -c --status manifest.sha` |
| World-writable regular files | `find "$dir" -type f -perm -0002 -print0` |
| Setuid/setgid files | `find "$dir" -type f -perm /6000 -print0` |
| Parse NUL-separated paths | `while IFS= read -r -d '' f; do ...; done < <(find ... -print0 \| LC_ALL=C sort -z)` |
| Private temp file/dir | `umask 077; tmp=$(mktemp)` / `d=$(mktemp -d)` |
| Read secret without argv | `IFS= read -r secret < "$secret_file"` |
| Strip control chars for logs | `tr -d '\000-\037'` |

## Checkpoint answers

1. `eval` re-parses data as shell syntax; use quoted expansions, argument arrays and allow-list validation instead.
2. `grep -F -e "$pat" -- "$file"` treats the pattern as a literal string and marks it as an option argument and ends options before the file.
3. Iterate tokens in awk until `from`, then count the next field; do not grep whole lines or trust fixed column numbers across `invalid user` variants.
4. `sha256sum -c --quiet manifest` prints only failures and exits non-zero on any mismatch, missing file or malformed manifest; `--status` silences all output and uses only the exit status.
5. Checksums detect corruption or tampering relative to a trusted manifest, but an attacker who can modify both file and manifest defeats them; use a separately delivered signature for authenticity.
6. `find "$dir" -type f -perm -0002 -print0` plus NUL-safe sorting/reading avoids following symlinks and breaks on spaces/newlines.
7. `(0$mode & 04000) != 0` tests setuid, `(0$mode & 02000) != 0` setgid and `(0$mode & 0002) != 0` world-write; leading zeros make the constants and mode octal.
8. Secrets in argv are visible in process listings and logs; pass them through a pipe, a restricted file or a file descriptor, and use `umask 077`/`mktemp` for temporary storage.

:::
