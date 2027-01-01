#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: syntax-scan.sh DIR" >&2; exit 2; fi
dir=$1
if [ ! -d "$dir" ]; then printf 'syntax-scan.sh: not a directory: %s\n' "$dir" >&2; exit 1; fi
ok=0
bad=0
while IFS= read -r -d '' f; do
  if bash -n "$f" 2>/dev/null; then
    printf 'ok %s\n' "$f"
    ok=$((ok + 1))
  else
    printf 'fail %s\n' "$f"
    bad=$((bad + 1))
  fi
done < <(find "$dir" -type f -name '*.sh' -print0 | LC_ALL=C sort -z)
printf 'ok=%d fail=%d\n' "$ok" "$bad"
[ "$bad" -eq 0 ]
