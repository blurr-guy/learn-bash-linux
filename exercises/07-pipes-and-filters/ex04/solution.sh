#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "usage: top-words.sh N [FILE]" >&2
  exit 2
fi
n="$1"
case "$n" in
  ''|*[!0-9]*|0) echo "usage: top-words.sh N [FILE]" >&2; exit 2 ;;
esac
if [ "$#" -eq 2 ] && [ "$2" != "-" ]; then
  if [ ! -f "$2" ] || [ ! -r "$2" ]; then
    printf 'top-words.sh: cannot read: %s\n' "$2" >&2
    exit 1
  fi
fi
{
  if [ "$#" -eq 2 ] && [ "$2" != "-" ]; then
    cat -- "$2"
  else
    cat
  fi
} | tr -s '[:space:]' '\n' | sed '/^$/d' | sort | uniq -c | sort -k1,1nr -k2,2 \
  | awk -v n="$n" 'NR <= n { printf "%d. %s %d\n", NR, $2, $1 }'
