#!/usr/bin/env bash
# Checker for 21-parameter-expansion/ex03 — Name initials
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'ada lovelace'
expect_exit 0 "two word name: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
initials=AL

UBL_OUT
)" "two word name: stdout is exactly as specified"
expect_stderr_empty "two word name: nothing is written to stderr"

run_answer '  grace   brewster   hopper '
expect_exit 0 "padded three words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
initials=GBH

UBL_OUT
)" "padded three words: stdout is exactly as specified"
expect_stderr_empty "padded three words: nothing is written to stderr"

run_answer '*star a?b'
expect_exit 0 "glob characters stay literal words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
initials=*A

UBL_OUT
)" "glob characters stay literal words: stdout is exactly as specified"
expect_stderr_empty "glob characters stay literal words: nothing is written to stderr"

run_answer 'unix'
expect_exit 0 "single word: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
initials=U

UBL_OUT
)" "single word: stdout is exactly as specified"
expect_stderr_empty "single word: nothing is written to stderr"

run_answer '   '
expect_exit 2 "whitespace only: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "whitespace only: stdout is exactly as specified"
expect_stderr_contains 'initials.sh: empty name' "whitespace only: stderr explains the problem"

run_answer ''
expect_exit 2 "empty argument: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty argument: stdout is exactly as specified"
expect_stderr_contains 'initials.sh: empty name' "empty argument: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: initials.sh FULLNAME' "usage: stderr explains the problem"

finish
