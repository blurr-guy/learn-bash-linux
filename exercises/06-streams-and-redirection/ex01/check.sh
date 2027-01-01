#!/usr/bin/env bash
# Checker for 06-streams-and-redirection/ex01 — Three streams report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "stdout and stderr are separate: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
stdout line one
stdout line two

UBL_OUT
)" "stdout and stderr are separate: stdout is exactly as specified"
expect_stderr_contains 'stderr line one' "stdout and stderr are separate: stderr explains the problem"

finish
