#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: failed-summary.sh LOG" >&2; exit 2; fi
log=$1
if [ ! -f "$log" ] || [ ! -r "$log" ]; then printf 'failed-summary.sh: cannot read: %s\n' "$log" >&2; exit 1; fi
awk '
{
  sub(/\r$/, "")
  if ($0 ~ /Failed password for/) {
    for (i = 1; i <= NF; i++) {
      if ($i == "from") {
        ip = $(i + 1)
        c[ip]++
        total++
        break
      }
    }
  }
}
END {
  printf "total_failed=%d\n", total + 0
  m = 0
  for (ip in c) keys[++m] = ip
  for (i = 2; i <= m; i++) {
    k = keys[i]; j = i - 1
    while (j > 0 && (c[keys[j]] < c[k] || (c[keys[j]] == c[k] && keys[j] > k))) {
      keys[j + 1] = keys[j]; j--
    }
    keys[j + 1] = k
  }
  for (i = 1; i <= m; i++) printf "ip=%s count=%d\n", keys[i], c[keys[i]]
}' "$log"
