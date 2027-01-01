#!/usr/bin/env bash
# Checker for 25-arrays/ex04 — Array statistics
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '4' '-2' '009' '4'
expect_exit 0 "mixed integers: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=4
sum=15
min=-2
max=9

UBL_OUT
)" "mixed integers: stdout is exactly as specified"
expect_stderr_empty "mixed integers: nothing is written to stderr"

run_answer '-0'
expect_exit 0 "single value: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=1
sum=0
min=0
max=0

UBL_OUT
)" "single value: stdout is exactly as specified"
expect_stderr_empty "single value: nothing is written to stderr"

run_answer "$@"
expect_exit 0 "no arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0
sum=0
min=-
max=-

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_empty "no arguments: nothing is written to stderr"

run_answer '1' '2.5' '3'
expect_exit 2 "bad integer: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad integer: stdout is exactly as specified"
expect_stderr_contains 'array-stats.sh: bad integer: 2.5' "bad integer: stderr explains the problem"

run_answer '--1'
expect_exit 2 "bad integer leading sign: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad integer leading sign: stdout is exactly as specified"
expect_stderr_contains 'array-stats.sh: bad integer: --1' "bad integer leading sign: stderr explains the problem"

finish
