#!/usr/bin/env bash
# Checker for 01-unix-shell-and-help/ex02 — Say it exactly: quoting with echo
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 3 "output has exactly three lines"
expect_stdout_line 1 "Unix" "line 1 is 'Unix'"
expect_stdout_line 2 "  Bash" "line 2 is two spaces followed by 'Bash'"
expect_stdout_line 3 "Bash  is  fun" "line 3 is 'Bash  is  fun' with two spaces in each gap"
expect_answer_regex 'echo' "the script uses echo to print the lines"
finish
