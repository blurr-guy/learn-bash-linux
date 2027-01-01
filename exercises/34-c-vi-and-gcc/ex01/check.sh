#!/usr/bin/env bash
# Checker for 34-c-vi-and-gcc/ex01 — Greeting compiler wrapper
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'Ada'
expect_exit 0 "simple name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, Ada!

UBL_OUT
)" "simple name: stdout is exactly as specified"
expect_stderr_empty "simple name: nothing is written to stderr"

run_answer 'Grace O'\''Brien'
expect_exit 0 "name with spaces and apostrophe: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, Grace O'Brien!

UBL_OUT
)" "name with spaces and apostrophe: stdout is exactly as specified"
expect_stderr_empty "name with spaces and apostrophe: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: run-hello.sh NAME' "missing argument: stderr explains the problem"

run_answer ''
expect_exit 2 "empty name: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty name: stdout is exactly as specified"
expect_stderr_contains 'usage: run-hello.sh NAME' "empty name: stderr explains the problem"

finish
