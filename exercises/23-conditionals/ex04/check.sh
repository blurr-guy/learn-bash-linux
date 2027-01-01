#!/usr/bin/env bash
# Checker for 23-conditionals/ex04 — Filename extension dispatch
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'src/Tool.SH'
expect_exit 0 "directory and uppercase extension: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
tool.sh shell

UBL_OUT
)" "directory and uppercase extension: stdout is exactly as specified"
expect_stderr_empty "directory and uppercase extension: nothing is written to stderr"

run_answer 'archive.tar.GZ'
expect_exit 0 "multiple dots use last: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
archive.tar.gz unknown

UBL_OUT
)" "multiple dots use last: stdout is exactly as specified"
expect_stderr_empty "multiple dots use last: nothing is written to stderr"

run_answer '.bashrc'
expect_exit 0 "leading dot no extension: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
.bashrc unknown

UBL_OUT
)" "leading dot no extension: stdout is exactly as specified"
expect_stderr_empty "leading dot no extension: nothing is written to stderr"

run_answer 'cfg/.env.PY'
expect_exit 0 "leading dot with later dot: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
.env.py python

UBL_OUT
)" "leading dot with later dot: stdout is exactly as specified"
expect_stderr_empty "leading dot with later dot: nothing is written to stderr"

run_answer 'README'
expect_exit 0 "no extension: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
readme unknown

UBL_OUT
)" "no extension: stdout is exactly as specified"
expect_stderr_empty "no extension: nothing is written to stderr"

run_answer ''
expect_exit 2 "empty arg: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty arg: stdout is exactly as specified"
expect_stderr_contains 'usage: dispatch.sh FILENAME' "empty arg: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: dispatch.sh FILENAME' "usage: stderr explains the problem"

finish
