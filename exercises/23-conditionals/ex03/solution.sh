#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then echo "usage: kind.sh PATH..." >&2; exit 2; fi
for p in "$@"; do
  if [ -L "$p" ]; then k='link'
  elif [ -d "$p" ]; then k='dir'
  elif [ -f "$p" ]; then k='file'
  elif [ -e "$p" ]; then k='other'
  else k='missing'
  fi
  printf '%s: %s\n' "$p" "$k"
done
