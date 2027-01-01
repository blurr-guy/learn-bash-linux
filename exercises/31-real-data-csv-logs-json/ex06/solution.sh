#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: access-report.sh LOG TOPN" >&2; exit 2; fi
log=$1
top_raw=$2
if ! [[ $top_raw =~ ^[0-9]+$ ]]; then echo "usage: access-report.sh LOG TOPN" >&2; exit 2; fi
topn=$((10#$top_raw))
if [ "$topn" -lt 1 ] || [ "$topn" -gt 10 ]; then echo "usage: access-report.sh LOG TOPN" >&2; exit 2; fi
if [ ! -f "$log" ] || [ ! -r "$log" ]; then printf 'access-report.sh: cannot read: %s\n' "$log" >&2; exit 1; fi
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
rc=0
awk -v topn="$topn" '
function fail(n) {
  printf "access-report.sh: bad log line %d\n", n > "/dev/stderr"
  bad = 1
  exit 2
}
{
  sub(/\r$/, "")
  if ($0 == "") next
  if (NF < 10) fail(NR)
  if ($7 !~ /^\//) fail(NR)
  if ($9 !~ /^[0-9][0-9][0-9]$/) fail(NR)
  if ($10 == "-") b = 0
  else if ($10 ~ /^[0-9]+$/) b = $10 + 0
  else fail(NR)
  req++
  total += b
  st[$9]++
  path = $7
  ph[path]++
  pb[path] += b
}
END {
  if (bad) exit 2
  printf "requests=%d\nbytes=%d\n", req, total
  m = 0
  for (p in ph) keys[++m] = p
  for (i = 2; i <= m; i++) {
    k = keys[i]; j = i - 1
    while (j > 0 && (ph[keys[j]] < ph[k] || (ph[keys[j]] == ph[k] && keys[j] > k))) {
      keys[j + 1] = keys[j]; j--
    }
    keys[j + 1] = k
  }
  limit = (topn < m ? topn : m)
  for (i = 1; i <= limit; i++) {
    p = keys[i]
    printf "path %s hits=%d bytes=%d\n", p, ph[p], pb[p]
  }
  s = 0
  for (code in st) skeys[++s] = code
  for (i = 2; i <= s; i++) {
    k = skeys[i]; j = i - 1
    while (j > 0 && (skeys[j] + 0) > (k + 0)) { skeys[j + 1] = skeys[j]; j-- }
    skeys[j + 1] = k
  }
  for (i = 1; i <= s; i++) printf "status %s count=%d\n", skeys[i], st[skeys[i]]
}' "$log" > "$tmp" || rc=$?
if [ "$rc" -ne 0 ]; then exit "$rc"; fi
cat "$tmp"
