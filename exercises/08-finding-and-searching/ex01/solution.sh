#!/usr/bin/env bash
# Exercise 01 — Inventory by name and type (reference solution)
set -euo pipefail

echo "LOGS:"
find fakefs -type f -name '*.log' | sort
echo "SCRIPTS:"
find fakefs -type f -name '*.sh' | sort
echo "HEADERS:"
find fakefs -type f -name '*.h' | sort
echo "READMES:"
find fakefs -type f -iname 'readme*' | sort
