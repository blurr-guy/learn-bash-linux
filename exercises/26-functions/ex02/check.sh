#!/usr/bin/env bash
# Checker for 26-functions/ex02 — Clamp values with a function
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '-5' '-2' '4'
expect_exit 0 "below low: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
-2

UBL_OUT
)" "below low: stdout is exactly as specified"
expect_stderr_empty "below low: nothing is written to stderr"

run_answer '007' '0' '10'
expect_exit 0 "inside with leading zeros: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
7

UBL_OUT
)" "inside with leading zeros: stdout is exactly as specified"
expect_stderr_empty "inside with leading zeros: nothing is written to stderr"

run_answer '12' '0' '9'
expect_exit 0 "above high: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
9

UBL_OUT
)" "above high: stdout is exactly as specified"
expect_stderr_empty "above high: nothing is written to stderr"

run_answer '5' '9' '1'
expect_exit 2 "low greater than high: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "low greater than high: stdout is exactly as specified"
expect_stderr_contains 'usage: clamp.sh VALUE LOW HIGH' "low greater than high: stderr explains the problem"

run_answer 'x' '0' '1'
expect_exit 2 "bad integer: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad integer: stdout is exactly as specified"
expect_stderr_contains 'usage: clamp.sh VALUE LOW HIGH' "bad integer: stderr explains the problem"

run_answer '1' '2'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: clamp.sh VALUE LOW HIGH' "usage: stderr explains the problem"

finish
