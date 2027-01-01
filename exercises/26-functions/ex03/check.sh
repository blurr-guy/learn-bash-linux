#!/usr/bin/env bash
# Checker for 26-functions/ex03 — Division with status
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '17' '5'
expect_exit 0 "positive division: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
q=3 r=2

UBL_OUT
)" "positive division: stdout is exactly as specified"
expect_stderr_empty "positive division: nothing is written to stderr"

run_answer '-7' '2'
expect_exit 0 "negative truncation: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
q=-3 r=-1

UBL_OUT
)" "negative truncation: stdout is exactly as specified"
expect_stderr_empty "negative truncation: nothing is written to stderr"

run_answer '008' '-3'
expect_exit 0 "leading zeros and negative divisor: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
q=-2 r=2

UBL_OUT
)" "leading zeros and negative divisor: stdout is exactly as specified"
expect_stderr_empty "leading zeros and negative divisor: nothing is written to stderr"

run_answer '5' '0'
expect_exit 3 "divide by zero: exits with status 3"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "divide by zero: stdout is exactly as specified"
expect_stderr_contains 'divmod.sh: division by zero' "divide by zero: stderr explains the problem"

run_answer '5' 'x'
expect_exit 2 "bad operand: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad operand: stdout is exactly as specified"
expect_stderr_contains 'usage: divmod.sh A B' "bad operand: stderr explains the problem"

run_answer '5'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: divmod.sh A B' "usage: stderr explains the problem"

finish
