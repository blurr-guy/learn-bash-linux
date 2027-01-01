#!/usr/bin/env bash
# backup.sh — starter skeleton for Capstone C1, "Backup with Rotation and Logging".
#
# This file is intentionally a usage screen only. Read brief.md, then add
# option parsing, validation, archive creation, rotation, logging and cleanup.
# Keep the finished script safe when the repository path contains spaces.
#
# Run it with --help to see the contract you are implementing.

set -euo pipefail

usage() {
  cat <<'EOF'
Usage: backup.sh [OPTIONS]

Create a timestamped tar.gz archive of a source directory, rotate old
archives, and append an audit trail to the destination log.

Options:
  --source DIR       directory to back up (default: data/backup-src)
  --dest DIR         archive and log directory (default: backups)
  --keep N           successful archives to retain (default: 14)
  --exclude PATTERN  extra exclusion, repeatable (defaults: cache, *.tmp)
  --dry-run          print the plan without writing an archive or log line
  -h, --help         show this help and exit

Exit status:
  0  backup completed, or help was requested
  1  usage error: unknown option, missing value, invalid keep count
  2  runtime failure: missing source, unwritable destination, tar failure
EOF
}

main() {
  case "${1:-}" in
    -h|--help)
      usage
      ;;
    "")
      printf 'backup.sh: no options supplied; try --help\n' >&2
      usage >&2
      return 1
      ;;
    *)
      printf 'backup.sh: starter skeleton only handles --help (received: %s)\n' "$1" >&2
      usage >&2
      return 1
      ;;
  esac
}

main "$@"
