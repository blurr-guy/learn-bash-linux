#!/usr/bin/env bash
# Checker for 26-functions/ex04 — Palindrome checklist
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'Level' 'A man, a plan, a canal: Panama' 'hello' '12321'
expect_exit 0 "mixed cases and punctuation: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
yes Level
yes A man, a plan, a canal: Panama
no hello
yes 12321
palindromes=3/4

UBL_OUT
)" "mixed cases and punctuation: stdout is exactly as specified"
expect_stderr_empty "mixed cases and punctuation: nothing is written to stderr"

run_answer '' '!!!' 'aa'
expect_exit 0 "empty and punctuation only are no: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
no 
no !!!
yes aa
palindromes=1/3

UBL_OUT
)" "empty and punctuation only are no: stdout is exactly as specified"
expect_stderr_empty "empty and punctuation only are no: nothing is written to stderr"

run_answer 'X'
expect_exit 0 "single character yes: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
yes X
palindromes=1/1

UBL_OUT
)" "single character yes: stdout is exactly as specified"
expect_stderr_empty "single character yes: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: palindrome.sh WORD...' "usage: stderr explains the problem"

finish
