#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ]; then
  echo "usage: fix-teh.sh FILE" >&2
  exit 2
fi
if [ ! -f "$1" ]; then
  printf 'fix-teh.sh: not a file: %s\n' "$1" >&2
  exit 1
fi
perl -pi.bak -e 's/\bteh\b/the/g' -- "$1"
