#!/usr/bin/env bash
# Checker for 13-processes-and-jobs/ex03 — Signal names and numbers
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "three signal names: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1	HUP
2	INT
15	TERM

UBL_OUT
)" "three signal names: stdout is exactly as specified"
expect_stderr_empty "three signal names: nothing is written to stderr"

run_answer 'extra'
expect_exit 2 "arguments rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "arguments rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: signals.sh' "arguments rejected: stderr explains the problem"

finish
