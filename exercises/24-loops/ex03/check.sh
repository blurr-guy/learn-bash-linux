#!/usr/bin/env bash
# Checker for 24-loops/ex03 — Multiplication table
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '05'
expect_exit 0 "table of five with leading zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1 x 5 = 5
2 x 5 = 10
3 x 5 = 15
4 x 5 = 20
5 x 5 = 25

UBL_OUT
)" "table of five with leading zero: stdout is exactly as specified"
expect_stderr_empty "table of five with leading zero: nothing is written to stderr"

run_answer '1'
expect_exit 0 "table of one: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1 x 1 = 1

UBL_OUT
)" "table of one: stdout is exactly as specified"
expect_stderr_empty "table of one: nothing is written to stderr"

run_answer '13'
expect_exit 2 "out of range: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range: stdout is exactly as specified"
expect_stderr_contains 'usage: table.sh N' "out of range: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: table.sh N' "usage: stderr explains the problem"

finish
