#!/usr/bin/env bash
# Checker for 36-c-memory-management/ex03 — Heap string join
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer ',' 'a' 'b' 'c'
expect_exit 0 "comma separated words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
joined=a,b,c len=5

UBL_OUT
)" "comma separated words: stdout is exactly as specified"
expect_stderr_empty "comma separated words: nothing is written to stderr"

run_answer ' -> ' 'one' 'two'
expect_exit 0 "separator with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
joined=one -> two len=10

UBL_OUT
)" "separator with spaces: stdout is exactly as specified"
expect_stderr_empty "separator with spaces: nothing is written to stderr"

run_answer '' 'x' 'y'
expect_exit 0 "empty separator: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
joined=xy len=2

UBL_OUT
)" "empty separator: stdout is exactly as specified"
expect_stderr_empty "empty separator: nothing is written to stderr"

run_answer '/' 'solo'
expect_exit 0 "single word: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
joined=solo len=4

UBL_OUT
)" "single word: stdout is exactly as specified"
expect_stderr_empty "single word: nothing is written to stderr"

run_answer '-' 'a' '' 'b'
expect_exit 0 "empty word allowed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
joined=a--b len=4

UBL_OUT
)" "empty word allowed: stdout is exactly as specified"
expect_stderr_empty "empty word allowed: nothing is written to stderr"

run_answer ','
expect_exit 2 "missing words: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing words: stdout is exactly as specified"
expect_stderr_contains 'usage: string-join.sh SEP WORD...' "missing words: stderr explains the problem"

run_answer "$@"
expect_exit 2 "no arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: string-join.sh SEP WORD...' "no arguments: stderr explains the problem"

finish
