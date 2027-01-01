#!/usr/bin/env bash
# Exercise 01 — Total, average and highest (reference solution)
set -euo pipefail

awk '
  {
    total += $3
    if ($3 > max) max = $3
  }
  END {
    printf "total %d\naverage %.4f\nhighest %d\n", total, total / NR, max
  }
' students.txt
