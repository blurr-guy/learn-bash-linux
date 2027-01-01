#!/usr/bin/env bash
# Checker for 14-archives-and-transfer/ex01 — Archive the backup folder
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_matches_expected "sorted regular-file listing matches expected"
expect_file_exists "backup.tar.gz" "backup.tar.gz was created"

if run_in_scratch gzip -t backup.tar.gz >/dev/null 2>&1; then
  pass "backup.tar.gz is a valid gzip stream"
else
  fail "backup.tar.gz is not a valid gzip file" "create it with tar -czf"
fi

run_in_scratch mkdir verify
if run_in_scratch tar -xzf backup.tar.gz -C verify >/dev/null 2>&1; then
  pass "archive extracts cleanly into a fresh directory"
else
  fail "archive could not be extracted with tar -xzf" "use a relative path backup-src when creating"
fi

if run_in_scratch diff -r backup-src verify/backup-src >/dev/null 2>&1; then
  pass "extracted tree matches the backup-src fixture"
else
  fail "extracted tree differs from backup-src" "the archive must contain the whole backup-src directory"
fi

finish
