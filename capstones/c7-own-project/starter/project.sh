#!/usr/bin/env bash
# Capstone 7 starter — project.sh
#
# This is your tool. Replace this starter with your implementation from PROJECT_SPEC.md.
# Keep the shebang, the --help path and the exit-code convention:
#   0 success, 1 runtime or validation failure, 2 usage error.
#
# First: write PROJECT_SPEC.md and RUBRIC.md, then build the happy path, then validation.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./project.sh [options] [arguments]

Options:
  --option VALUE   Describe the first real option of your tool here
  -h, --help       show this help and exit

Exit status: 0 success, 1 runtime or validation failure, 2 usage error.
EOF
}

case "${1:-}" in
  -h|--help)
    usage
    exit 0
    ;;
  "")
    usage >&2
    echo "project.sh: no arguments given" >&2
    exit 2
    ;;
  *)
    usage >&2
    echo "project.sh: not implemented yet — follow PROJECT_SPEC.md" >&2
    exit 2
    ;;
esac
