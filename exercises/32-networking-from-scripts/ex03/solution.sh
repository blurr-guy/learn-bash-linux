#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: api-summary.sh SOURCE" >&2; exit 2; fi
source_arg=$1
case $source_arg in
  *://*) url=$source_arg ;;
  *) url="file://$PWD/$source_arg" ;;
esac
tmp=$(mktemp)
trap 'rm -f -- "$tmp"' EXIT
if ! curl -fsS --connect-timeout 3 --max-time 5 -o "$tmp" "$url" 2>/dev/null; then
  printf 'api-summary.sh: fetch failed: %s\n' "$source_arg" >&2
  exit 1
fi
if ! jq -e 'type == "array" and all(.[]; type == "object" and (.name | type == "string" and test("^[A-Za-z0-9_-]+$")) and (.port | type == "number" and . == floor and . >= 1 and . <= 65535) and (.healthy | type == "boolean"))' "$tmp" >/dev/null 2>&1; then
  printf 'api-summary.sh: invalid data: %s\n' "$source_arg" >&2
  exit 1
fi
jq -r 'sort_by(.name)[] | "service=\(.name) port=\(.port) state=\(if .healthy then "up" else "down" end) endpoint=http://127.0.0.1:\(.port)/health"' "$tmp" \
  | awk '{ print } /state=up/ { up++; next } { down++ } END { printf "total=%d up=%d down=%d\n", up + down, up, down }'
