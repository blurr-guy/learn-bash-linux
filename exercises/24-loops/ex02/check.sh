#!/usr/bin/env bash
# Checker for 24-loops/ex02 — Sum integers
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '4' '-2' '10'
expect_exit 0 "positive and negative: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=12

UBL_OUT
)" "positive and negative: stdout is exactly as specified"
expect_stderr_empty "positive and negative: nothing is written to stderr"

run_answer '008' '-003'
expect_exit 0 "leading zeros and negative: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=5

UBL_OUT
)" "leading zeros and negative: stdout is exactly as specified"
expect_stderr_empty "leading zeros and negative: nothing is written to stderr"

run_answer "$@"
expect_exit 0 "no arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=0

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_empty "no arguments: nothing is written to stderr"

run_answer '5' 'x' '2'
expect_exit 2 "bad argument aborts with no stdout: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad argument aborts with no stdout: stdout is exactly as specified"
expect_stderr_contains 'sum-ints.sh: bad integer: x' "bad argument aborts with no stdout: stderr explains the problem"

finish
