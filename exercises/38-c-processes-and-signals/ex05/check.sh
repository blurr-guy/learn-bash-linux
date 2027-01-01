#!/usr/bin/env bash
# Checker for 38-c-processes-and-signals/ex05 — Graceful child stop
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "graceful stop handshake: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ready=1
handled=1
child-status=0

UBL_OUT
)" "graceful stop handshake: stdout is exactly as specified"
expect_stderr_empty "graceful stop handshake: nothing is written to stderr"

run_answer 'extra'
expect_exit 2 "argument rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "argument rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: graceful-stop.sh' "argument rejected: stderr explains the problem"

finish
