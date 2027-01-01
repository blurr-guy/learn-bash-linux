#!/usr/bin/env bash
# Exercise 02 — Build, copy, move, remove (reference solution)
set -euo pipefail

if [ -e work ]; then
  echo "work already exists" >&2
  exit 1
fi

mkdir -p work/src work/empty
printf 'alpha\n' > work/src/notes.txt
cp work/src/notes.txt work/src/notes.bak
cp -R work/src work/copy
mv work/src/notes.bak work/empty/
rm work/src/notes.txt
rmdir work/src
echo "done"
