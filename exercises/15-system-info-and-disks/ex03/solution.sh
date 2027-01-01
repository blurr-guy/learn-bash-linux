#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then echo "usage: mem-report.sh" >&2; exit 2; fi
awk '$1 == "Mem:" { mt = $2; mu = $3 } $1 == "Swap:" { st = $2; su = $3 } END { printf "mem=%d/%d swap=%d/%d\n", mu + 0, mt + 0, su + 0, st + 0 }'
