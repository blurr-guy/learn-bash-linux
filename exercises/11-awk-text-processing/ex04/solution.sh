#!/usr/bin/env bash
# Exercise 04 — Top three products by revenue (reference solution)
set -euo pipefail

awk -F, '
  NR > 1 { rev[$4] += $5 * $6 }
  END {
    for (p in rev)
      printf "%s\t%.0f\n", p, rev[p]
  }
' sales.csv |
  sort -t $'\t' -k2,2nr |
  head -n 3 |
  awk -F'\t' 'NR <= 3 { printf "%d. %s %.0f\n", NR, $1, $2 }'
