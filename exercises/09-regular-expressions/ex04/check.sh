#!/usr/bin/env bash
# Checker for 09-regular-expressions/ex04 — Error codes from log lines
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
2026-01-01 INFO code=7 started
2026-01-02 ERROR code=42 disk full
2026-01-03 WARN code=9 slow
2026-01-04 ERROR code=500 retry
UBL_IN
expect_exit 0 "filters error lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
2026-01-02 code=42
2026-01-04 code=500

UBL_OUT
)" "filters error lines: stdout is exactly as specified"
expect_stderr_empty "filters error lines: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
26-1-1 ERROR code=1 x
2026-01-01 ERROR code= x
2026-01-01 INFO code=2 x
UBL_IN
expect_exit 0 "malformed lines ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "malformed lines ignored: stdout is exactly as specified"
expect_stderr_empty "malformed lines ignored: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
