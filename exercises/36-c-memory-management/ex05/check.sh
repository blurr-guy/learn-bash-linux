#!/usr/bin/env bash
# Checker for 36-c-memory-management/ex05 — Dynamic matrix statistics
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '2' '3'
expect_exit 0 "two by three: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=2 cols=3 total=18 diag=5 top=6 bottom=12

UBL_OUT
)" "two by three: stdout is exactly as specified"
expect_stderr_empty "two by three: nothing is written to stderr"

run_answer '3' '4'
expect_exit 0 "three by four: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=3 cols=4 total=60 diag=14 top=10 bottom=30

UBL_OUT
)" "three by four: stdout is exactly as specified"
expect_stderr_empty "three by four: nothing is written to stderr"

run_answer '02' '003'
expect_exit 0 "leading zeros canonical: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=2 cols=3 total=18 diag=5 top=6 bottom=12

UBL_OUT
)" "leading zeros canonical: stdout is exactly as specified"
expect_stderr_empty "leading zeros canonical: nothing is written to stderr"

run_answer '1' '1'
expect_exit 0 "one by one: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
rows=1 cols=1 total=1 diag=1 top=1 bottom=1

UBL_OUT
)" "one by one: stdout is exactly as specified"
expect_stderr_empty "one by one: nothing is written to stderr"

run_answer '0' '3'
expect_exit 2 "zero rows rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero rows rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: matrix-stats.sh R C' "zero rows rejected: stderr explains the problem"

run_answer '2' '101'
expect_exit 2 "too many columns rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too many columns rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: matrix-stats.sh R C' "too many columns rejected: stderr explains the problem"

run_answer 'x' '3'
expect_exit 2 "non numeric rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: matrix-stats.sh R C' "non numeric rejected: stderr explains the problem"

run_answer '2'
expect_exit 2 "missing argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing argument: stdout is exactly as specified"
expect_stderr_contains 'usage: matrix-stats.sh R C' "missing argument: stderr explains the problem"

finish
