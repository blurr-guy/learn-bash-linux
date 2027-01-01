#!/usr/bin/env bash
# Checker for 23-conditionals/ex05 — IPv4 address validator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '192.0.2.10'
expect_exit 0 "valid address: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
valid

UBL_OUT
)" "valid address: stdout is exactly as specified"
expect_stderr_empty "valid address: nothing is written to stderr"

run_answer '0.0.0.255'
expect_exit 0 "boundary valid: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
valid

UBL_OUT
)" "boundary valid: stdout is exactly as specified"
expect_stderr_empty "boundary valid: nothing is written to stderr"

run_answer '256.1.1.1'
expect_exit 1 "octet too large: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
invalid

UBL_OUT
)" "octet too large: stdout is exactly as specified"
expect_stderr_empty "octet too large: nothing is written to stderr"

run_answer '01.2.3.4'
expect_exit 1 "leading zero: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
invalid

UBL_OUT
)" "leading zero: stdout is exactly as specified"
expect_stderr_empty "leading zero: nothing is written to stderr"

run_answer '1.2.3'
expect_exit 1 "too few octets: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
invalid

UBL_OUT
)" "too few octets: stdout is exactly as specified"
expect_stderr_empty "too few octets: nothing is written to stderr"

run_answer ''
expect_exit 1 "empty is invalid: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
invalid

UBL_OUT
)" "empty is invalid: stdout is exactly as specified"
expect_stderr_empty "empty is invalid: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: valid-ip.sh IP' "usage: stderr explains the problem"

finish
