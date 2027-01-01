#!/usr/bin/env bash
# Exercise 03 — Relative path workout (reference solution)
set -euo pipefail

cd fakefs
echo "start: $(pwd)"
cd ..
echo "up: $(pwd)"
cd - >/dev/null
echo "back: $(pwd)"
cd docs
echo "docs: $(pwd)"
