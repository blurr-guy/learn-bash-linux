#!/usr/bin/env bash
# Capstone 6 starter — todo.sh
#
# Build a pure-Bash todo manager. This starter only prints usage.
# Read brief.md, then work through the milestones:
#   1. global --file / --help parsing and load/save helpers
#   2. add, list and validation helpers
#   3. done, remove, search
#   4. sorting, stats, import, export
#   5. tests.sh and README.md
#
# Run it with:  bash todo.sh --help

set -u

usage() {
  cat <<'EOF'
Usage:
  todo.sh [--file FILE] <command> [arguments]

Global options:
  --file FILE     use FILE as the task store (default: $TODO_FILE or todos.txt)
  -h, --help      show this help and exit

Commands:
  add TITLE [--due YYYY-MM-DD] [--priority high|normal|low] [--tag TAG[,TAG...]]
  list [--all | --done | --open] [--sort id|priority|due]
  done ID
  remove ID
  search TEXT
  stats [--today YYYY-MM-DD]
  import FILE
  export [--format tsv|md]
EOF
}

case "${1:-}" in
  -h|--help|help) usage; exit 0 ;;
  "") usage >&2; echo "todo.sh: a subcommand is required." >&2; exit 2 ;;
  *) usage >&2; echo "todo.sh: the subcommands are not implemented in the starter yet." >&2; exit 2 ;;
esac
