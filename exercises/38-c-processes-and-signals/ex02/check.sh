#!/usr/bin/env bash
# Checker for 38-c-processes-and-signals/ex02 — Exec status reporter
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'printf' 'hi\n'
expect_exit 0 "printf command: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hi
exit=0

UBL_OUT
)" "printf command: stdout is exactly as specified"
expect_stderr_empty "printf command: nothing is written to stderr"

run_answer 'sh' '-c' 'exit 5'
expect_exit 0 "shell script exits five: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
exit=5

UBL_OUT
)" "shell script exits five: stdout is exactly as specified"
expect_stderr_empty "shell script exits five: nothing is written to stderr"

run_answer 'sh' '-c' 'echo zero; exit 0'
expect_exit 0 "shell script echoes and exits zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
zero
exit=0

UBL_OUT
)" "shell script echoes and exits zero: stdout is exactly as specified"
expect_stderr_empty "shell script echoes and exits zero: nothing is written to stderr"

run_answer 'printf' '[%s]' 'two words'
expect_exit 0 "arguments with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
[two words]exit=0

UBL_OUT
)" "arguments with spaces: stdout is exactly as specified"
expect_stderr_empty "arguments with spaces: nothing is written to stderr"

run_answer 'python3' '-c' 'import os, signal; os.kill(os.getpid(), signal.SIGTERM)'
expect_exit 0 "killed by SIGTERM: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
signal=15

UBL_OUT
)" "killed by SIGTERM: stdout is exactly as specified"
expect_stderr_empty "killed by SIGTERM: nothing is written to stderr"

run_answer 'no-such-command-xyz'
expect_exit 0 "missing command reports 127: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
exit=127

UBL_OUT
)" "missing command reports 127: stdout is exactly as specified"
expect_stderr_contains 'exec-report.sh: cannot run: no-such-command-xyz' "missing command reports 127: stderr explains the problem"

run_answer ''
expect_exit 2 "empty command rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty command rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: exec-report.sh CMD [ARG...]' "empty command rejected: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: exec-report.sh CMD [ARG...]' "usage: stderr explains the problem"

finish
