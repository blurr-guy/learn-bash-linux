#!/usr/bin/env bash
# Exercise 01 — Read a crontab line by line (reference solution)
set -euo pipefail

file="${1:?usage: answer.sh CRONTAB_FILE}"

awk '
  NF == 0 || $1 ~ /^#/ { next }
  {
    cmd = $6
    for (i = 7; i <= NF; i++) {
      cmd = cmd " " $i
    }
    printf "minute=%s hour=%s day=%s month=%s weekday=%s command=%s\n",
           $1, $2, $3, $4, $5, cmd
  }
' "$file"
