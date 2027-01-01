#!/usr/bin/env bash
# Checker for 13-processes-and-jobs/ex06 — Retry a command until it succeeds
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '3' 'bash' '-c' 'exit 0'
expect_exit 0 "succeeds first try: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ok attempt=1

UBL_OUT
)" "succeeds first try: stdout is exactly as specified"
expect_stderr_empty "succeeds first try: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -f count.txt )
run_answer '4' 'bash' '-c' 'n=$(cat count.txt 2>/dev/null || echo 0); n=$((n+1)); echo $n > count.txt; [ $n -ge 3 ]'
expect_exit 0 "fails then succeeds on third: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
attempt=1 failed status=1
attempt=2 failed status=1
ok attempt=3

UBL_OUT
)" "fails then succeeds on third: stdout is exactly as specified"
expect_stderr_empty "fails then succeeds on third: nothing is written to stderr"

run_answer '2' 'bash' '-c' 'exit 7'
expect_exit 7 "gives up after max and preserves status: exits with status 7"
expect_stdout_eq "$(cat <<'UBL_OUT'
attempt=1 failed status=7
attempt=2 failed status=7
gave-up attempts=2

UBL_OUT
)" "gives up after max and preserves status: stdout is exactly as specified"
expect_stderr_empty "gives up after max and preserves status: nothing is written to stderr"

run_answer '1' 'definitely_no_such_command_xyz'
expect_exit 127 "missing command runs as failed 127: exits with status 127"
expect_stdout_eq "$(cat <<'UBL_OUT'
attempt=1 failed status=127
gave-up attempts=1

UBL_OUT
)" "missing command runs as failed 127: stdout is exactly as specified"
expect_stderr_contains 'definitely_no_such_command_xyz' "missing command runs as failed 127: stderr explains the problem"

run_answer '0' 'true'
expect_exit 2 "zero max is usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "zero max is usage: stdout is exactly as specified"
expect_stderr_contains 'usage: retry.sh MAX COMMAND...' "zero max is usage: stderr explains the problem"

run_answer '3'
expect_exit 2 "no command is usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no command is usage: stdout is exactly as specified"
expect_stderr_contains 'usage: retry.sh MAX COMMAND...' "no command is usage: stderr explains the problem"

finish
