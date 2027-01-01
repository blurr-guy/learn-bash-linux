#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: list-files.sh DIR" >&2
  exit 2
fi
if [ ! -d "$1" ]; then
  printf 'list-files.sh: not a directory: %s\n' "$1" >&2
  exit 1
fi
while IFS= read -r -d '' f; do
  printf '%s\n' "$f"
done < <(find "$1" -type f -print0 | LC_ALL=C sort -z)
