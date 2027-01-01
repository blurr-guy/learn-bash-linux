#!/usr/bin/env bash
# Checker for 28-advanced-io/ex04 — printf numeric table
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '2'
expect_exit 0 "table of two: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
  i   i^2     i^3
  1     1       1
  2     4       8

UBL_OUT
)" "table of two: stdout is exactly as specified"
expect_stderr_empty "table of two: nothing is written to stderr"

run_answer '03'
expect_exit 0 "leading zeros table of three: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
  i   i^2     i^3
  1     1       1
  2     4       8
  3     9      27

UBL_OUT
)" "leading zeros table of three: stdout is exactly as specified"
expect_stderr_empty "leading zeros table of three: nothing is written to stderr"

run_answer '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: cube-table.sh N' "zero rejected: stderr explains the problem"

run_answer '13'
expect_exit 2 "too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large: stdout is exactly as specified"
expect_stderr_contains 'usage: cube-table.sh N' "too large: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: cube-table.sh N' "usage: stderr explains the problem"

finish
