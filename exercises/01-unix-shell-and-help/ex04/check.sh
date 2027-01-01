#!/usr/bin/env bash
# Checker for 01-unix-shell-and-help/ex04 — Name that machine
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 3 "output has exactly three lines"
expect_stdout_line 1 "kernel: $(uname -s)" "line 1 is 'kernel: ' followed by the kernel name from uname -s"
expect_stdout_line 2 "machine: $(uname -m)" "line 2 is 'machine: ' followed by the architecture from uname -m"
expect_stdout_line 3 "host: $(hostname)" "line 3 is 'host: ' followed by the host name from hostname"
finish
