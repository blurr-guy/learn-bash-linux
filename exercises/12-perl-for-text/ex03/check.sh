#!/usr/bin/env bash
# Checker for 12-perl-for-text/ex03 — Sum a CSV column
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
item,price
apple,10
banana,25
cherry,5
UBL_IN
expect_exit 0 "three rows: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=40 items=3

UBL_OUT
)" "three rows: stdout is exactly as specified"
expect_stderr_empty "three rows: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
item,price
UBL_IN
expect_exit 0 "header only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0 items=0

UBL_OUT
)" "header only: stdout is exactly as specified"
expect_stderr_empty "header only: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0 items=0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
