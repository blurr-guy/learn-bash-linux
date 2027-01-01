#!/usr/bin/env bash
# Checker for 36-c-memory-management/ex01 — Squares from the heap
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '4'
expect_exit 0 "four squares: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=4 sum=30 last=16

UBL_OUT
)" "four squares: stdout is exactly as specified"
expect_stderr_empty "four squares: nothing is written to stderr"

run_answer '1'
expect_exit 0 "single square: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=1 sum=1 last=1

UBL_OUT
)" "single square: stdout is exactly as specified"
expect_stderr_empty "single square: nothing is written to stderr"

run_answer '010'
expect_exit 0 "leading zeros canonical count: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=10 sum=385 last=100

UBL_OUT
)" "leading zeros canonical count: stdout is exactly as specified"
expect_stderr_empty "leading zeros canonical count: nothing is written to stderr"

run_answer '0'
expect_exit 2 "zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: alloc-squares.sh N' "zero rejected: stderr explains the problem"

run_answer '1001'
expect_exit 2 "too large rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too large rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: alloc-squares.sh N' "too large rejected: stderr explains the problem"

run_answer 'abc'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: alloc-squares.sh N' "non numeric rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: alloc-squares.sh N' "missing argument: stderr explains the problem"

finish
