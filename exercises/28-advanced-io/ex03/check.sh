#!/usr/bin/env bash
# Checker for 28-advanced-io/ex03 — Copy a file through descriptors
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'one  two\n\tthree' > src.txt )
run_answer 'src.txt' 'dst.txt'
expect_exit 0 "copy with spaces and no final newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
copied=15

UBL_OUT
)" "copy with spaces and no final newline: stdout is exactly as specified"
expect_stderr_empty "copy with spaces and no final newline: nothing is written to stderr"
expect_file_eq 'dst.txt' "$(cat <<'UBL_FILE'
one  two
	three
UBL_FILE
)" "copy with spaces and no final newline: dst.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf '' > empty.txt )
run_answer 'empty.txt' 'empty.copy'
expect_exit 0 "empty source: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
copied=0

UBL_OUT
)" "empty source: stdout is exactly as specified"
expect_stderr_empty "empty source: nothing is written to stderr"
expect_file_eq 'empty.copy' "$(cat <<'UBL_FILE'

UBL_FILE
)" "empty source: empty.copy has the expected content"

run_answer 'ghost.txt' 'out.txt'
expect_exit 1 "missing source: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing source: stdout is exactly as specified"
expect_stderr_contains 'fd-copy.sh: cannot read: ghost.txt' "missing source: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'x\n' > src.txt && mkdir -p adir )
run_answer 'src.txt' 'adir'
expect_exit 1 "destination is directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "destination is directory: stdout is exactly as specified"
expect_stderr_contains 'fd-copy.sh: cannot write: adir' "destination is directory: stderr explains the problem"

run_answer 'src.txt' 'nodir/out.txt'
expect_exit 1 "missing destination directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing destination directory: stdout is exactly as specified"
expect_stderr_contains 'fd-copy.sh: cannot write: nodir/out.txt' "missing destination directory: stderr explains the problem"

run_answer 'only.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: fd-copy.sh SRC DST' "usage: stderr explains the problem"

finish
