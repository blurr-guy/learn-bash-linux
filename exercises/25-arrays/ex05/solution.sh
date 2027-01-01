#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: word-freq.sh FILE" >&2; exit 2; fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then printf 'word-freq.sh: cannot read: %s\n' "$1" >&2; exit 1; fi
declare -A freq=()
set -f
while IFS= read -r line || [ -n "$line" ]; do
  line=${line,,}
  for w in $line; do
    freq[$w]=$(( ${freq[$w]:-0} + 1 ))
  done
done < "$1"
if [ "${#freq[@]}" -eq 0 ]; then echo "total=0"; exit 0; fi
for w in "${!freq[@]}"; do printf '%s %d\n' "$w" "${freq[$w]}"; done | LC_ALL=C sort -k2,2nr -k1,1 > counts.tmp
cat counts.tmp
printf 'total=%d\n' "$(wc -l < counts.tmp | tr -d ' ')"
rm -f counts.tmp
