#!/usr/bin/env bash
# Checker for 05-permissions-and-users/ex06 — Symbolic chmod calculator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 640 'u+x'
expect_exit 0 "640 u+x exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq "740" "640 with u+x becomes 740"

run_answer 640 'g+w'
expect_stdout_eq "660" "640 with g+w becomes 660"

run_answer 777 'o-rwx'
expect_stdout_eq "770" "777 with o-rwx becomes 770"

run_answer 600 'a+r'
expect_stdout_eq "644" "600 with a+r becomes 644"

run_answer 755 'u=rw,go=r'
expect_stdout_eq "644" "755 with u=rw,go=r becomes 644"

run_answer 700 'a-x'
expect_stdout_eq "600" "700 with a-x becomes 600"

run_answer 640 'u+x,g-w,o=r'
expect_stdout_eq "744" "640 with u+x,g-w,o=r becomes 744"

run_answer 444 'ug+w'
expect_stdout_eq "664" "444 with ug+w becomes 664"

finish
