#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: gcd.sh A B" >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]] || ! [[ $2 =~ ^[0-9]+$ ]]; then echo "usage: gcd.sh A B" >&2; exit 2; fi
a=$((10#$1))
b=$((10#$2))
gcd() {
  local x=$1 y=$2
  if [ "$y" -eq 0 ]; then printf '%s' "$x"; else gcd "$y" $((x % y)); fi
}
result=$(gcd "$a" "$b")
printf 'gcd=%s\n' "$result"
