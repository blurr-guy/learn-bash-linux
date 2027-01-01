#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: auth-alerts.sh LOG THRESHOLD" >&2; exit 2; fi
log=$1
raw=$2
if [[ ! $raw =~ ^[0-9]+$ ]]; then echo "usage: auth-alerts.sh LOG THRESHOLD" >&2; exit 2; fi
threshold=$((10#$raw))
if [ "$threshold" -lt 1 ] || [ "$threshold" -gt 999 ]; then echo "usage: auth-alerts.sh LOG THRESHOLD" >&2; exit 2; fi
if [ ! -f "$log" ] || [ ! -r "$log" ]; then printf 'auth-alerts.sh: cannot read: %s\n' "$log" >&2; exit 1; fi
awk -v threshold="$threshold" '
{
  sub(/\r$/, "")
  if ($0 ~ /Failed password for/) {
    for (i = 1; i <= NF; i++) {
      if ($i == "from") { fail[$(i + 1)]++; break }
    }
  } else if ($0 ~ /Accepted password for/) {
    for (i = 1; i <= NF; i++) {
      if ($i == "from") { acc[$(i + 1)]++; break }
    }
  }
}
END {
  m = 0
  for (ip in fail) if (fail[ip] >= threshold) keys[++m] = ip
  for (i = 2; i <= m; i++) {
    k = keys[i]; j = i - 1
    while (j > 0 && (fail[keys[j]] < fail[k] || (fail[keys[j]] == fail[k] && keys[j] > k))) {
      keys[j + 1] = keys[j]; j--
    }
    keys[j + 1] = k
  }
  for (i = 1; i <= m; i++) {
    ip = keys[i]
    printf "suspicious %s failed=%d accepted=%d\n", ip, fail[ip], acc[ip] + 0
  }
  printf "flagged=%d\n", m
}' "$log"
