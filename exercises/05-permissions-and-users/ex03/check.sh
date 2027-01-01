#!/usr/bin/env bash
# Checker for 05-permissions-and-users/ex03 — umask laboratory
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_in_scratch rm -rf file.txt dir
run_answer 022
expect_exit 0 "umask 022 run exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 2 "umask 022 prints exactly two lines"
expect_stdout_eq $'file 644\ndir 755' "umask 022 creates a 644 file and a 755 directory"

run_in_scratch rm -rf file.txt dir
run_answer 027
expect_exit 0 "umask 027 run exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq $'file 640\ndir 750' "umask 027 creates a 640 file and a 750 directory"

run_in_scratch rm -rf file.txt dir
run_answer 077
expect_exit 0 "umask 077 run exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq $'file 600\ndir 700' "umask 077 creates a 600 file and a 700 directory"

run_in_scratch rm -rf file.txt dir
run_answer 002
expect_exit 0 "umask 002 run exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq $'file 664\ndir 775' "umask 002 creates a 664 file and a 775 directory"

finish
