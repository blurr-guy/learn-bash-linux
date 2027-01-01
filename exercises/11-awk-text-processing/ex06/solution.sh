#!/usr/bin/env bash
# Exercise 06 — Payroll report with a quarantine file (reference solution)
set -euo pipefail

awk -F, '
  NR == 1 { next }
  NF == 0 { next }
  NF != 5 || $4 !~ /^[0-9]+$/ {
    print > "rejects.txt"
    next
  }
  {
    sum[$3] += $4
    cnt[$3]++
    total += $4
    n++
    if ($4 > max) {
      max = $4
      who = $2
    }
  }
  END {
    split("Engineering Finance HR Marketing Support", order, " ")
    for (i = 1; i <= 5; i++) {
      d = order[i]
      printf "%s %d %d\n", d, cnt[d], sum[d]
    }
    printf "TOTAL %d %d\n", n, total
    printf "TOP %s %d\n", who, max
  }
' employees.csv
