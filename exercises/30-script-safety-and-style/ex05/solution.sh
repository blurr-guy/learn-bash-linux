#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: validate-config.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'validate-config.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
declare -A seen=()
n=0
while IFS= read -r line || [ -n "$line" ]; do
  n=$((n + 1))
  if [ -z "$line" ] || [[ $line == \#* ]]; then continue; fi
  if [[ $line != *=* ]]; then
    printf 'validate-config.sh: bad line %d: %s\n' "$n" "$line" >&2
    exit 2
  fi
  key=${line%%=*}
  val=${line#*=}
  if ! [[ $key =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || ! [[ $val =~ ^[A-Za-z0-9_./:-]*$ ]]; then
    printf 'validate-config.sh: bad line %d: %s\n' "$n" "$line" >&2
    exit 2
  fi
  seen["$key"]=$val
done < "$file"
if [ "${#seen[@]}" -eq 0 ]; then echo "count=0"; exit 0; fi
for k in "${!seen[@]}"; do printf '%s=%s\n' "$k" "${seen[$k]}"; done | LC_ALL=C sort > "$tmp"
cat "$tmp"
count=$(wc -l < "$tmp" | tr -d ' ')
printf 'count=%d\n' "$count"
