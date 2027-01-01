#!/usr/bin/env bash
# Checker for 34-c-vi-and-gcc/ex02 — Compile and return status
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '7'
expect_exit 7 "status seven: exits with status 7"
expect_stdout_eq "$(cat <<'UBL_OUT'
exit=7

UBL_OUT
)" "status seven: stdout is exactly as specified"
expect_stderr_empty "status seven: nothing is written to stderr"

run_answer '000'
expect_exit 0 "zero with leading zeros: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
exit=0

UBL_OUT
)" "zero with leading zeros: stdout is exactly as specified"
expect_stderr_empty "zero with leading zeros: nothing is written to stderr"

run_answer '255'
expect_exit 255 "status 255: exits with status 255"
expect_stdout_eq "$(cat <<'UBL_OUT'
exit=255

UBL_OUT
)" "status 255: stdout is exactly as specified"
expect_stderr_empty "status 255: nothing is written to stderr"

run_answer '042'
expect_exit 42 "leading zero forty two: exits with status 42"
expect_stdout_eq "$(cat <<'UBL_OUT'
exit=42

UBL_OUT
)" "leading zero forty two: stdout is exactly as specified"
expect_stderr_empty "leading zero forty two: nothing is written to stderr"

run_answer '256'
expect_exit 2 "out of range: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range: stdout is exactly as specified"
expect_stderr_contains 'usage: compile-status.sh N' "out of range: stderr explains the problem"

run_answer '-1'
expect_exit 2 "negative rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "negative rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: compile-status.sh N' "negative rejected: stderr explains the problem"

run_answer 'abc'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: compile-status.sh N' "non numeric rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: compile-status.sh N' "missing argument: stderr explains the problem"

finish
