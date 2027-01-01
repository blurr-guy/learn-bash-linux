#!/usr/bin/env bash
# Checker for 26-functions/ex05 — Recursive GCD
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '48' '18'
expect_exit 0 "coprime and composite: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
gcd=6

UBL_OUT
)" "coprime and composite: stdout is exactly as specified"
expect_stderr_empty "coprime and composite: nothing is written to stderr"

run_answer '000' '012'
expect_exit 0 "leading zeros and zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
gcd=12

UBL_OUT
)" "leading zeros and zero: stdout is exactly as specified"
expect_stderr_empty "leading zeros and zero: nothing is written to stderr"

run_answer '0' '0'
expect_exit 0 "both zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
gcd=0

UBL_OUT
)" "both zero: stdout is exactly as specified"
expect_stderr_empty "both zero: nothing is written to stderr"

run_answer '-6' '9'
expect_exit 2 "negative rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "negative rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: gcd.sh A B' "negative rejected: stderr explains the problem"

run_answer '6' 'x'
expect_exit 2 "non-numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non-numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: gcd.sh A B' "non-numeric rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: gcd.sh A B' "usage: stderr explains the problem"

finish
