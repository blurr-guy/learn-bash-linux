#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -eq 0 ]; then echo "usage: resolve.sh NAME..." >&2; exit 2; fi
missing=0
for n in "$@"; do
  t=$(type -t -- "$n" 2>/dev/null || true)
  case $t in
    file) echo "$n file" ;;
    builtin) echo "$n builtin" ;;
    keyword) echo "$n keyword" ;;
    function) echo "$n function" ;;
    alias) echo "$n alias" ;;
    *) echo "$n missing"; missing=$((missing + 1)) ;;
  esac
done
echo "missing=$missing"
