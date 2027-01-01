#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: c-check.sh DIR" >&2; exit 2; fi
dir=$1
if [ ! -d "$dir" ]; then
  printf 'c-check.sh: not a directory: %s\n' "$dir" >&2
  exit 1
fi
ok=0
fail=0
while IFS= read -r file; do
  if gcc -std=c11 -Wall -Wextra -Werror -fsyntax-only "$file" 2>/dev/null; then
    printf 'ok %s\n' "$file"
    ok=$((ok + 1))
  else
    printf 'fail %s\n' "$file"
    fail=$((fail + 1))
  fi
done < <(find "$dir" -type f -name '*.c' -print | LC_ALL=C sort)
printf 'ok=%d fail=%d\n' "$ok" "$fail"
[ "$fail" -eq 0 ]
