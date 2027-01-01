#!/usr/bin/env bash
# Checker for 16-path-environment-and-packages/ex03 — Classify command names
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'echo' 'if' 'ls' 'no_such_name_xyz'
expect_exit 0 "mixed names: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
echo builtin
if keyword
ls file
no_such_name_xyz missing
missing=1

UBL_OUT
)" "mixed names: stdout is exactly as specified"
expect_stderr_empty "mixed names: nothing is written to stderr"

run_answer 'printf' 'cd'
expect_exit 0 "all found: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
printf builtin
cd builtin
missing=0

UBL_OUT
)" "all found: stdout is exactly as specified"
expect_stderr_empty "all found: nothing is written to stderr"

run_answer 'nope_one' 'nope_two'
expect_exit 0 "plural missing: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
nope_one missing
nope_two missing
missing=2

UBL_OUT
)" "plural missing: stdout is exactly as specified"
expect_stderr_empty "plural missing: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "no arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: resolve.sh NAME...' "no arguments: stderr explains the problem"

finish
