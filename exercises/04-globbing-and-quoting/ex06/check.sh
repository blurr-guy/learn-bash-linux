#!/usr/bin/env bash
# Checker for 04-globbing-and-quoting/ex06 — Rename an extension recursively without clobbering
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p tree/sub && printf a > tree/a.tmp && printf c > tree/c.txt && printf b > 'tree/sub/b file.tmp' && printf d > tree/sub/d.tmp )
run_answer 'tree' 'tmp' 'bak'
expect_exit 0 "recursive rename with spaces and non-matching files: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
renamed tree/a.tmp -> tree/a.bak
renamed tree/sub/b file.tmp -> tree/sub/b file.bak
renamed tree/sub/d.tmp -> tree/sub/d.bak
renamed=3 skipped=0

UBL_OUT
)" "recursive rename with spaces and non-matching files: stdout is exactly as specified"
expect_stderr_empty "recursive rename with spaces and non-matching files: nothing is written to stderr"
expect_file_missing 'tree/a.tmp' "recursive rename with spaces and non-matching files: tree/a.tmp is not created"
expect_file_missing 'tree/sub/b file.tmp' "recursive rename with spaces and non-matching files: tree/sub/b file.tmp is not created"
expect_file_missing 'tree/sub/d.tmp' "recursive rename with spaces and non-matching files: tree/sub/d.tmp is not created"
expect_file_eq 'tree/a.bak' "$(cat <<'UBL_FILE'
a
UBL_FILE
)" "recursive rename with spaces and non-matching files: tree/a.bak has the expected content"
expect_file_eq 'tree/c.txt' "$(cat <<'UBL_FILE'
c
UBL_FILE
)" "recursive rename with spaces and non-matching files: tree/c.txt has the expected content"
expect_file_eq 'tree/sub/b file.bak' "$(cat <<'UBL_FILE'
b
UBL_FILE
)" "recursive rename with spaces and non-matching files: tree/sub/b file.bak has the expected content"
expect_file_eq 'tree/sub/d.bak' "$(cat <<'UBL_FILE'
d
UBL_FILE
)" "recursive rename with spaces and non-matching files: tree/sub/d.bak has the expected content"

( cd "$CHECK_SCRATCH" && mkdir -p clash && printf old > clash/x.tmp && printf existing > clash/x.log )
run_answer 'clash' 'tmp' 'log'
expect_exit 0 "collision is skipped and reported on stderr: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
renamed=0 skipped=1

UBL_OUT
)" "collision is skipped and reported on stderr: stdout is exactly as specified"
expect_stderr_contains 'skip clash/x.tmp: clash/x.log exists' "collision is skipped and reported on stderr: stderr explains the problem"
expect_file_eq 'clash/x.tmp' "$(cat <<'UBL_FILE'
old
UBL_FILE
)" "collision is skipped and reported on stderr: clash/x.tmp has the expected content"
expect_file_eq 'clash/x.log' "$(cat <<'UBL_FILE'
existing
UBL_FILE
)" "collision is skipped and reported on stderr: clash/x.log has the expected content"

run_answer 'clash' 'tmp' 'a/b'
expect_exit 2 "bad extension: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad extension: stdout is exactly as specified"
expect_stderr_contains 'bad extension: a/b' "bad extension: stderr explains the problem"

run_answer 'ghost' 'tmp' 'bak'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'not a directory: ghost' "missing directory: stderr explains the problem"

run_answer 'clash'
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: rename-ext.sh DIR OLDEXT NEWEXT' "wrong usage: stderr explains the problem"

finish
