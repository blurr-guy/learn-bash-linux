#!/usr/bin/env bash
# Checker for 04-globbing-and-quoting/ex01 — List text files in a directory
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'text'
expect_exit 0 "fixture text directory: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
fruits.txt
hello.txt
names.txt
report.txt
words.txt

UBL_OUT
)" "fixture text directory: stdout is exactly as specified"
expect_stderr_empty "fixture text directory: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p 'my docs' && printf x > 'my docs/b notes.txt' && printf x > 'my docs/a.txt' && printf x > 'my docs/skip.log' && mkdir 'my docs/dir.txt' )
run_answer 'my docs'
expect_exit 0 "directory with spaces and mixed files: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
a.txt
b notes.txt
dir.txt

UBL_OUT
)" "directory with spaces and mixed files: stdout is exactly as specified"
expect_stderr_empty "directory with spaces and mixed files: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p empty )
run_answer 'empty'
expect_exit 0 "no text files: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
none

UBL_OUT
)" "no text files: stdout is exactly as specified"
expect_stderr_empty "no text files: nothing is written to stderr"

run_answer 'ghost'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'not a directory: ghost' "missing directory: stderr explains the problem"

run_answer 'a' 'b'
expect_exit 2 "too many arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too many arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: list-txt.sh [DIR]' "too many arguments: stderr explains the problem"

finish
