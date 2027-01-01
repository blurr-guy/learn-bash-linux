#!/usr/bin/env bash
# Exercise 05 — Zip vs tar.xz: two archives, one tree (reference solution)
set -euo pipefail

zip -qr fakefs.zip fakefs
tar -cJf fakefs.tar.xz fakefs
mkdir -p from-zip from-xz
unzip -q fakefs.zip -d from-zip
tar -xJf fakefs.tar.xz -C from-xz

zip_files="$(find from-zip/fakefs -type f | wc -l | tr -d ' ')"
xz_files="$(find from-xz/fakefs -type f | wc -l | tr -d ' ')"
diff_lines="$({ diff -r from-zip/fakefs from-xz/fakefs || true; } | wc -l | tr -d ' ')"

printf 'ZIP_FILES=%s\n' "$zip_files"
printf 'XZ_FILES=%s\n' "$xz_files"
printf 'DIFF_LINES=%s\n' "$diff_lines"
