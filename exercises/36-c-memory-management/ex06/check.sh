#!/usr/bin/env bash
# Checker for 36-c-memory-management/ex06 — Heap line sorter
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
pear
apple
banana
UBL_IN
expect_exit 0 "three lines sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
line=apple
line=banana
line=pear

UBL_OUT
)" "three lines sorted: stdout is exactly as specified"
expect_stderr_empty "three lines sorted: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
b

a
b
UBL_IN
expect_exit 0 "duplicates and blank line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=4
line=
line=a
line=b
line=b

UBL_OUT
)" "duplicates and blank line: stdout is exactly as specified"
expect_stderr_empty "duplicates and blank line: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
Zoo
apple
Apple
UBL_IN
expect_exit 0 "C byte order: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
line=Apple
line=Zoo
line=apple

UBL_OUT
)" "C byte order: stdout is exactly as specified"
expect_stderr_empty "C byte order: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
b
a
UBL_IN
expect_exit 0 "CRLF stripped: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=2
line=a
line=b

UBL_OUT
)" "CRLF stripped: stdout is exactly as specified"
expect_stderr_empty "CRLF stripped: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
  two spaces
tab	here
UBL_IN
expect_exit 0 "spaces and tabs preserved: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=2
line=  two spaces
line=tab	here

UBL_OUT
)" "spaces and tabs preserved: stdout is exactly as specified"
expect_stderr_empty "spaces and tabs preserved: nothing is written to stderr"

run_answer 'extra'
expect_exit 2 "usage with argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage with argument: stdout is exactly as specified"
expect_stderr_contains 'usage: sort-lines.sh' "usage with argument: stderr explains the problem"

finish
