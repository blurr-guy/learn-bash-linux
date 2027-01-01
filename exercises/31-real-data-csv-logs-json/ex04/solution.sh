#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: json-report.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'json-report.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
if ! jq -e 'type == "array"' "$file" >/dev/null 2>&1; then printf 'json-report.sh: invalid data: %s\n' "$file" >&2; exit 1; fi
jq -r '.[] | [.name, (.port | tostring), (if .healthy then "up" else "down" end), (.latency_ms | tostring)] | @tsv' "$file" \
  | LC_ALL=C sort -t $'\t' -k1,1 \
  | awk -F'\t' '
NF >= 4 {
  printf "service=%s port=%s state=%s latency=%s\n", $1, $2, $3, $4
  if ($3 == "up") up++; else down++
  sum += $4
  n++
}
END {
  printf "up=%d down=%d\n", up, down
  if (n > 0) printf "avg_latency=%.2f\n", sum / n
  else printf "avg_latency=0.00\n"
}'
