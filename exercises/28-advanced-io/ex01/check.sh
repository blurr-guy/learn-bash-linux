#!/usr/bin/env bash
# Checker for 28-advanced-io/ex01 — Count lines through a custom descriptor
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'a\n\nb\nlast' > f.txt )
run_answer 'f.txt'
expect_exit 0 "lines with final unterminated: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=4

UBL_OUT
)" "lines with final unterminated: stdout is exactly as specified"
expect_stderr_empty "lines with final unterminated: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > e.txt )
run_answer 'e.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
lines=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'fd-count.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: fd-count.sh FILE' "usage: stderr explains the problem"

finish
