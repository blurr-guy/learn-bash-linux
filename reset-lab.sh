#!/usr/bin/env bash
# reset-lab.sh — recreate workspace/ (the student sandbox) from exercises/ and data/.
#
# Usage: ./reset-lab.sh [--keep-answers]
#
# By default the sandbox starts fresh (answer.sh files are reset to their templates).
# With --keep-answers your existing answer.sh files and terminal results are preserved.
# This script only ever deletes and recreates <repo>/workspace.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

if [ ! -f "$ROOT/check" ] || [ ! -f "$ROOT/scripts/reset_lab.py" ]; then
  echo "reset-lab: refusing to run: $ROOT does not look like the Unix & Bash Lab" >&2
  exit 1
fi
case "$ROOT" in
  / | "$HOME" | "")
    echo "reset-lab: refusing to run in a dangerous location: $ROOT" >&2
    exit 1
    ;;
esac
if ! command -v python3 >/dev/null 2>&1; then
  echo "reset-lab: python3 is required but was not found in PATH" >&2
  exit 1
fi

exec python3 "$ROOT/scripts/reset_lab.py" --root "$ROOT" "$@"
