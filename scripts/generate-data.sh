#!/usr/bin/env bash
# Regenerate the deterministic fake datasets in data/.
# Usage: scripts/generate-data.sh [--out DIR] [--list]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "generate-data: python3 is required but was not found in PATH" >&2
  exit 1
fi

exec python3 "$ROOT/scripts/gen_data.py" "$@"
