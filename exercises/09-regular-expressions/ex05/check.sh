#!/usr/bin/env bash
# Checker for 09-regular-expressions/ex05 — IPv4-style address validator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '192.0.2.10' '999.1.1.1' '1.2.3' '0.0.0.0' '256.0.0.1'
expect_exit 0 "mixed addresses: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok 192.0.2.10
bad 999.1.1.1
bad 1.2.3
ok 0.0.0.0
bad 256.0.0.1
ok=2 bad=3

UBL_OUT
)" "mixed addresses: stdout is exactly as specified"
expect_stderr_empty "mixed addresses: nothing is written to stderr"

run_answer '001.02.3.255'
expect_exit 0 "leading zero digits allowed as numeric value: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok 001.02.3.255
ok=1 bad=0

UBL_OUT
)" "leading zero digits allowed as numeric value: stdout is exactly as specified"
expect_stderr_empty "leading zero digits allowed as numeric value: nothing is written to stderr"

run_answer '1..2.3' '1.2.3.4.5'
expect_exit 0 "empty octet and extra dot: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bad 1..2.3
bad 1.2.3.4.5
ok=0 bad=2

UBL_OUT
)" "empty octet and extra dot: stdout is exactly as specified"
expect_stderr_empty "empty octet and extra dot: nothing is written to stderr"

run_answer '1.2.3.1000'
expect_exit 0 "worse than four digits rejected: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bad 1.2.3.1000
ok=0 bad=1

UBL_OUT
)" "worse than four digits rejected: stdout is exactly as specified"
expect_stderr_empty "worse than four digits rejected: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "no arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: ipv4.sh ADDR...' "no arguments: stderr explains the problem"

finish
