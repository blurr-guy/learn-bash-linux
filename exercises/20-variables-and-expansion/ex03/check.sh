#!/usr/bin/env bash
# Checker for 20-variables-and-expansion/ex03 — Scope and export demonstration
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "no arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
child1=unset
child2=exported
child3=one-shot
parent=exported

UBL_OUT
)" "no arguments: stdout is exactly as specified"
expect_stderr_empty "no arguments: nothing is written to stderr"

run_answer 'x'
expect_exit 2 "arguments rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "arguments rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: scope-demo.sh' "arguments rejected: stderr explains the problem"

finish
