:::why "Validate paths, stage copies, verify them and swap atomically with rollback in mind"

A safe backup or deploy script follows a fixed sequence: **validate inputs** (source exists, destination root is sane, label matches `^[A-Za-z0-9][A-Za-z0-9._-]*$` so it cannot traverse directories), **stage** work in a uniquely named directory under the destination (or a temp file beside the target), **copy** with `cp -p`/`cp -R` or `rsync`, **verify** the copy (`cmp -s` for files, `diff -r` for trees, checksums for archives), and only then **rename** the staged artefact into place with `mv`. If any step fails, the trap removes the staging directory and the live data is untouched.

```transcript
$ printf 'v1\n' > live.txt; cp -p -- live.txt live.txt.bak; printf 'v2\n' > live.txt; cat live.txt live.txt.bak
v2
v1
$ bash -c 'set -euo pipefail; d=$(mktemp -d); mkdir -p -- "$d/out"; printf "data\n" > "$d/out/file.txt"; cp -p -- "$d/out/file.txt" "$d/file.bak"; cmp -s "$d/file.bak" "$d/out/file.txt" && echo verified; rm -rf -- "$d"'
verified
$ date -u -d @0 +%Y%m%dT%H%M%SZ
19700101T000000Z
$ printf 'a\n' > f1; cp -- f1 f2; sha256sum f1 f2 | cut -d' ' -f1 | uniq | wc -l | tr -d ' '
1
```

Timestamps make labels unique when a fixed name would collide: `$(date -u +%Y%m%dT%H%M%SZ)`. Never overwrite an existing backup silently; report `already exists` and exit 1 so a rerun cannot destroy the previous copy. Prefer a `--dry-run` flag that prints planned actions to stdout without writing, and log progress to stderr when stdout is reserved for data. Keep a backup of a single file as `file.bak` created atomically from a same-directory temp; for directories, stage under the backup root with `mktemp -d "$root/.stage.XXXXXX"` and rename only after `diff -r` confirms an exact copy.
:::
