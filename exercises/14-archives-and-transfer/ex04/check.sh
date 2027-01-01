#!/usr/bin/env bash
# Checker for 14-archives-and-transfer/ex04 — Build, checksum, restore and verify a backup
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_matches_expected "four report lines with ARCHIVE, FILES, CHECKSUM=OK, RESTORE=OK"

expect_file_exists "backup.tar.gz" "backup.tar.gz was created"
expect_file_exists "backup.tar.gz.sha256" "backup.tar.gz.sha256 manifest was created"
expect_file_exists "restore/backup-src/config/app.conf" "restore contains the extracted backup-src tree"
expect_file_missing "restore/backup-src/cache" "cache was not stored or extracted"

if run_in_scratch gzip -t backup.tar.gz >/dev/null 2>&1; then
  pass "backup.tar.gz is valid gzip data"
else
  fail "backup.tar.gz is not a valid gzip archive"
fi

if run_in_scratch sha256sum -c backup.tar.gz.sha256 >/dev/null 2>&1; then
  pass "sha256sum -c accepts backup.tar.gz.sha256"
else
  fail "backup.tar.gz.sha256 does not verify backup.tar.gz" "write it with sha256sum backup.tar.gz > backup.tar.gz.sha256"
fi

if ( cd "$CHECK_SCRATCH" && grep -q 'cache' < <(tar -tzf backup.tar.gz) ); then
  fail "archive listing still contains a cache member"
else
  pass "archive contains no cache member"
fi

mkdir -p "$CHECK_META/pristine"
cp -R "$CHECK_SCRATCH/backup-src" "$CHECK_META/pristine/src"
rm -rf "$CHECK_META/pristine/src/cache"
if diff -r "$CHECK_META/pristine/src" "$CHECK_SCRATCH/restore/backup-src" >/dev/null 2>&1; then
  pass "restore/backup-src exactly matches backup-src without cache"
else
  fail "restore/backup-src differs from backup-src without cache" "extract the archive you just created into restore/"
fi

finish
