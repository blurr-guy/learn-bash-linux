#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: divmod.sh A B" >&2; exit 2; fi
norm() {
  local raw=$1
  if ! [[ $raw =~ ^-?[0-9]+$ ]]; then return 1; fi
  if [[ $raw == -* ]]; then printf '%s' "$((-10#${raw#-}))"; else printf '%s' "$((10#$raw))"; fi
}
a=$(norm "$1") || { echo "usage: divmod.sh A B" >&2; exit 2; }
b=$(norm "$2") || { echo "usage: divmod.sh A B" >&2; exit 2; }
if [ "$b" -eq 0 ]; then echo "divmod.sh: division by zero" >&2; exit 3; fi
divmod() {
  local x=$1 y=$2
  printf 'q=%d r=%d\n' "$((x / y))" "$((x % y))"
}
divmod "$a" "$b"
