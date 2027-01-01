#!/usr/bin/env bash
# Checker for 38-c-processes-and-signals/ex01 — Child exit status
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '0'
expect_exit 0 "zero status: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
child-exited=1 child-status=0

UBL_OUT
)" "zero status: stdout is exactly as specified"
expect_stderr_empty "zero status: nothing is written to stderr"

run_answer '7'
expect_exit 0 "seven status: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
child-exited=1 child-status=7

UBL_OUT
)" "seven status: stdout is exactly as specified"
expect_stderr_empty "seven status: nothing is written to stderr"

run_answer '042'
expect_exit 0 "leading zeros canonical: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
child-exited=1 child-status=42

UBL_OUT
)" "leading zeros canonical: stdout is exactly as specified"
expect_stderr_empty "leading zeros canonical: nothing is written to stderr"

run_answer '255'
expect_exit 0 "upper boundary 255: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
child-exited=1 child-status=255

UBL_OUT
)" "upper boundary 255: stdout is exactly as specified"
expect_stderr_empty "upper boundary 255: nothing is written to stderr"

run_answer '256'
expect_exit 2 "out of range rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: child-status.sh N' "out of range rejected: stderr explains the problem"

run_answer '-1'
expect_exit 2 "negative rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "negative rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: child-status.sh N' "negative rejected: stderr explains the problem"

run_answer 'abc'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: child-status.sh N' "non numeric rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: child-status.sh N' "missing argument: stderr explains the problem"

finish
