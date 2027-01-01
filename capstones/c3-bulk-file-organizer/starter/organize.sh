#!/usr/bin/env bash
# organize.sh — starter skeleton for Capstone C3, "Bulk File Organizer and Renamer".
#
# This file is intentionally a usage screen only. Read brief.md, then add
# classification, sanitisation, collision handling, the dry-run plan, the
# manifest and undo logic. Keep the finished script safe when names or the
# target directory contain spaces.
#
# Run it with --help to see the contract you are implementing.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: organize.sh [OPTIONS]

Sort regular files from one directory into category folders by extension.
The default mode is a dry run: it prints the plan and changes nothing.

Options:
  --dir DIR    directory to organize (default: inbox)
  --apply      perform the moves and write organize-undo.tsv
  --undo       reverse the moves recorded in organize-undo.tsv
  -h, --help   show this help and exit

Exit status:
  0  plan printed, moves applied, or undo completed
  1  usage error: unknown option, missing value, --apply with --undo
  2  runtime error: missing directory, unreadable manifest, unsafe path
EOF
}

main() {
  case "${1:-}" in
    -h|--help)
      usage
      ;;
    "")
      printf 'organize.sh: no options supplied; try --help\n' >&2
      usage >&2
      return 1
      ;;
    *)
      printf 'organize.sh: starter skeleton only handles --help (received: %s)\n' "$1" >&2
      usage >&2
      return 1
      ;;
  esac
}

main "$@"
