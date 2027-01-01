#!/usr/bin/env bash
# Checker for 04-globbing-and-quoting/ex04 — Preview a glob cleanup
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p 'work dir/sub.tmp' && printf a > 'work dir/a b.tmp' && printf c > 'work dir/c.tmp' && printf k > 'work dir/keep.log' )
run_answer 'work dir' 'tmp'
expect_exit 0 "regular matches with spaces, directory skipped: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
would remove work dir/a b.tmp
would remove work dir/c.tmp

UBL_OUT
)" "regular matches with spaces, directory skipped: stdout is exactly as specified"
expect_stderr_empty "regular matches with spaces, directory skipped: nothing is written to stderr"
expect_file_eq 'work dir/a b.tmp' "$(cat <<'UBL_FILE'
a
UBL_FILE
)" "regular matches with spaces, directory skipped: work dir/a b.tmp has the expected content"
expect_file_eq 'work dir/c.tmp' "$(cat <<'UBL_FILE'
c
UBL_FILE
)" "regular matches with spaces, directory skipped: work dir/c.tmp has the expected content"
expect_file_eq 'work dir/keep.log' "$(cat <<'UBL_FILE'
k
UBL_FILE
)" "regular matches with spaces, directory skipped: work dir/keep.log has the expected content"
expect_file_exists 'work dir/sub.tmp' "regular matches with spaces, directory skipped: work dir/sub.tmp was created"

( cd "$CHECK_SCRATCH" && mkdir -p empty-dir && printf x > empty-dir/keep.log )
run_answer 'empty-dir' 'tmp'
expect_exit 0 "no matching files: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
no matches

UBL_OUT
)" "no matching files: stdout is exactly as specified"
expect_stderr_empty "no matching files: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p onlydir/thing.tmp )
run_answer 'onlydir' 'tmp'
expect_exit 0 "only a directory matches: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
no matches

UBL_OUT
)" "only a directory matches: stdout is exactly as specified"
expect_stderr_empty "only a directory matches: nothing is written to stderr"

run_answer 'work dir' 'a/b'
expect_exit 2 "bad extension: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad extension: stdout is exactly as specified"
expect_stderr_contains 'bad extension: a/b' "bad extension: stderr explains the problem"

run_answer 'ghost-dir' 'tmp'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'not a directory: ghost-dir' "missing directory: stderr explains the problem"

run_answer 'only'
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: preview.sh DIR EXT' "wrong usage: stderr explains the problem"

finish
