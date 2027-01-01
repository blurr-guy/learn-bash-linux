#!/usr/bin/env bash
# Checker for 06-streams-and-redirection/ex02 — Number lines and keep a copy
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
alpha
beta
UBL_IN
expect_exit 0 "two lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1 alpha
2 beta

UBL_OUT
)" "two lines: stdout is exactly as specified"
expect_stderr_empty "two lines: nothing is written to stderr"
expect_file_eq 'copy.txt' "$(cat <<'UBL_FILE'
alpha
beta
UBL_FILE
)" "two lines: copy.txt has the expected content"

run_answer "$@" <<'UBL_IN'
only line
UBL_IN
expect_exit 0 "single line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1 only line

UBL_OUT
)" "single line: stdout is exactly as specified"
expect_stderr_empty "single line: nothing is written to stderr"
expect_file_eq 'copy.txt' "$(cat <<'UBL_FILE'
only line
UBL_FILE
)" "single line: copy.txt has the expected content"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"
expect_file_eq 'copy.txt' "$(cat <<'UBL_FILE'

UBL_FILE
)" "empty input: copy.txt has the expected content"
expect_file_exists "copy.txt" "copy.txt exists for empty input"

finish
