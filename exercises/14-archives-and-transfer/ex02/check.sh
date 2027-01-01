#!/usr/bin/env bash
# Checker for 14-archives-and-transfer/ex02 — Exclude the cache and compress with bzip2
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq "FILES=6" "output is exactly FILES=6"
expect_file_exists "clean.tar.bz2" "clean.tar.bz2 was created"

if run_in_scratch bzip2 -t clean.tar.bz2 >/dev/null 2>&1; then
  pass "clean.tar.bz2 is a valid bzip2 stream"
else
  fail "clean.tar.bz2 is not valid bzip2 data" "create it with tar -cjf"
fi

if run_in_scratch mkdir verify &&
   run_in_scratch tar -xjf clean.tar.bz2 -C verify >/dev/null 2>&1; then
  pass "archive extracts cleanly with tar -xjf"
else
  fail "archive could not be extracted into verify/"
fi

expect_file_missing "verify/backup-src/cache" "the cache directory is not in the archive"
expect_file_exists "verify/backup-src/config/app.conf" "regular files are in the archive"
expect_file_exists "verify/backup-src/docs/policy.txt" "docs are in the archive"

if run_in_scratch diff -r -x cache backup-src verify/backup-src >/dev/null 2>&1; then
  pass "extracted files match backup-src except cache"
else
  fail "extracted files differ from backup-src (ignoring cache)"
fi

if ( cd "$CHECK_SCRATCH" && grep -q 'cache' < <(tar -tjf clean.tar.bz2) ); then
  fail "archive listing still contains a cache member" "put --exclude='cache' before the path backup-src"
else
  pass "archive listing contains no cache member"
fi

finish
