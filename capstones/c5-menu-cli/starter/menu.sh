#!/usr/bin/env bash
# Capstone 5 starter — menu.sh
#
# Build a pure-Bash student-records manager. This starter only prints usage.
# Work through brief.md milestone by milestone:
#   1. parse --data FILE and --help
#   2. load and validate the CSV into indexed arrays
#   3. run the numbered menu loop (handle EOF and invalid choices)
#   4. implement list, search, add, delete and summary
#   5. save through mktemp + mv
#
# Run it with:  bash menu.sh --help

set -u

usage() {
  cat <<'EOF'
Usage: menu.sh [--data FILE] [--help]

Options:
  --data FILE   CSV file to read and write (default: students.csv)
  --help        show this help and exit

Menu:
  1) List all students
  2) Search by branch
  3) Add a student
  4) Delete a student
  5) Class summary
  0) Save and quit
EOF
}

case "${1:-}" in
  -h|--help) usage; exit 0 ;;
  "") usage >&2; echo "menu.sh: the menu is not implemented in the starter yet." >&2; exit 1 ;;
  *) usage >&2; exit 1 ;;
esac
