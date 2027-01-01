#!/usr/bin/env bash
# Checker for 12-perl-for-text/ex05 — Fix a typo in place with backup
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'teh cat\ntheater of teh world\n' > notes.txt )
run_answer 'notes.txt'
expect_exit 0 "standalone typo fixed and backup kept: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "standalone typo fixed and backup kept: stdout is exactly as specified"
expect_stderr_empty "standalone typo fixed and backup kept: nothing is written to stderr"
expect_file_eq 'notes.txt' "$(cat <<'UBL_FILE'
the cat
theater of the world
UBL_FILE
)" "standalone typo fixed and backup kept: notes.txt has the expected content"
expect_file_eq 'notes.txt.bak' "$(cat <<'UBL_FILE'
teh cat
theater of teh world
UBL_FILE
)" "standalone typo fixed and backup kept: notes.txt.bak has the expected content"

run_answer "$@"
expect_exit 2 "usage error: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage error: stdout is exactly as specified"
expect_stderr_contains 'usage: fix-teh.sh FILE' "usage error: stderr explains the problem"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'not a file: ghost.txt' "missing file: stderr explains the problem"
expect_file_missing 'ghost.txt.bak' "missing file: ghost.txt.bak is not created"

finish
