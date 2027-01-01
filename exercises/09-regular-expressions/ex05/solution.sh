#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then echo "usage: ipv4.sh ADDR..." >&2; exit 2; fi
ok=0; bad=0
for addr in "$@"; do
  valid=0
  if [[ $addr =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]]; then
    IFS=. read -r a b c d <<< "$addr"
    valid=1
    for o in "$a" "$b" "$c" "$d"; do
      if (( 10#$o > 255 )); then valid=0; fi
    done
  fi
  if [ "$valid" -eq 1 ]; then echo "ok $addr"; ok=$((ok+1)); else echo "bad $addr"; bad=$((bad+1)); fi
done
echo "ok=$ok bad=$bad"
