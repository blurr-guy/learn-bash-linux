#!/usr/bin/env bash
# Checker for 06-streams-and-redirection/ex04 — Keep raw input, print non-blank lines
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
keep me

   

also keep
UBL_IN
expect_exit 0 "drops blank and spaces-only lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
keep me
also keep

UBL_OUT
)" "drops blank and spaces-only lines: stdout is exactly as specified"
expect_stderr_empty "drops blank and spaces-only lines: nothing is written to stderr"
expect_file_eq 'raw.txt' "$(cat <<'UBL_FILE'
keep me

   

also keep
UBL_FILE
)" "drops blank and spaces-only lines: raw.txt has the expected content"

run_answer "$@" <<'UBL_IN'
one
two
UBL_IN
expect_exit 0 "no blank lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one
two

UBL_OUT
)" "no blank lines: stdout is exactly as specified"
expect_stderr_empty "no blank lines: nothing is written to stderr"
expect_file_eq 'raw.txt' "$(cat <<'UBL_FILE'
one
two
UBL_FILE
)" "no blank lines: raw.txt has the expected content"

finish
