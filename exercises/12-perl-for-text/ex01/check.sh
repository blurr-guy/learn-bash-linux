#!/usr/bin/env bash
# Checker for 12-perl-for-text/ex01 — Uppercase filter with Perl
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
alpha
Beta 123!
UBL_IN
expect_exit 0 "mixed case lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ALPHA
BETA 123!

UBL_OUT
)" "mixed case lines: stdout is exactly as specified"
expect_stderr_empty "mixed case lines: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
