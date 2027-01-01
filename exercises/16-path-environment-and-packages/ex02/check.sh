#!/usr/bin/env bash
# Checker for 16-path-environment-and-packages/ex02 — Export versus shell variable
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'LAB_GREET' 'hello'
expect_exit 0 "simple value: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
exported=hello
child=hello
local=unset
after=unset

UBL_OUT
)" "simple value: stdout is exactly as specified"
expect_stderr_empty "simple value: nothing is written to stderr"

run_answer 'LAB_MSG' 'a b * ? [x]'
expect_exit 0 "spaces and special characters preserved: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
exported=a b * ? [x]
child=a b * ? [x]
local=unset
after=unset

UBL_OUT
)" "spaces and special characters preserved: stdout is exactly as specified"
expect_stderr_empty "spaces and special characters preserved: nothing is written to stderr"

run_answer '1BAD' 'x'
expect_exit 2 "bad name: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad name: stdout is exactly as specified"
expect_stderr_contains 'export-demo.sh: bad name: 1BAD' "bad name: stderr explains the problem"

run_answer 'ONLY'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: export-demo.sh NAME VALUE' "usage: stderr explains the problem"

finish
