#!/usr/bin/env bash
# Checker for 34-c-vi-and-gcc/ex04 — C stdin counter
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=0 words=0 chars=0

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
hello world
UBL_IN
expect_exit 0 "one line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=1 words=2 chars=12

UBL_OUT
)" "one line: stdout is exactly as specified"
expect_stderr_empty "one line: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
alpha beta

  gamma	delta
UBL_IN
expect_exit 0 "blank lines tabs and spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=3 words=4 chars=26

UBL_OUT
)" "blank lines tabs and spaces: stdout is exactly as specified"
expect_stderr_empty "blank lines tabs and spaces: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
one two three
four
UBL_IN
expect_exit 0 "two lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=2 words=4 chars=19

UBL_OUT
)" "two lines: stdout is exactly as specified"
expect_stderr_empty "two lines: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'


UBL_IN
expect_exit 0 "only newlines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=2 words=0 chars=2

UBL_OUT
)" "only newlines: stdout is exactly as specified"
expect_stderr_empty "only newlines: nothing is written to stderr"

run_answer 'extra'
expect_exit 2 "usage with argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage with argument: stdout is exactly as specified"
expect_stderr_contains 'usage: run-count.sh' "usage with argument: stderr explains the problem"

finish
