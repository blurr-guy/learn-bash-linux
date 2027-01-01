#!/usr/bin/env bash
# Exercise 05 — Data-quality audit of employees.csv (reference solution)
set -euo pipefail

awk -F, '
  NR > 1 {
    rows++
    if (NF == 5 && $4 ~ /^[0-9]+$/) {
      valid++
      pay += $4
    } else {
      mal++
    }
  }
  END {
    printf "rows %d\nvalid %d\nmalformed %d\npayroll %d\naverage %.2f\n",
           rows, valid, mal, pay, pay / valid
  }
' employees.csv
