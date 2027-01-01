#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then
  echo "usage: path-info.sh PATH..." >&2
  exit 2
fi
for p in "$@"; do
  if [ -z "$p" ]; then
    echo "path-info.sh: empty path" >&2
    exit 2
  fi
done
for p in "$@"; do
  case $p in
    */*) dir=${p%/*}; [ -n "$dir" ] || dir=/ ;;
    *) dir=. ;;
  esac
  base=${p##*/}
  if [[ $base == ?*.* && $base != *. ]]; then
    ext=${base##*.}
    stem=${base%.*}
  else
    ext=
    stem=$base
  fi
  printf 'dir=%s base=%s stem=%s ext=%s upper=%s short=%s len=%d\n' "$dir" "$base" "$stem" "$ext" "${base^^}" "${base:0:8}" "${#base}"
done
