#!/usr/bin/env bash
# Checker for 09-regular-expressions/ex01 — Integer classifier
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '42'
expect_exit 0 "plain integer: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
integer

UBL_OUT
)" "plain integer: stdout is exactly as specified"
expect_stderr_empty "plain integer: nothing is written to stderr"

run_answer ''
expect_exit 0 "empty string is not an integer: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
not-integer

UBL_OUT
)" "empty string is not an integer: stdout is exactly as specified"
expect_stderr_empty "empty string is not an integer: nothing is written to stderr"

run_answer '12a'
expect_exit 0 "digit then letter: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
not-integer

UBL_OUT
)" "digit then letter: stdout is exactly as specified"
expect_stderr_empty "digit then letter: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: integer.sh VALUE' "wrong usage: stderr explains the problem"

finish
