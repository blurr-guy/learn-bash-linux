#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: csv-stats.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'csv-stats.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
awk -F, '
NR == 1 { next }
{
  sub(/\r$/, "", $2)
  sum += $2
  if ($2 > max) max = $2
  n++
}
END {
  if (n == 0) { printf "rows=0\ntotal=0\nmax=0\navg=0.00\n"; exit 0 }
  printf "rows=%d\ntotal=%d\nmax=%d\navg=%.2f\n", n, sum, max, sum / n
}' "$file"
