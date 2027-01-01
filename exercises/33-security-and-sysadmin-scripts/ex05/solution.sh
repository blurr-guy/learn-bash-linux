#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: perm-audit.sh DIR" >&2; exit 2; fi
dir=$1
if [ ! -d "$dir" ]; then printf 'perm-audit.sh: not a directory: %s\n' "$dir" >&2; exit 1; fi
files=0
findings=0
while IFS= read -r -d '' f; do
  files=$((files + 1))
  mode=$(stat -c '%a' -- "$f")
  if (( (0$mode & 0002) != 0 )); then
    printf 'world-writable %s %s\n' "$mode" "$f"
    findings=$((findings + 1))
  fi
  if (( (0$mode & 04000) != 0 )); then
    printf 'setuid %s %s\n' "$mode" "$f"
    findings=$((findings + 1))
  fi
  if (( (0$mode & 02000) != 0 )); then
    printf 'setgid %s %s\n' "$mode" "$f"
    findings=$((findings + 1))
  fi
done < <(find "$dir" -type f -print0 | LC_ALL=C sort -z)
printf 'files=%d findings=%d\n' "$files" "$findings"
