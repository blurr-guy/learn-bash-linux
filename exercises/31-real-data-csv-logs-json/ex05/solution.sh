#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: iso-range.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'iso-range.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
ts=()
n=0
while IFS= read -r raw || [ -n "$raw" ]; do
  line=${raw%$'\r'}
  n=$((n + 1))
  if ! [[ $line =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]] || ! date -u -d "$line" +%s >/dev/null 2>&1; then
    printf 'iso-range.sh: bad timestamp on line %d: %s\n' "$n" "$line" >&2
    exit 2
  fi
  ts+=("$line")
done < "$file"
if [ "${#ts[@]}" -eq 0 ]; then
  printf 'count=0\nearliest=-\nlatest=-\nspan=0\n'
  exit 0
fi
sorted=$(printf '%s\n' "${ts[@]}" | LC_ALL=C sort)
earliest=$(printf '%s\n' "$sorted" | head -n 1)
latest=$(printf '%s\n' "$sorted" | tail -n 1)
e=$(date -u -d "$earliest" +%s)
l=$(date -u -d "$latest" +%s)
printf 'count=%d\nearliest=%s\nlatest=%s\nspan=%d\n' "${#ts[@]}" "$earliest" "$latest" "$((l - e))"
