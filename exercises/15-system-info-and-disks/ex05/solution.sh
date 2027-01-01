#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then echo "usage: lsblk-disks.sh" >&2; exit 2; fi
awk '
  /^[[:space:]]*#/ { next }
  NF == 0 { next }
  NF < 3 { printf "lsblk-disks.sh: bad line %d: %s\n", NR, $0 > "/dev/stderr"; bad = 1; exit 1 }
  $3 == "disk" { out = out sprintf("disk %s %s\n", $1, $2); n++ }
  END { if (!bad) printf "%sdisks=%d\n", out, n + 0 }
'
