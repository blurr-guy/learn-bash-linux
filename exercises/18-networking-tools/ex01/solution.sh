#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: hosts-lookup.sh FILE NAME" >&2
  exit 2
fi
awk -v want="$2" '
  /^[[:space:]]*#/ { next }
  NF >= 2 {
    for (i = 2; i <= NF; i++) {
      if ($i ~ /^#/) break
      if ($i == want) { print $1, want; found = 1; exit }
    }
  }
  END {
    if (!found) {
      print "hosts-lookup.sh: not found: " want > "/dev/stderr"
      exit 1
    }
  }
' "$1"
