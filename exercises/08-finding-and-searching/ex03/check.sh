#!/usr/bin/env bash
# Checker for 08-finding-and-searching/ex03 — Log triage report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

export LC_ALL=C

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 5 "output has exactly five key=value lines"
expect_stdout_matches_expected "the triage report matches all five expected values"
expect_stdout_line 1 "error-lines=3" "the recursive error count is 3"
expect_stdout_line 2 "error-files=fakefs/logs/error.log" "only fakefs/logs/error.log contains [ERROR]"
expect_stdout_line 3 "non-info=83" "83 lines of app.log do not contain INFO"
expect_stdout_line 4 "timeout-lines=9" "9 lines of app.log contain timeout"
expect_stdout_line 5 "first-warn=2026-12-19T08:01:09Z [WARN] slow request" "the first WARN line is shown without a file prefix"
finish
