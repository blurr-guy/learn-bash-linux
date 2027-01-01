#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: crlf-scan.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then printf 'crlf-scan.sh: cannot read: %s\n' "$file" >&2; exit 1; fi
crlf=0
lf=0
while true; do
  if IFS= read -r line; then
    if [[ $line == *$'\r' ]]; then crlf=$((crlf + 1)); else lf=$((lf + 1)); fi
  else
    if [ -n "$line" ]; then lf=$((lf + 1)); fi
    break
  fi
done < "$file"
printf 'crlf=%d\nlf=%d\ntotal=%d\n' "$crlf" "$lf" "$((crlf + lf))"
