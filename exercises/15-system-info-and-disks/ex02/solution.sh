#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: disk-alert.sh THRESHOLD" >&2; exit 2; fi
case "$1" in ''|*[!0-9]*) echo "usage: disk-alert.sh THRESHOLD" >&2; exit 2 ;; esac
t=$((10#$1))
if [ "$t" -gt 100 ]; then echo "usage: disk-alert.sh THRESHOLD" >&2; exit 2; fi
awk -v t="$t" 'NR == 1 { next } NF >= 6 { cap = $5; gsub(/%/, "", cap); checked++; if (cap + 0 >= t) { print "ALERT", $6, $5; alerts++ } } END { printf "checked=%d alerts=%d\n", checked + 0, alerts + 0 }'
