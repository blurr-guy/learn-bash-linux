#!/usr/bin/env bash
# Checker for 03-files-inodes-and-links/ex02 — Build, copy, move, remove
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "fresh directory: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
done

UBL_OUT
)" "fresh directory: stdout is exactly as specified"
expect_stderr_empty "fresh directory: nothing is written to stderr"
expect_file_missing 'work/src' "fresh directory: work/src is not created"
expect_file_missing 'work/src/notes.txt' "fresh directory: work/src/notes.txt is not created"
expect_file_missing 'work/src/notes.bak' "fresh directory: work/src/notes.bak is not created"
expect_file_eq 'work/copy/notes.txt' "$(cat <<'UBL_FILE'
alpha
UBL_FILE
)" "fresh directory: work/copy/notes.txt has the expected content"
expect_file_eq 'work/copy/notes.bak' "$(cat <<'UBL_FILE'
alpha
UBL_FILE
)" "fresh directory: work/copy/notes.bak has the expected content"
expect_file_eq 'work/empty/notes.bak' "$(cat <<'UBL_FILE'
alpha
UBL_FILE
)" "fresh directory: work/empty/notes.bak has the expected content"
expect_file_exists 'work' "fresh directory: work was created"
expect_file_exists 'work/empty' "fresh directory: work/empty was created"

( cd "$CHECK_SCRATCH" && mkdir -p work && echo keep > work/keep.txt )
run_answer "$@"
expect_exit 1 "refuses to clobber existing work: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "refuses to clobber existing work: stdout is exactly as specified"
expect_stderr_contains 'already exists' "refuses to clobber existing work: stderr explains the problem"
expect_file_eq 'work/keep.txt' "$(cat <<'UBL_FILE'
keep
UBL_FILE
)" "refuses to clobber existing work: work/keep.txt has the expected content"

finish
