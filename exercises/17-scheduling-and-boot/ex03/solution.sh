#!/usr/bin/env bash
# Exercise 03 — Audit a crontab for trouble (reference solution)
set -euo pipefail

file="${1:?usage: answer.sh CRONTAB_FILE}"

awk '
  function valid(expr, max,    n) {
    if (expr == "*") return 1
    if (expr ~ /^[0-9]+$/) {
      n = expr + 0
      return n >= 0 && n <= max
    }
    if (expr ~ /^\*\/[0-9]+$/) {
      sub(/^\*\//, "", expr)
      n = expr + 0
      return n >= 1 && n <= max
    }
    return 0
  }
  NF == 0 { next }
  /^[ \t]*#/ { next }
  /^[ \t]*[A-Za-z_][A-Za-z0-9_]*=/ { next }
  NF < 6 { print NR ": too-few-fields"; next }
  !valid($1, 59) { print NR ": bad-minute"; next }
  !valid($2, 23) { print NR ": bad-hour"; next }
  {
    cmd = $6
    for (i = 7; i <= NF; i++) {
      cmd = cmd " " $i
    }
    if (cmd ~ /(^|[^\\])%/) {
      print NR ": unescaped-percent"
    }
  }
' "$file"
