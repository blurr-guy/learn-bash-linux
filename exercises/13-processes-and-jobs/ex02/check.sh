#!/usr/bin/env bash
# Checker for 13-processes-and-jobs/ex02 — Wait for a background exit code
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '0'
expect_exit 0 "child succeeds: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
background-code=0

UBL_OUT
)" "child succeeds: stdout is exactly as specified"
expect_stderr_empty "child succeeds: nothing is written to stderr"

run_answer '42'
expect_exit 0 "child fails: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
background-code=42

UBL_OUT
)" "child fails: stdout is exactly as specified"
expect_stderr_empty "child fails: nothing is written to stderr"

run_answer 'abc'
expect_exit 2 "bad code: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad code: stdout is exactly as specified"
expect_stderr_contains 'usage: bg-status.sh CODE' "bad code: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: bg-status.sh CODE' "usage: stderr explains the problem"

finish
