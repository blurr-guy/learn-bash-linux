#!/usr/bin/env bash
# Checker for 27-exit-codes-and-traps/ex02 — Report pipeline stage statuses
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '0' '0' '0'
expect_exit 0 "all succeed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
pipefail=0
stages=0 0 0

UBL_OUT
)" "all succeed: stdout is exactly as specified"
expect_stderr_empty "all succeed: nothing is written to stderr"

run_answer '3' '0' '5'
expect_exit 0 "first and last fail: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
pipefail=5
stages=3 0 5

UBL_OUT
)" "first and last fail: stdout is exactly as specified"
expect_stderr_empty "first and last fail: nothing is written to stderr"

run_answer '0' '007' '0'
expect_exit 0 "middle fails: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
pipefail=7
stages=0 7 0

UBL_OUT
)" "middle fails: stdout is exactly as specified"
expect_stderr_empty "middle fails: nothing is written to stderr"

run_answer '0' '126' '0'
expect_exit 2 "out of range: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range: stdout is exactly as specified"
expect_stderr_contains 'usage: stage-status.sh CODE1 CODE2 CODE3' "out of range: stderr explains the problem"

run_answer '0' 'x' '0'
expect_exit 2 "bad code: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad code: stdout is exactly as specified"
expect_stderr_contains 'usage: stage-status.sh CODE1 CODE2 CODE3' "bad code: stderr explains the problem"

run_answer '0'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: stage-status.sh CODE1 CODE2 CODE3' "usage: stderr explains the problem"

finish
