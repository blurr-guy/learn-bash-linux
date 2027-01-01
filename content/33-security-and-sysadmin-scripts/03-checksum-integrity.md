:::why "Generate, verify and reason about SHA-256 manifests without trusting file names"

`sha256sum FILE` prints a 64-hex-digit SHA-256 digest, two spaces and the file name. Capturing one line per file produces a manifest that `sha256sum -c MANIFEST` verifies: each line is `<64 hex>  <path>` (two spaces, or space-star for binary mode) and the checker prints `<path>: OK` or `<path>: FAILED` and exits non-zero if any file fails, is missing or the manifest is malformed. `--quiet` suppresses `OK` lines and prints only failures; `--status` prints nothing and communicates only through the exit status. Checksums detect accidental corruption and tampering of files you already trust the manifest for—they do not prove authenticity against an attacker who can rewrite both file and manifest. For that you need a signature delivered over a separate trusted channel.

```transcript
$ printf 'hello\n' | sha256sum
5891b5b522d5df086d0ff0b110fbd9d21bb4fc7163af34d08286a2e846f6be03  -
$ printf 'hello\n' > payload.txt; h=$(sha256sum payload.txt | cut -d' ' -f1); printf '%s  payload.txt\n' "$h" > manifest.sha; sha256sum -c --quiet manifest.sha; echo "verify=$?"
verify=0
$ sha256sum -c manifest.sha
payload.txt: OK
$ printf 'tampered\n' > payload.txt; sha256sum -c --quiet manifest.sha 2>/dev/null; echo "verify=$?"
payload.txt: FAILED
verify=1
$ printf 'different\n' > payload.txt; sha256sum -c manifest.sha 2>/dev/null | LC_ALL=C sort
payload.txt: FAILED
$ printf 'hello\n' > payload.txt; sha256sum -c --status manifest.sha; echo "status-mode=$?"
status-mode=0
```

In scripts, validate each manifest line before using it: exactly 64 hex digits, two spaces (or space-star), and a relative path with no `..` component, no leading slash and no newline. Avoid blindly executing verification on an arbitrary directory path that could start with `-`; pass `--` where supported and `cd` into a validated directory or prefix paths explicitly. Recompute hashes with `sha256sum -- "$file"` and compare digests as strings. When a file fails, report `mismatch` for a changed file and `missing` for an unreadable/absent one rather than hiding both behind one error. Manifests themselves should be sorted and stored read-only or offline; regenerate them only after reviewing changes.
:::
