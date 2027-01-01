#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ] || [ -z "$1" ] || [ -z "$2" ]; then echo "usage: retry-fetch.sh SOURCE DEST MAX" >&2; exit 2; fi
source_arg=$1
dest=$2
max_raw=$3
if [[ ! $max_raw =~ ^[0-9]+$ ]]; then echo "usage: retry-fetch.sh SOURCE DEST MAX" >&2; exit 2; fi
max=$((10#$max_raw))
if [ "$max" -lt 1 ] || [ "$max" -gt 5 ]; then echo "usage: retry-fetch.sh SOURCE DEST MAX" >&2; exit 2; fi
dir=$(dirname -- "$dest")
if [ ! -d "$dir" ] || [ -d "$dest" ]; then printf 'retry-fetch.sh: cannot write: %s\n' "$dest" >&2; exit 1; fi
case $source_arg in
  *://*) url=$source_arg ;;
  *) url="file://$PWD/$source_arg" ;;
esac
tmp=$(mktemp "$dir/.retry.XXXXXX")
trap 'rm -f -- "$tmp"' EXIT
for ((i = 1; i <= max; i++)); do
  if curl -fsS --connect-timeout 3 --max-time 5 -o "$tmp" "$url" 2>/dev/null && jq empty "$tmp" >/dev/null 2>&1; then
    bytes=$(wc -c < "$tmp" | tr -d ' ')
    mv -f -- "$tmp" "$dest"
    printf 'attempts=%d bytes=%d\n' "$i" "$bytes"
    exit 0
  fi
  printf 'attempt=%d failed\n' "$i" >&2
done
printf 'retry-fetch.sh: failed after %d attempts: %s\n' "$max" "$source_arg" >&2
exit 1
