#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then echo "usage: prepend-path.sh BASEPATH DIR" >&2; exit 2; fi
dir=$2
if [ -z "$dir" ] || [[ $dir == *:* ]]; then echo "prepend-path.sh: invalid DIR" >&2; exit 2; fi
while [[ $dir == *//* ]]; do dir=${dir//\/\//\/}; done
while [ "$dir" != "/" ] && [[ $dir == */ ]]; do dir=${dir%/}; done
result=$dir
IFS=: read -r -a parts <<< "$1"
for p in "${parts[@]}"; do
  [ -n "$p" ] || continue
  [ "$p" = "$dir" ] && continue
  result="$result:$p"
done
printf 'PATH=%s\n' "$result"
