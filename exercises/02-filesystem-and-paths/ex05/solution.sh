#!/usr/bin/env bash
# Exercise 05 — Path gymnastics (reference solution)
set -euo pipefail

echo "here: $(pwd)"
cd fakefs/projects/alpha
echo "alpha: $(pwd)"
cd src
echo "src: $(pwd)"
cd ../../../docs/archive
echo "archive: $(pwd)"
cd - >/dev/null
echo "back: $(pwd)"
cd ../../..
echo "top: $(pwd)"
