#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ]; then
  echo "usage: port-info.sh FILE PORT" >&2
  exit 2
fi
awk -v port="$2" '
  /^[[:space:]]*#/ { next }
  NF >= 2 {
    split($2, a, "/")
    if (a[1] == port) { print $1, $2; found = 1 }
  }
  END {
    if (!found) {
      print "port-info.sh: no service on port " port > "/dev/stderr"
      exit 1
    }
  }
' "$1"
