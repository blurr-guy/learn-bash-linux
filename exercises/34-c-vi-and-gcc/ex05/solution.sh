#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: warning-gate.sh FILE" >&2; exit 2; fi
file=$1
if [ ! -f "$file" ] || [ ! -r "$file" ]; then
  printf 'warning-gate.sh: cannot read: %s\n' "$file" >&2
  exit 1
fi
if gcc -std=c11 -Wall -Wextra -Werror -fsyntax-only "$file" 2>/dev/null; then
  echo clean
else
  echo warned
  exit 1
fi
