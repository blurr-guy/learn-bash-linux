#!/usr/bin/env bash
# Checker for 20-variables-and-expansion/ex02 — Split versus quoted
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'alpha beta gamma'
expect_exit 0 "three words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
raw=alpha beta gamma
unquoted=3
quoted=1

UBL_OUT
)" "three words: stdout is exactly as specified"
expect_stderr_empty "three words: nothing is written to stderr"

run_answer '  a   b  '
expect_exit 0 "multiple spaces and tabs: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
raw=  a   b  
unquoted=2
quoted=1

UBL_OUT
)" "multiple spaces and tabs: stdout is exactly as specified"
expect_stderr_empty "multiple spaces and tabs: nothing is written to stderr"

run_answer ''
expect_exit 0 "empty text: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
raw=
unquoted=0
quoted=1

UBL_OUT
)" "empty text: stdout is exactly as specified"
expect_stderr_empty "empty text: nothing is written to stderr"

run_answer 'a*b c'
expect_exit 0 "glob characters stay literal: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
raw=a*b c
unquoted=2
quoted=1

UBL_OUT
)" "glob characters stay literal: stdout is exactly as specified"
expect_stderr_empty "glob characters stay literal: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: split-report.sh TEXT' "usage: stderr explains the problem"

run_answer 'a' 'b'
expect_exit 2 "too many args: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too many args: stdout is exactly as specified"
expect_stderr_contains 'usage: split-report.sh TEXT' "too many args: stderr explains the problem"

finish
