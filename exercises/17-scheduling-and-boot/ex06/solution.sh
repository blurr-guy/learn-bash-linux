#!/usr/bin/env bash
# Exercise 06 — Build a safe-cron installer (reference solution)
set -euo pipefail

usage='usage: answer.sh CANDIDATES SAFE_OUT'
candidates="${1:?$usage}"
safe_out="${2:?$usage}"

status=0
awk -v outfile="$safe_out" '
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
  function escape_percent(s,    out, i, c) {
    out = ""
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1)
      if (c == "%" && (i == 1 || substr(s, i - 1, 1) != "\\")) {
        out = out "\\%"
      } else {
        out = out c
      }
    }
    return out
  }
  function trim(s) {
    gsub(/^[ \t]+/, "", s)
    gsub(/[ \t]+$/, "", s)
    return s
  }
  BEGIN {
    printf "" > outfile
    bad = 0
  }
  NF == 0 { next }
  /^[ \t]*#/ { next }
  /^[ \t]*[A-Za-z_][A-Za-z0-9_]*=/ {
    print trim($0) > outfile
    next
  }
  NF < 6 {
    printf "%d: too-few-fields\n", NR
    bad = 1
    next
  }
  !valid($1, 59) {
    printf "%d: bad-minute\n", NR
    bad = 1
    next
  }
  !valid($2, 23) {
    printf "%d: bad-hour\n", NR
    bad = 1
    next
  }
  $6 !~ /^\// {
    printf "%d: command-not-absolute\n", NR
    bad = 1
    next
  }
  {
    cmd = $6
    for (i = 7; i <= NF; i++) {
      cmd = cmd " " $i
    }
    printf "%s %s %s %s %s %s\n", $1, $2, $3, $4, $5, escape_percent(cmd) > outfile
  }
  END {
    close(outfile)
    if (bad) exit 1
  }
' "$candidates" || status=$?

exit "$status"
