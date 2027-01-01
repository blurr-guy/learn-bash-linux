#!/usr/bin/env bash
# Checker for 13-processes-and-jobs/ex01 — Report an arbitrary exit status
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '0'
expect_exit 0 "zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
status=0

UBL_OUT
)" "zero: stdout is exactly as specified"
expect_stderr_empty "zero: nothing is written to stderr"

run_answer '255'
expect_exit 0 "non-zero and 255: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
status=255

UBL_OUT
)" "non-zero and 255: stdout is exactly as specified"
expect_stderr_empty "non-zero and 255: nothing is written to stderr"

run_answer '007'
expect_exit 0 "leading zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
status=7

UBL_OUT
)" "leading zero: stdout is exactly as specified"
expect_stderr_empty "leading zero: nothing is written to stderr"

run_answer '256'
expect_exit 2 "too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large: stdout is exactly as specified"
expect_stderr_contains 'usage: status-of.sh CODE' "too large: stderr explains the problem"

run_answer '-1'
expect_exit 2 "not numeric: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "not numeric: stdout is exactly as specified"
expect_stderr_contains 'usage: status-of.sh CODE' "not numeric: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing arg: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing arg: stdout is exactly as specified"
expect_stderr_contains 'usage: status-of.sh CODE' "missing arg: stderr explains the problem"

finish
