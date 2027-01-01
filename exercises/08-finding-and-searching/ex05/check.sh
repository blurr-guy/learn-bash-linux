#!/usr/bin/env bash
# Checker for 08-finding-and-searching/ex05 — Archive audit with prune, -exec and -delete
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

export LC_ALL=C

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 16 "output has exactly 16 lines across the five sections"
expect_stdout_matches_expected "the audit report matches the expected output"
expect_stdout_line 1 "EMPTY:" "the report starts with EMPTY:"
expect_stdout_line 11 "LOG-BYTES: 294" "the batched log contents total 294 bytes"
expect_stdout_line 16 "DELETED: 3" "three temporary files were reported as deleted"

expect_file_missing "fakefs/tmp/scratch.tmp" "fakefs/tmp/scratch.tmp was deleted"
expect_file_missing "fakefs/tmp/cache/a.tmp" "fakefs/tmp/cache/a.tmp was deleted"
expect_file_missing "fakefs/tmp/cache/b.tmp" "fakefs/tmp/cache/b.tmp was deleted"
expect_file_exists "fakefs/tmp/cache/empty" "the empty directory inside cache survived"
expect_file_exists "fakefs/logs/error.log" "non-temporary files were not deleted"
expect_file_exists "fakefs/scripts/backup.sh" "executable scripts were not deleted"
expect_file_exists "fakefs/projects/alpha/include/util.h" "files in the pruned directory survive"

grep -v '^[[:space:]]*#' "$CHECK_ANSWER" >"$CHECK_META/code" 2>/dev/null || true
if grep -q -- '-prune' "$CHECK_META/code"; then
  pass "the answer prunes the include directory"
else
  fail "the answer prunes the include directory" "use -path ... -prune -o ... -print"
fi
if grep -q -- '-delete' "$CHECK_META/code"; then
  pass "the answer removes temporary files with find -delete"
else
  fail "the answer removes temporary files with find -delete" "use find fakefs/tmp -type f -name '*.tmp' -delete"
fi
finish
