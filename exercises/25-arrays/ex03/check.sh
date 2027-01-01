#!/usr/bin/env bash
# Checker for 25-arrays/ex03 — Split a comma field line
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'a,b,,c'
expect_exit 0 "empty fields preserved: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=4
1=a
2=b
3=
4=c

UBL_OUT
)" "empty fields preserved: stdout is exactly as specified"
expect_stderr_empty "empty fields preserved: nothing is written to stderr"

run_answer ' x , y z ,'
expect_exit 0 "trailing comma and spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
1= x 
2= y z 
3=

UBL_OUT
)" "trailing comma and spaces: stdout is exactly as specified"
expect_stderr_empty "trailing comma and spaces: nothing is written to stderr"

run_answer ''
expect_exit 0 "empty line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "empty line: stdout is exactly as specified"
expect_stderr_empty "empty line: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: csv-fields.sh LINE' "usage: stderr explains the problem"

finish
