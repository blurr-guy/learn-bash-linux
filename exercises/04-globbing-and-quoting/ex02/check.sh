#!/usr/bin/env bash
# Checker for 04-globbing-and-quoting/ex02 — Create a year of month directories
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'logs' '2025'
expect_exit 0 "twelve month directories: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
logs/2025-01
logs/2025-02
logs/2025-03
logs/2025-04
logs/2025-05
logs/2025-06
logs/2025-07
logs/2025-08
logs/2025-09
logs/2025-10
logs/2025-11
logs/2025-12

UBL_OUT
)" "twelve month directories: stdout is exactly as specified"
expect_stderr_empty "twelve month directories: nothing is written to stderr"
expect_file_exists 'logs/2025-01' "twelve month directories: logs/2025-01 was created"
expect_file_exists 'logs/2025-06' "twelve month directories: logs/2025-06 was created"
expect_file_exists 'logs/2025-12' "twelve month directories: logs/2025-12 was created"

run_answer 'out dir/2026' '2026'
expect_exit 0 "nested path with spaces: exits with status 0"
expect_stdout_contains 'out dir/2026/2026-01' "nested path with spaces: stdout mentions out dir/2026/2026-01"
expect_stdout_contains 'out dir/2026/2026-12' "nested path with spaces: stdout mentions out dir/2026/2026-12"
expect_stdout_lines 12 "nested path with spaces: output has 12 line(s)"
expect_stderr_empty "nested path with spaces: nothing is written to stderr"
expect_file_exists 'out dir/2026/2026-01' "nested path with spaces: out dir/2026/2026-01 was created"
expect_file_exists 'out dir/2026/2026-12' "nested path with spaces: out dir/2026/2026-12 was created"

run_answer 'bad' '25'
expect_exit 2 "bad year creates nothing: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad year creates nothing: stdout is exactly as specified"
expect_stderr_contains 'bad year: 25' "bad year creates nothing: stderr explains the problem"
expect_file_missing 'bad' "bad year creates nothing: bad is not created"

run_answer 'only'
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: year-dirs.sh BASE YEAR' "wrong usage: stderr explains the problem"

finish
