#!/usr/bin/env bash
# Checker for 23-conditionals/ex01 — Sign classifier
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '-12'
expect_exit 0 "negative: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
negative

UBL_OUT
)" "negative: stdout is exactly as specified"
expect_stderr_empty "negative: nothing is written to stderr"

run_answer '000'
expect_exit 0 "zero with leading zeros: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
zero

UBL_OUT
)" "zero with leading zeros: stdout is exactly as specified"
expect_stderr_empty "zero with leading zeros: nothing is written to stderr"

run_answer '-0'
expect_exit 0 "negative zero is zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
zero

UBL_OUT
)" "negative zero is zero: stdout is exactly as specified"
expect_stderr_empty "negative zero is zero: nothing is written to stderr"

run_answer '007'
expect_exit 0 "positive: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
positive

UBL_OUT
)" "positive: stdout is exactly as specified"
expect_stderr_empty "positive: nothing is written to stderr"

run_answer '1.5'
expect_exit 2 "bad integer: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad integer: stdout is exactly as specified"
expect_stderr_contains 'usage: sign.sh N' "bad integer: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: sign.sh N' "usage: stderr explains the problem"

finish
