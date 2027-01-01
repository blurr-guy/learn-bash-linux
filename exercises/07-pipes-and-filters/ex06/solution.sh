#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: sum-by-group.sh FILE" >&2
  exit 2
fi
if [ ! -f "$1" ] || [ ! -r "$1" ]; then
  printf 'sum-by-group.sh: cannot read: %s\n' "$1" >&2
  exit 1
fi
export LC_ALL=C
awk -F, '
  NR == 1 && $1 == "dept" { next }
  /^[[:space:]]*$/ { next }
  {
    sub(/\r$/, "", $2)
    if (NF < 2 || $1 == "" || $2 !~ /^[0-9]+$/) {
      printf "sum-by-group.sh: bad amount on line %d: %s\n", NR, $2 > "/dev/stderr"
      bad = 1
      next
    }
    sum[$1] += $2
  }
  END {
    if (bad) exit 1
    for (d in sum) printf "%s %d\n", d, sum[d]
  }
' "$1" | sort -k2,2nr -k1,1
