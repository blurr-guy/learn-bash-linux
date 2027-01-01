#!/usr/bin/env bash
# Exercise 04 — Build, checksum, restore and verify a backup (reference solution)
set -euo pipefail

tar -czf backup.tar.gz --exclude='cache' backup-src
sha256sum backup.tar.gz > backup.tar.gz.sha256
mkdir -p restore
tar -xzf backup.tar.gz -C restore

files="$(tar -tzf backup.tar.gz | grep -cv '/$')"
printf 'ARCHIVE=backup.tar.gz\n'
printf 'FILES=%s\n' "$files"

if sha256sum -c backup.tar.gz.sha256 >/dev/null 2>&1; then
  printf 'CHECKSUM=OK\n'
else
  printf 'CHECKSUM=FAIL\n'
fi

if diff -r -x cache backup-src restore/backup-src >/dev/null 2>&1; then
  printf 'RESTORE=OK\n'
else
  printf 'RESTORE=FAIL\n'
fi
