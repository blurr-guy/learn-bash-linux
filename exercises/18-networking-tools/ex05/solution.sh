#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: unexpected-ports.sh SSFILE ALLOWED" >&2
  exit 2
fi
ss_file="$1"
allowed_file="$2"
for f in "$ss_file" "$allowed_file"; do
  if [ ! -f "$f" ]; then
    printf 'unexpected-ports.sh: not a file: %s\n' "$f" >&2
    exit 1
  fi
done
declare -A allowed=()
while IFS= read -r line || [ -n "$line" ]; do
  line="${line%%#*}"
  read -r -a parts <<< "$line" || true
  if [ "${#parts[@]}" -ge 1 ]; then
    allowed["${parts[0]}"]=1
  fi
done < "$allowed_file"
total=0
unexpected=0
first=1
while IFS= read -r line || [ -n "$line" ]; do
  if [ "$first" -eq 1 ]; then
    first=0
    continue
  fi
  read -r -a f <<< "$line" || true
  [ "${#f[@]}" -ge 3 ] || continue
  [ "${f[1]}" = "LISTEN" ] || continue
  port="${f[2]##*:}"
  total=$((total + 1))
  if [ -z "${allowed[$port]+x}" ]; then
    printf 'unexpected %s %s\n' "$port" "${f[0]}"
    unexpected=$((unexpected + 1))
  fi
done < "$ss_file"
printf 'listeners=%d unexpected=%d\n' "$total" "$unexpected"
