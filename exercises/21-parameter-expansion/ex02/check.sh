#!/usr/bin/env bash
# Checker for 21-parameter-expansion/ex02 — Slug generator
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'Hello World'
expect_exit 0 "two words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
slug=hello-world
length=11

UBL_OUT
)" "two words: stdout is exactly as specified"
expect_stderr_empty "two words: nothing is written to stderr"

run_answer '  Unix   Bash__Lab  '
expect_exit 0 "padded mixed separators: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
slug=unix-bash-lab
length=13

UBL_OUT
)" "padded mixed separators: stdout is exactly as specified"
expect_stderr_empty "padded mixed separators: nothing is written to stderr"

run_answer 'A--B'
expect_exit 0 "existing hyphens collapse: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
slug=a-b
length=3

UBL_OUT
)" "existing hyphens collapse: stdout is exactly as specified"
expect_stderr_empty "existing hyphens collapse: nothing is written to stderr"

run_answer 'C++ & Go!'
expect_exit 0 "punctuation preserved: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
slug=c++-&-go!
length=9

UBL_OUT
)" "punctuation preserved: stdout is exactly as specified"
expect_stderr_empty "punctuation preserved: nothing is written to stderr"

run_answer ''
expect_exit 0 "empty text: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
slug=
length=0

UBL_OUT
)" "empty text: stdout is exactly as specified"
expect_stderr_empty "empty text: nothing is written to stderr"

run_answer ' _ - '
expect_exit 0 "only separators: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
slug=
length=0

UBL_OUT
)" "only separators: stdout is exactly as specified"
expect_stderr_empty "only separators: nothing is written to stderr"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: slug.sh TEXT' "usage: stderr explains the problem"

finish
