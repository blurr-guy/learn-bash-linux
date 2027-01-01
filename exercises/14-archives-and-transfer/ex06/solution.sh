#!/usr/bin/env bash
# Exercise 06 — Safe archive extractor (reference solution)
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: answer.sh ARCHIVE DEST" >&2
  exit 2
fi

archive="$1"
dest="$2"

if ! members="$(tar -tf "$archive" 2>/dev/null)"; then
  echo "ERROR: cannot list archive" >&2
  exit 3
fi

while IFS= read -r member; do
  [ -n "$member" ] || continue
  if [[ "$member" == /* || "/$member/" == *"/../"* ]]; then
    printf 'REFUSED: unsafe member: %s\n' "$member"
    exit 1
  fi
done <<< "$members"

mkdir -p "$dest"
tar -xf "$archive" -C "$dest"
count="$(find "$dest" -type f | wc -l | tr -d ' ')"
printf 'EXTRACTED: %s\n' "$count"
