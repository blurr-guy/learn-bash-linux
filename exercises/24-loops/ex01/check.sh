#!/usr/bin/env bash
# Checker for 24-loops/ex01 — Countdown
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '3'
expect_exit 0 "three: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
3
2
1
go

UBL_OUT
)" "three: stdout is exactly as specified"
expect_stderr_empty "three: nothing is written to stderr"

run_answer '01'
expect_exit 0 "one with leading zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1
go

UBL_OUT
)" "one with leading zero: stdout is exactly as specified"
expect_stderr_empty "one with leading zero: nothing is written to stderr"

run_answer '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: countdown.sh N' "zero rejected: stderr explains the problem"

run_answer '21'
expect_exit 2 "too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large: stdout is exactly as specified"
expect_stderr_contains 'usage: countdown.sh N' "too large: stderr explains the problem"

run_answer 'abc'
expect_exit 2 "non-numeric: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non-numeric: stdout is exactly as specified"
expect_stderr_contains 'usage: countdown.sh N' "non-numeric: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: countdown.sh N' "usage: stderr explains the problem"

finish
