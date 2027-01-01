#!/usr/bin/env bash
# Checker for 09-regular-expressions/ex03 — Valid usernames from a file
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'alice\nbob\nBadname\n1user\nab_cd_12\ntoolongname\n' > users.txt )
run_answer 'users.txt'
expect_exit 0 "filters valid usernames: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alice
bob
ab_cd_12

UBL_OUT
)" "filters valid usernames: stdout is exactly as specified"
expect_stderr_empty "filters valid usernames: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'A1\n' > none.txt )
run_answer 'none.txt'
expect_exit 0 "no matches still succeeds: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no matches still succeeds: stdout is exactly as specified"
expect_stderr_empty "no matches still succeeds: nothing is written to stderr"

run_answer 'nope.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: nope.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: valid-users.sh FILE' "usage: stderr explains the problem"

finish
