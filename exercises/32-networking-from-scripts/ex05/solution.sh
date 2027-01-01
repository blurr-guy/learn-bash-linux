#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: registry-report.sh SOURCE" >&2; exit 2; fi
source_arg=$1
case $source_arg in
  *://*) url=$source_arg ;;
  *) url="file://$PWD/$source_arg" ;;
esac
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
if ! curl -fsS --connect-timeout 3 --max-time 5 -o "$tmp" "$url" 2>/dev/null; then
  printf 'registry-report.sh: fetch failed: %s\n' "$source_arg" >&2
  exit 1
fi
if ! jq -e 'type == "array" and all(.[]; type == "object" and (.name | type == "string" and test("^[A-Za-z0-9_-]+$")) and (.owner | type == "string" and test("^[A-Za-z0-9_-]+$")) and (.port | type == "number" and . == floor and . >= 1 and . <= 65535) and (.healthy | type == "boolean")) and ((map(.name) | length) == (map(.name) | unique | length))' "$tmp" >/dev/null 2>&1; then
  printf 'registry-report.sh: invalid data: %s\n' "$source_arg" >&2
  exit 1
fi
total=$(jq 'length' "$tmp")
up=$(jq '[.[] | select(.healthy)] | length' "$tmp")
printf 'total=%d up=%d down=%d\n' "$total" "$up" "$((total - up))"
jq -r '.[] | [.owner, (.port | tostring), (if .healthy then "1" else "0" end)] | @tsv' "$tmp" \
  | LC_ALL=C sort -t $'\t' -k1,1 -k2,2n \
  | awk -F'\t' '
function emit() { printf "owner %s total=%d up=%d ports=%s\n", cur, n, u, ports }
$1 != cur {
  if (cur != "") emit()
  cur = $1; n = 0; u = 0; ports = ""
}
{
  n++
  if ($3 == "1") u++
  if (ports == "") ports = $2; else ports = ports "," $2
}
END { if (cur != "") emit() }'
