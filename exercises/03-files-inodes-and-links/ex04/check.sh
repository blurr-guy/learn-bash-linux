#!/usr/bin/env bash
# Checker for 03-files-inodes-and-links/ex04 — Hard and soft, after the original is gone
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "links after deleting the original: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
same=payload
shortcut_alive=yes
shortcut_valid=no
same_same_inode=no
shortcut_now=revived

UBL_OUT
)" "links after deleting the original: stdout is exactly as specified"
expect_stderr_empty "links after deleting the original: nothing is written to stderr"
expect_file_eq 'orig.txt' "$(cat <<'UBL_FILE'
revived
UBL_FILE
)" "links after deleting the original: orig.txt has the expected content"
expect_file_eq 'same.txt' "$(cat <<'UBL_FILE'
payload
UBL_FILE
)" "links after deleting the original: same.txt has the expected content"
if [ -L "$CHECK_SCRATCH/shortcut.txt" ]; then
  pass "shortcut.txt is still a symbolic link"
else
  fail "shortcut.txt is not a symbolic link"
fi
if [ "$CHECK_SCRATCH/same.txt" -ef "$CHECK_SCRATCH/orig.txt" ]; then
  fail "orig.txt should NOT be the same inode as same.txt after recreation"
else
  pass "recreated orig.txt is a separate inode"
fi

finish
