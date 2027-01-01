#!/usr/bin/env bash
# Checker for 27-exit-codes-and-traps/ex04 — Signal trap demonstration
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'HUP'
expect_exit 129 "HUP trapped: exits with status 129"
expect_stdout_eq "$(cat <<'UBL_OUT'
caught=HUP

UBL_OUT
)" "HUP trapped: stdout is exactly as specified"
expect_stderr_empty "HUP trapped: nothing is written to stderr"

run_answer 'INT'
expect_exit 130 "INT trapped: exits with status 130"
expect_stdout_eq "$(cat <<'UBL_OUT'
caught=INT

UBL_OUT
)" "INT trapped: stdout is exactly as specified"
expect_stderr_empty "INT trapped: nothing is written to stderr"

run_answer 'TERM'
expect_exit 143 "TERM trapped: exits with status 143"
expect_stdout_eq "$(cat <<'UBL_OUT'
caught=TERM

UBL_OUT
)" "TERM trapped: stdout is exactly as specified"
expect_stderr_empty "TERM trapped: nothing is written to stderr"

run_answer 'KILL'
expect_exit 2 "unsupported signal: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unsupported signal: stdout is exactly as specified"
expect_stderr_contains 'usage: signal-demo.sh SIGNAL' "unsupported signal: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: signal-demo.sh SIGNAL' "usage: stderr explains the problem"

finish
