#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then
  echo "usage: fields.sh FIELD [FIELD...]" >&2
  exit 2
fi
spec=""
for arg in "$@"; do
  case "$arg" in
    ''|*[!0-9]*|0)
      printf 'fields.sh: bad field: %s\n' "$arg" >&2
      exit 2
      ;;
  esac
  spec="${spec:+$spec,}$arg"
done
cut -d, -f "$spec"
