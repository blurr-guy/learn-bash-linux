#!/usr/bin/env bash
# Checker for 34-c-vi-and-gcc/ex03 — Argument sum in C
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '2' '3' '5'
expect_exit 0 "positive numbers: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=10
count=3

UBL_OUT
)" "positive numbers: stdout is exactly as specified"
expect_stderr_empty "positive numbers: nothing is written to stderr"

run_answer '-4' '10' '-6' '0'
expect_exit 0 "negative and zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=0
count=4

UBL_OUT
)" "negative and zero: stdout is exactly as specified"
expect_stderr_empty "negative and zero: nothing is written to stderr"

run_answer '007' '08'
expect_exit 0 "leading zeros are decimal: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=15
count=2

UBL_OUT
)" "leading zeros are decimal: stdout is exactly as specified"
expect_stderr_empty "leading zeros are decimal: nothing is written to stderr"

run_answer '-12'
expect_exit 0 "single negative: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=-12
count=1

UBL_OUT
)" "single negative: stdout is exactly as specified"
expect_stderr_empty "single negative: nothing is written to stderr"

run_answer '1' 'x'
expect_exit 2 "invalid mixed with valid: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid mixed with valid: stdout is exactly as specified"
expect_stderr_contains 'sum-args.sh: invalid number: x' "invalid mixed with valid: stderr explains the problem"

run_answer '--'
expect_exit 2 "double dash rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "double dash rejected: stdout is exactly as specified"
expect_stderr_contains 'sum-args.sh: invalid number: --' "double dash rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "no arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: sum-args.sh N...' "no arguments: stderr explains the problem"

finish
