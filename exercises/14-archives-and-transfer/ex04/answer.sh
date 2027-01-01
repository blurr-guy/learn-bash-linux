#!/usr/bin/env bash
# Exercise 04 — Build, checksum, restore and verify a backup
#
# Create backup.tar.gz from backup-src without cache, record its SHA-256 in
# backup.tar.gz.sha256, restore into restore/, verify both, and print:
#   ARCHIVE=backup.tar.gz
#   FILES=<regular file count in archive>
#   CHECKSUM=OK|FAIL
#   RESTORE=OK|FAIL
#
# Try it yourself, then grade it from the lab folder:
#   ./check 14-archives-and-transfer/ex04
