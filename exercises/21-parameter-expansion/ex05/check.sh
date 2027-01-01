#!/usr/bin/env bash
# Checker for 21-parameter-expansion/ex05 — Word statistics from one string
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'Hello  BASH lab'
expect_exit 0 "mixed case and spacing: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hello len=5
bash len=4
lab len=3
words=3 chars=12 longest=hello

UBL_OUT
)" "mixed case and spacing: stdout is exactly as specified"
expect_stderr_empty "mixed case and spacing: nothing is written to stderr"

run_answer 'one two three four'
expect_exit 0 "tie keeps first longest: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one len=3
two len=3
three len=5
four len=4
words=4 chars=15 longest=three

UBL_OUT
)" "tie keeps first longest: stdout is exactly as specified"
expect_stderr_empty "tie keeps first longest: nothing is written to stderr"

run_answer 'Hi, unix!'
expect_exit 0 "punctuation counted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hi, len=3
unix! len=5
words=2 chars=8 longest=unix!

UBL_OUT
)" "punctuation counted: stdout is exactly as specified"
expect_stderr_empty "punctuation counted: nothing is written to stderr"

run_answer '   '
expect_exit 0 "whitespace only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
words=0 chars=0 longest=-

UBL_OUT
)" "whitespace only: stdout is exactly as specified"
expect_stderr_empty "whitespace only: nothing is written to stderr"

run_answer ''
expect_exit 0 "empty text: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
words=0 chars=0 longest=-

UBL_OUT
)" "empty text: stdout is exactly as specified"
expect_stderr_empty "empty text: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: word-report.sh TEXT' "usage: stderr explains the problem"

finish
