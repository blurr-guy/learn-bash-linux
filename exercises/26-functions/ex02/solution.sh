#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 3 ]; then echo "usage: clamp.sh VALUE LOW HIGH" >&2; exit 2; fi
norm() {
  local raw=$1
  if ! [[ $raw =~ ^-?[0-9]+$ ]]; then return 1; fi
  if [[ $raw == -* ]]; then printf '%s' "$((-10#${raw#-}))"; else printf '%s' "$((10#$raw))"; fi
}
v=$(norm "$1") || { echo "usage: clamp.sh VALUE LOW HIGH" >&2; exit 2; }
lo=$(norm "$2") || { echo "usage: clamp.sh VALUE LOW HIGH" >&2; exit 2; }
hi=$(norm "$3") || { echo "usage: clamp.sh VALUE LOW HIGH" >&2; exit 2; }
if [ "$lo" -gt "$hi" ]; then echo "usage: clamp.sh VALUE LOW HIGH" >&2; exit 2; fi
clamp() {
  local v=$1 l=$2 h=$3
  if [ "$v" -lt "$l" ]; then v=$l; elif [ "$v" -gt "$h" ]; then v=$h; fi
  printf '%d\n' "$v"
}
clamp "$v" "$lo" "$hi"
