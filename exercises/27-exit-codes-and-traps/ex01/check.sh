#!/usr/bin/env bash
# Checker for 27-exit-codes-and-traps/ex01 — Exit with validation
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '7' 'leaving now'
expect_exit 7 "message and status: exits with status 7"
expect_stdout_eq "$(cat <<'UBL_OUT'
leaving now

UBL_OUT
)" "message and status: stdout is exactly as specified"
expect_stderr_empty "message and status: nothing is written to stderr"

run_answer '000'
expect_exit 0 "zero with leading zeros default message: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bye

UBL_OUT
)" "zero with leading zeros default message: stdout is exactly as specified"
expect_stderr_empty "zero with leading zeros default message: nothing is written to stderr"

run_answer '255' 'max'
expect_exit 255 "max status: exits with status 255"
expect_stdout_eq "$(cat <<'UBL_OUT'
max

UBL_OUT
)" "max status: stdout is exactly as specified"
expect_stderr_empty "max status: nothing is written to stderr"

run_answer '256'
expect_exit 2 "out of range: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range: stdout is exactly as specified"
expect_stderr_contains 'usage: exit-with.sh N [MESSAGE]' "out of range: stderr explains the problem"

run_answer '1' 'a' 'b'
expect_exit 2 "too many args: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too many args: stdout is exactly as specified"
expect_stderr_contains 'usage: exit-with.sh N [MESSAGE]' "too many args: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: exit-with.sh N [MESSAGE]' "usage: stderr explains the problem"

finish
