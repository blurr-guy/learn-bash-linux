#!/usr/bin/env bash
# Checker for 21-parameter-expansion/ex01 — Path parts with parameter expansion
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '/usr/local/bin/tool'
expect_exit 0 "absolute path: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=/usr/local/bin
base=tool
stem=tool

UBL_OUT
)" "absolute path: stdout is exactly as specified"
expect_stderr_empty "absolute path: nothing is written to stderr"

run_answer 'docs/notes.md'
expect_exit 0 "relative path with extension: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=docs
base=notes.md
stem=notes

UBL_OUT
)" "relative path with extension: stdout is exactly as specified"
expect_stderr_empty "relative path with extension: nothing is written to stderr"

run_answer 'archive.tar.gz'
expect_exit 0 "no slash and double extension: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=.
base=archive.tar.gz
stem=archive.tar

UBL_OUT
)" "no slash and double extension: stdout is exactly as specified"
expect_stderr_empty "no slash and double extension: nothing is written to stderr"

run_answer '/fstab'
expect_exit 0 "file directly under root: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=/
base=fstab
stem=fstab

UBL_OUT
)" "file directly under root: stdout is exactly as specified"
expect_stderr_empty "file directly under root: nothing is written to stderr"

run_answer 'script'
expect_exit 0 "no extension: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
dir=.
base=script
stem=script

UBL_OUT
)" "no extension: stdout is exactly as specified"
expect_stderr_empty "no extension: nothing is written to stderr"

run_answer ''
expect_exit 2 "empty path: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty path: stdout is exactly as specified"
expect_stderr_contains 'usage: path-parts.sh PATH' "empty path: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: path-parts.sh PATH' "usage: stderr explains the problem"

finish
