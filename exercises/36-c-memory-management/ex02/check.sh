#!/usr/bin/env bash
# Checker for 36-c-memory-management/ex02 — Growing stdin statistics
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0 sum=0 min=0 max=0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
3 -1 4 1 5
UBL_IN
expect_exit 0 "mixed positive and negative: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=5 sum=12 min=-1 max=5

UBL_OUT
)" "mixed positive and negative: stdout is exactly as specified"
expect_stderr_empty "mixed positive and negative: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
10
20
30
UBL_IN
expect_exit 0 "multiple lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3 sum=60 min=10 max=30

UBL_OUT
)" "multiple lines: stdout is exactly as specified"
expect_stderr_empty "multiple lines: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
-7
UBL_IN
expect_exit 0 "single negative: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=1 sum=-7 min=-7 max=-7

UBL_OUT
)" "single negative: stdout is exactly as specified"
expect_stderr_empty "single negative: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
1 2 3 4 5 6 7 8 9 10
UBL_IN
expect_exit 0 "more than initial capacity: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=10 sum=55 min=1 max=10

UBL_OUT
)" "more than initial capacity: stdout is exactly as specified"
expect_stderr_empty "more than initial capacity: nothing is written to stderr"

run_answer 'extra'
expect_exit 2 "usage with argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage with argument: stdout is exactly as specified"
expect_stderr_contains 'usage: stdin-stats.sh' "usage with argument: stderr explains the problem"

finish
