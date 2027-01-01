#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: safe-name.sh NAME" >&2; exit 2; fi
name=$1
out=''
for ((i = 0; i < ${#name}; i++)); do
  ch=${name:i:1}
  case $ch in
    [A-Za-z0-9._-]) out+=$ch ;;
    *) out+='_' ;;
  esac
done
case $out in
  -*) out="_$out" ;;
  .|..) out='_' ;;
esac
printf 'safe=%s\n' "$out"
