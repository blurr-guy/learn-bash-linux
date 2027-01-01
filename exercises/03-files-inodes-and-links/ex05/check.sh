#!/usr/bin/env bash
# Checker for 03-files-inodes-and-links/ex05 — Safe cleanup of temporary files
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p 'tree/a b' tree/cache tree/keep && printf x > 'tree/a b/one.tmp' && printf x > tree/cache/two.tmp && printf y > tree/keep/data.txt && printf x > tree/top.tmp && ln -s 'tree/a b/one.tmp' tree/link.tmp )
run_answer 'tree'
expect_exit 0 "dry run leaves everything in place: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
would remove tree/a b/one.tmp
would remove tree/cache/two.tmp
would remove tree/top.tmp
would rmdir tree/cache
would rmdir tree/a b

UBL_OUT
)" "dry run leaves everything in place: stdout is exactly as specified"
expect_stderr_empty "dry run leaves everything in place: nothing is written to stderr"
expect_file_eq 'tree/a b/one.tmp' "$(cat <<'UBL_FILE'
x
UBL_FILE
)" "dry run leaves everything in place: tree/a b/one.tmp has the expected content"
expect_file_eq 'tree/cache/two.tmp' "$(cat <<'UBL_FILE'
x
UBL_FILE
)" "dry run leaves everything in place: tree/cache/two.tmp has the expected content"
expect_file_eq 'tree/keep/data.txt' "$(cat <<'UBL_FILE'
y
UBL_FILE
)" "dry run leaves everything in place: tree/keep/data.txt has the expected content"
expect_file_eq 'tree/top.tmp' "$(cat <<'UBL_FILE'
x
UBL_FILE
)" "dry run leaves everything in place: tree/top.tmp has the expected content"

run_answer 'fakefs/tmp'
expect_exit 0 "fixture tree has only its temp files and empty directory reported: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
would remove fakefs/tmp/cache/a.tmp
would remove fakefs/tmp/cache/b.tmp
would remove fakefs/tmp/scratch.tmp
would rmdir fakefs/tmp/cache/empty

UBL_OUT
)" "fixture tree has only its temp files and empty directory reported: stdout is exactly as specified"
expect_stderr_empty "fixture tree has only its temp files and empty directory reported: nothing is written to stderr"
expect_file_eq 'fakefs/tmp/cache/a.tmp' "$(cat <<'UBL_FILE'
cache a

UBL_FILE
)" "fixture tree has only its temp files and empty directory reported: fakefs/tmp/cache/a.tmp has the expected content"
expect_file_eq 'fakefs/tmp/scratch.tmp' "$(cat <<'UBL_FILE'
scratch

UBL_FILE
)" "fixture tree has only its temp files and empty directory reported: fakefs/tmp/scratch.tmp has the expected content"

( cd "$CHECK_SCRATCH" && mkdir -p 'tree/a b' tree/cache tree/keep && printf x > 'tree/a b/one.tmp' && printf x > tree/cache/two.tmp && printf y > tree/keep/data.txt && printf x > tree/top.tmp && ln -s 'tree/a b/one.tmp' tree/link.tmp )
run_answer '--apply' 'tree'
expect_exit 0 "apply removes only temp files and emptied directories: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
removed tree/a b/one.tmp
removed tree/cache/two.tmp
removed tree/top.tmp
rmdir tree/cache
rmdir tree/a b

UBL_OUT
)" "apply removes only temp files and emptied directories: stdout is exactly as specified"
expect_stderr_empty "apply removes only temp files and emptied directories: nothing is written to stderr"
expect_file_missing 'tree/a b' "apply removes only temp files and emptied directories: tree/a b is not created"
expect_file_missing 'tree/cache' "apply removes only temp files and emptied directories: tree/cache is not created"
expect_file_missing 'tree/top.tmp' "apply removes only temp files and emptied directories: tree/top.tmp is not created"
expect_file_eq 'tree/keep/data.txt' "$(cat <<'UBL_FILE'
y
UBL_FILE
)" "apply removes only temp files and emptied directories: tree/keep/data.txt has the expected content"
if run_in_scratch test -L tree/link.tmp; then
  pass "apply removes only temp files and emptied directories: tree/link.tmp symlink was kept"
else
  fail "apply removes only temp files and emptied directories: tree/link.tmp symlink was kept"
fi

run_answer '--apply' 'nope'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'not a directory: nope' "missing directory: stderr explains the problem"

run_answer '--force' 'x'
expect_exit 2 "bad usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad usage: stdout is exactly as specified"
expect_stderr_contains 'usage: cleanup.sh' "bad usage: stderr explains the problem"

finish
