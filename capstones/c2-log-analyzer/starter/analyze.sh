#!/usr/bin/env bash
# analyze.sh — starter skeleton for Capstone C2, "Log Analyzer and Summary Report".
#
# This file is intentionally a usage screen only. Read brief.md, then add
# validation, parsing, aggregation and report formatting. Keep the finished
# script safe when the log path or report path contains spaces.
#
# Run it with --help to see the contract you are implementing.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: analyze.sh [OPTIONS]

Read an Apache combined-format access log and print a structured summary
with totals, status classes, top clients, top paths and error evidence.

Options:
  --file FILE    access log to read (default: data/access.log)
  --top N        rows in each top list (default: 5)
  --output FILE  write the report to FILE (default: stdout)
  -h, --help     show this help and exit

Exit status:
  0  report produced successfully
  1  usage error: unknown option, missing value, invalid top count
  2  runtime error: unreadable input or unwritable output
EOF
}

main() {
  case "${1:-}" in
    -h|--help)
      usage
      ;;
    "")
      printf 'analyze.sh: no options supplied; try --help\n' >&2
      usage >&2
      return 1
      ;;
    *)
      printf 'analyze.sh: starter skeleton only handles --help (received: %s)\n' "$1" >&2
      usage >&2
      return 1
      ;;
  esac
}

main "$@"
