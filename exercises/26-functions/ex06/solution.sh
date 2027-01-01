#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: hanoi.sh N" >&2; exit 2; fi
if ! [[ $1 =~ ^[0-9]+$ ]]; then echo "usage: hanoi.sh N" >&2; exit 2; fi
n=$((10#$1))
if [ "$n" -lt 1 ] || [ "$n" -gt 8 ]; then echo "usage: hanoi.sh N" >&2; exit 2; fi
moves=0
hanoi() {
  local disk=$1 from=$2 aux=$3 to=$4
  if [ "$disk" -eq 0 ]; then return 0; fi
  hanoi $((disk - 1)) "$from" "$to" "$aux"
  printf 'move disk %d from %s to %s\n' "$disk" "$from" "$to"
  moves=$((moves + 1))
  hanoi $((disk - 1)) "$aux" "$from" "$to"
}
hanoi "$n" A B C
printf 'moves=%d\n' "$moves"
