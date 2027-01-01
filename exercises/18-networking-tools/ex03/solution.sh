#!/usr/bin/env bash
set -euo pipefail
awk 'NR > 1 && $2 == "LISTEN" { n = split($3, a, ":"); printf "%s %s %s\n", $1, a[n], $2 }'
