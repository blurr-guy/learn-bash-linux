#!/usr/bin/env bash
# Checker for 23-conditionals/ex02 — Score to letter grade
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '90'
expect_exit 0 "boundary A: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
A

UBL_OUT
)" "boundary A: stdout is exactly as specified"
expect_stderr_empty "boundary A: nothing is written to stderr"

run_answer '080'
expect_exit 0 "leading zeros B: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
B

UBL_OUT
)" "leading zeros B: stdout is exactly as specified"
expect_stderr_empty "leading zeros B: nothing is written to stderr"

run_answer '60'
expect_exit 0 "boundary D vs F: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
D

UBL_OUT
)" "boundary D vs F: stdout is exactly as specified"
expect_stderr_empty "boundary D vs F: nothing is written to stderr"

run_answer '0'
expect_exit 0 "zero is F: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
F

UBL_OUT
)" "zero is F: stdout is exactly as specified"
expect_stderr_empty "zero is F: nothing is written to stderr"

run_answer '101'
expect_exit 2 "out of range: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range: stdout is exactly as specified"
expect_stderr_contains 'grade.sh: bad score: 101' "out of range: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: grade.sh SCORE' "usage: stderr explains the problem"

finish
