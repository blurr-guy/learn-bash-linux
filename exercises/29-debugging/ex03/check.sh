#!/usr/bin/env bash
# Checker for 29-debugging/ex03 — Selective xtrace to a file
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '3'
expect_exit 0 "three traced lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=6
trace=14

UBL_OUT
)" "three traced lines: stdout is exactly as specified"
expect_stderr_contains 'trace> n=3' "three traced lines: stderr explains the problem"
expect_stderr_contains 'trace> sum=6' "three traced lines: stderr explains the problem"
expect_stderr_contains 'trace> (( i <= n ))' "three traced lines: stderr explains the problem"
expect_stderr_contains 'trace> set +x' "three traced lines: stderr explains the problem"

run_answer '01'
expect_exit 0 "one with leading zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=1
trace=8

UBL_OUT
)" "one with leading zero: stdout is exactly as specified"
expect_stderr_contains 'trace> n=1' "one with leading zero: stderr explains the problem"
expect_stderr_contains 'trace> sum=1' "one with leading zero: stderr explains the problem"

run_answer '20'
expect_exit 0 "twenty: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=210
trace=65

UBL_OUT
)" "twenty: stdout is exactly as specified"
expect_stderr_contains 'trace> sum=210' "twenty: stderr explains the problem"
expect_stderr_contains 'trace> (( i++ ))' "twenty: stderr explains the problem"

run_answer '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: trace-sum.sh N' "zero rejected: stderr explains the problem"

run_answer '21'
expect_exit 2 "too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large: stdout is exactly as specified"
expect_stderr_contains 'usage: trace-sum.sh N' "too large: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: trace-sum.sh N' "usage: stderr explains the problem"

finish
