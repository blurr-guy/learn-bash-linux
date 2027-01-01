#!/usr/bin/env bash
# Checker for 19-first-script/ex01 — Personal greeting script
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

run_answer 'Grace M. Hopper'
expect_exit 0 "name with spaces and punctuation: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, Grace M. Hopper!

UBL_OUT
)" "name with spaces and punctuation: stdout is exactly as specified"
expect_stderr_empty "name with spaces and punctuation: nothing is written to stderr"

run_answer ''
expect_exit 2 "empty name rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty name rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: hello.sh NAME' "empty name rejected: stderr explains the problem"

run_answer 'Ada' 'Lovelace'
expect_exit 2 "too many args: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too many args: stdout is exactly as specified"
expect_stderr_contains 'usage: hello.sh NAME' "too many args: stderr explains the problem"

run_answer "$@"
expect_exit 2 "no args: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no args: stdout is exactly as specified"
expect_stderr_contains 'usage: hello.sh NAME' "no args: stderr explains the problem"

finish
