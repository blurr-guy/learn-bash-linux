#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: trace-sum.sh N" >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then echo "usage: trace-sum.sh N" >&2; exit 2; fi
if [ $((10#$1)) -lt 1 ] || [ $((10#$1)) -gt 20 ]; then echo "usage: trace-sum.sh N" >&2; exit 2; fi
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
exec 9>"$tmp"
BASH_XTRACEFD=9
PS4='trace> '
set -x
n=$((10#$1))
sum=0
for ((i = 1; i <= n; i++)); do sum=$((sum + i)); done
set +x
unset BASH_XTRACEFD
exec 9>&-
cat "$tmp" >&2
lines=$(wc -l < "$tmp" | tr -d ' ')
printf 'sum=%d\ntrace=%d\n' "$sum" "$lines"
