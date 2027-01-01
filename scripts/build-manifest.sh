#!/usr/bin/env bash
# Regenerate app/manifest.js, app/search-index.js and docs/CURRICULUM.md.
# Usage: scripts/build-manifest.sh [--check]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v python3 >/dev/null 2>&1; then
  echo "build-manifest: python3 is required but was not found in PATH" >&2
  exit 1
fi

# The cache must never be left behind inside the repository.
export PYTHONDONTWRITEBYTECODE=1
exec python3 "$ROOT/scripts/build_manifest.py" "$@"
