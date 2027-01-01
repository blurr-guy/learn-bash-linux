#!/usr/bin/env bash
# Checker for 30-script-safety-and-style/ex01 — Filename sanitizer
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'My Report (final).txt'
expect_exit 0 "spaces and parentheses: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
safe=My_Report__final_.txt

UBL_OUT
)" "spaces and parentheses: stdout is exactly as specified"
expect_stderr_empty "spaces and parentheses: nothing is written to stderr"

run_answer 'report-2026_v1.2.txt'
expect_exit 0 "allowed characters unchanged: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
safe=report-2026_v1.2.txt

UBL_OUT
)" "allowed characters unchanged: stdout is exactly as specified"
expect_stderr_empty "allowed characters unchanged: nothing is written to stderr"

run_answer '-rf'
expect_exit 0 "leading hyphen prefixed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
safe=_-rf

UBL_OUT
)" "leading hyphen prefixed: stdout is exactly as specified"
expect_stderr_empty "leading hyphen prefixed: nothing is written to stderr"

run_answer '..'
expect_exit 0 "dots become underscore: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
safe=_

UBL_OUT
)" "dots become underscore: stdout is exactly as specified"
expect_stderr_empty "dots become underscore: nothing is written to stderr"

run_answer '../etc/passwd'
expect_exit 0 "slash and traversal chars replaced: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
safe=.._etc_passwd

UBL_OUT
)" "slash and traversal chars replaced: stdout is exactly as specified"
expect_stderr_empty "slash and traversal chars replaced: nothing is written to stderr"

run_answer 'a[b]\c'
expect_exit 0 "brackets and backslash become underscores: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
safe=a_b__c

UBL_OUT
)" "brackets and backslash become underscores: stdout is exactly as specified"
expect_stderr_empty "brackets and backslash become underscores: nothing is written to stderr"

run_answer ''
expect_exit 2 "empty rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: safe-name.sh NAME' "empty rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: safe-name.sh NAME' "usage: stderr explains the problem"

finish
