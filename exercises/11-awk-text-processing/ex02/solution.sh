#!/usr/bin/env bash
# Exercise 02 — Branch band report from students.csv (reference solution)
set -euo pipefail

awk -F, '
  NR > 1 {
    sum[$3] += $4
    cnt[$3]++
  }
  END {
    split("CSE IT ECE", order, " ")
    for (i = 1; i <= 3; i++) {
      b = order[i]
      printf "%s %d %.4f\n", b, cnt[b], sum[b] / cnt[b]
    }
  }
' students.csv
