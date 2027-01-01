#!/usr/bin/env bash
# Exercise 03 — Region sales summary with grand total (reference solution)
set -euo pipefail

awk -F, '
  NR > 1 {
    amount = $5 * $6
    rev[$3] += amount
    units[$3] += $5
    trev += amount
    tunits += $5
  }
  END {
    split("East North South West", order, " ")
    for (i = 1; i <= 4; i++) {
      r = order[i]
      printf "%s %.0f %d\n", r, rev[r], units[r]
    }
    printf "TOTAL %.0f %d\n", trev, tunits
  }
' sales.csv
