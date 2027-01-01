#!/usr/bin/env bash
# Checker for 19-first-script/ex03 — Require two arguments
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'alpha' 'beta'
expect_exit 0 "valid pair: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
A=alpha B=beta

UBL_OUT
)" "valid pair: stdout is exactly as specified"
expect_stderr_empty "valid pair: nothing is written to stderr"

run_answer 'hello world' 'second value'
expect_exit 0 "spaces preserved: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
A=hello world B=second value

UBL_OUT
)" "spaces preserved: stdout is exactly as specified"
expect_stderr_empty "spaces preserved: nothing is written to stderr"

run_answer '' 'beta'
expect_exit 2 "empty first: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty first: stdout is exactly as specified"
expect_stderr_contains 'usage: require-two.sh A B' "empty first: stderr explains the problem"

run_answer 'alpha' ''
expect_exit 2 "empty second: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty second: stdout is exactly as specified"
expect_stderr_contains 'usage: require-two.sh A B' "empty second: stderr explains the problem"

run_answer 'only'
expect_exit 2 "one argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "one argument: stdout is exactly as specified"
expect_stderr_contains 'usage: require-two.sh A B' "one argument: stderr explains the problem"

run_answer 'a' 'b' 'c'
expect_exit 2 "three arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "three arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: require-two.sh A B' "three arguments: stderr explains the problem"

finish
