#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ]; then echo "usage: repeat-fn.sh WORD N" >&2; exit 2; fi
if ! [[ $2 =~ ^[0-9]+$ ]]; then echo "usage: repeat-fn.sh WORD N" >&2; exit 2; fi
n=$((10#$2))
if [ "$n" -lt 1 ] || [ "$n" -gt 20 ]; then echo "usage: repeat-fn.sh WORD N" >&2; exit 2; fi
repeat() {
  local word=$1 count=$2 i
  for ((i = 0; i < count; i++)); do printf '%s\n' "$word"; done
}
repeat "$1" "$n"
