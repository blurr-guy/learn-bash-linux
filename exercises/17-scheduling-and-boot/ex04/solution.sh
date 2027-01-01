#!/usr/bin/env bash
# Exercise 04 — Mock systemd unit parser (reference solution)
set -euo pipefail

file="${1:?usage: answer.sh UNIT_FILE}"

awk '
  function trim(s) {
    gsub(/^[ \t]+/, "", s)
    gsub(/[ \t]+$/, "", s)
    return s
  }
  function unquote(s,    n) {
    n = length(s)
    if (n >= 2 && ((substr(s, 1, 1) == "\"" && substr(s, n, 1) == "\"") ||
                   (substr(s, 1, 1) == "\047" && substr(s, n, 1) == "\047"))) {
      return substr(s, 2, n - 2)
    }
    return s
  }
  /^[ \t]*$/ { next }
  /^[ \t]*[#;]/ { next }
  /^[ \t]*\[/ {
    section = $0
    sub(/^[ \t]*\[/, "", section)
    sub(/\].*$/, "", section)
    section = trim(section)
    next
  }
  {
    eq = index($0, "=")
    if (eq == 0) next
    key = trim(substr($0, 1, eq - 1))
    val = unquote(trim(substr($0, eq + 1)))
    if (section == "Unit" && key == "Description") desc = val
    if (section == "Service" && key == "ExecStart") exec = val
    if (section == "Install" && key == "WantedBy") wanted = val
  }
  END {
    printf "description=%s\n", desc
    printf "exec_start=%s\n", exec
    printf "wanted_by=%s\n", wanted
    if (desc == "" || exec == "" || wanted == "") exit 1
  }
' "$file"
