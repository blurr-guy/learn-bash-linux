#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "usage: inventory.sh DIR" >&2; exit 2; fi
if [ ! -d "$1" ]; then printf 'inventory.sh: not a directory: %s\n' "$1" >&2; exit 1; fi
files=0
dirs=0
max=-1
largest=-
while IFS= read -r -d '' p; do
  if [ -d "$p" ]; then
    dirs=$((dirs + 1))
  elif [ -f "$p" ]; then
    files=$((files + 1))
    size=$(wc -c < "$p" | tr -d ' ')
    base=${p##*/}
    # shellcheck disable=SC2071  # lexical byte comparison of basenames is intended
    if [ "$size" -gt "$max" ] || { [ "$size" -eq "$max" ] && [[ $base < $largest ]]; }; then
      max=$size
      largest=$base
    fi
  fi
done < <(find "$1" -mindepth 1 -print0; printf '\0')
printf 'files=%d\ndirs=%d\nlargest=%s\n' "$files" "$dirs" "$largest"
