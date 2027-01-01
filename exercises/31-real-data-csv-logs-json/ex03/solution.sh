#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: log-summary.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'log-summary.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
awk '
{
  sub(/\r$/, "")
  n++
  status[$9]++
  ip[$1]++
  if (best == 0 || ip[$1] > best || (ip[$1] == best && $1 < top)) { top = $1; best = ip[$1] }
}
END {
  printf "requests=%d\n", n
  m = 0
  for (s in status) keys[++m] = s
  for (i = 2; i <= m; i++) {
    k = keys[i]; j = i - 1
    while (j > 0 && (keys[j] + 0) > (k + 0)) { keys[j + 1] = keys[j]; j-- }
    keys[j + 1] = k
  }
  for (i = 1; i <= m; i++) printf "status=%s count=%d\n", keys[i], status[keys[i]]
  if (n > 0) printf "top=%s %d\n", top, best
}' "$file"
