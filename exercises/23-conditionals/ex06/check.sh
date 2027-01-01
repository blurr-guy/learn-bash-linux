#!/usr/bin/env bash
# Checker for 23-conditionals/ex06 — Token classifier with regex and case
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '0x1F'
expect_exit 0 "hex token: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
kind=hex

UBL_OUT
)" "hex token: stdout is exactly as specified"
expect_stderr_empty "hex token: nothing is written to stderr"

run_answer '-'
expect_exit 0 "operator minus: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
kind=operator

UBL_OUT
)" "operator minus: stdout is exactly as specified"
expect_stderr_empty "operator minus: nothing is written to stderr"

run_answer '-12'
expect_exit 0 "negative integer: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
kind=int

UBL_OUT
)" "negative integer: stdout is exactly as specified"
expect_stderr_empty "negative integer: nothing is written to stderr"

run_answer 'if'
expect_exit 0 "identifier keyword: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
kind=ident

UBL_OUT
)" "identifier keyword: stdout is exactly as specified"
expect_stderr_empty "identifier keyword: nothing is written to stderr"

run_answer ''
expect_exit 0 "empty token: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
kind=empty

UBL_OUT
)" "empty token: stdout is exactly as specified"
expect_stderr_empty "empty token: nothing is written to stderr"

run_answer '0x'
expect_exit 0 "bad hex prefix: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
kind=other

UBL_OUT
)" "bad hex prefix: stdout is exactly as specified"
expect_stderr_empty "bad hex prefix: nothing is written to stderr"

run_answer '+5'
expect_exit 0 "plus number is other: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
kind=other

UBL_OUT
)" "plus number is other: stdout is exactly as specified"
expect_stderr_empty "plus number is other: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: token.sh TOKEN' "usage: stderr explains the problem"

finish
