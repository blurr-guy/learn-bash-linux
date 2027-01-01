#!/usr/bin/env bash
# Checker for 22-input-and-arguments/ex03 — Drop the first arguments
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '2' 'one' 'two' 'three' 'four'
expect_exit 0 "drop two of four: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=2
three
four

UBL_OUT
)" "drop two of four: stdout is exactly as specified"
expect_stderr_empty "drop two of four: nothing is written to stderr"

run_answer '0' 'a b' '' 'c'
expect_exit 0 "zero drops nothing: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
a b

c

UBL_OUT
)" "zero drops nothing: stdout is exactly as specified"
expect_stderr_empty "zero drops nothing: nothing is written to stderr"

run_answer '005' 'only' 'two'
expect_exit 0 "leading zeros and oversized N: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "leading zeros and oversized N: stdout is exactly as specified"
expect_stderr_empty "leading zeros and oversized N: nothing is written to stderr"

run_answer '0'
expect_exit 0 "drop all from empty: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "drop all from empty: stdout is exactly as specified"
expect_stderr_empty "drop all from empty: nothing is written to stderr"

run_answer '-1' 'a'
expect_exit 2 "bad N: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad N: stdout is exactly as specified"
expect_stderr_contains 'drop.sh: bad N: -1' "bad N: stderr explains the problem"

run_answer 'x' 'a'
expect_exit 2 "non-numeric N: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non-numeric N: stdout is exactly as specified"
expect_stderr_contains 'drop.sh: bad N: x' "non-numeric N: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: drop.sh N ARG...' "usage: stderr explains the problem"

finish
