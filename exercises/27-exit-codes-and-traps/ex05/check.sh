#!/usr/bin/env bash
# Checker for 27-exit-codes-and-traps/ex05 — Guarded retry loop
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '3' 'true'
expect_exit 0 "immediate success: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
succeeded=1

UBL_OUT
)" "immediate success: stdout is exactly as specified"
expect_stderr_empty "immediate success: nothing is written to stderr"

run_answer '03' 'bash' '-c' 'exit 4'
expect_exit 1 "always fails after retries: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
attempt 1 failed
attempt 2 failed

UBL_OUT
)" "always fails after retries: stdout is exactly as specified"
expect_stderr_contains 'failed=3' "always fails after retries: stderr explains the problem"

run_answer '2' 'test' 'a b' '=' 'a b'
expect_exit 0 "command arguments with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
succeeded=1

UBL_OUT
)" "command arguments with spaces: stdout is exactly as specified"
expect_stderr_empty "command arguments with spaces: nothing is written to stderr"

run_answer '0' 'true'
expect_exit 2 "zero attempts rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero attempts rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: retry.sh N CMD...' "zero attempts rejected: stderr explains the problem"

run_answer '2'
expect_exit 2 "missing command: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing command: stdout is exactly as specified"
expect_stderr_contains 'usage: retry.sh N CMD...' "missing command: stderr explains the problem"

finish
