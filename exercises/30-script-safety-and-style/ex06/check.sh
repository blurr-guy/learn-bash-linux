#!/usr/bin/env bash
# Checker for 30-script-safety-and-style/ex06 — Verified directory backup
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf src root && mkdir -p 'src/sub dir' src/.hidden && printf 'a\n' > src/a.txt && printf 'b\n' > 'src/sub dir/b file.txt' && printf 'c\n' > src/.hidden/c )
run_answer 'src' 'root' 'nightly'
expect_exit 0 "nested tree with hidden files and spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
backed-up=nightly files=3

UBL_OUT
)" "nested tree with hidden files and spaces: stdout is exactly as specified"
expect_stderr_empty "nested tree with hidden files and spaces: nothing is written to stderr"
expect_file_eq 'root/nightly/a.txt' "$(cat <<'UBL_FILE'
a

UBL_FILE
)" "nested tree with hidden files and spaces: root/nightly/a.txt has the expected content"
expect_file_eq 'root/nightly/sub dir/b file.txt' "$(cat <<'UBL_FILE'
b

UBL_FILE
)" "nested tree with hidden files and spaces: root/nightly/sub dir/b file.txt has the expected content"
expect_file_eq 'root/nightly/.hidden/c' "$(cat <<'UBL_FILE'
c

UBL_FILE
)" "nested tree with hidden files and spaces: root/nightly/.hidden/c has the expected content"

( cd "$CHECK_SCRATCH" && rm -rf src2 root2 && mkdir -p src2 && printf 'x\ny\n' > src2/one.txt && printf z > src2/two.txt )
run_answer 'src2' 'root2' 'v1.2-rc_1'
expect_exit 0 "label with dots dashes underscores: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
backed-up=v1.2-rc_1 files=2

UBL_OUT
)" "label with dots dashes underscores: stdout is exactly as specified"
expect_stderr_empty "label with dots dashes underscores: nothing is written to stderr"
expect_file_eq 'root2/v1.2-rc_1/one.txt' "$(cat <<'UBL_FILE'
x
y

UBL_FILE
)" "label with dots dashes underscores: root2/v1.2-rc_1/one.txt has the expected content"
expect_file_eq 'root2/v1.2-rc_1/two.txt' "$(cat <<'UBL_FILE'
z
UBL_FILE
)" "label with dots dashes underscores: root2/v1.2-rc_1/two.txt has the expected content"

( cd "$CHECK_SCRATCH" && rm -rf src3 root3 && mkdir -p src3 root3/nightly && printf 'new\n' > src3/new.txt && printf 'old\n' > root3/nightly/keep.txt )
run_answer 'src3' 'root3' 'nightly'
expect_exit 1 "existing label preserved: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "existing label preserved: stdout is exactly as specified"
expect_stderr_contains 'backup-tree.sh: already exists: root3/nightly' "existing label preserved: stderr explains the problem"
expect_file_missing 'root3/nightly/new.txt' "existing label preserved: root3/nightly/new.txt is not created"
expect_file_eq 'root3/nightly/keep.txt' "$(cat <<'UBL_FILE'
old

UBL_FILE
)" "existing label preserved: root3/nightly/keep.txt has the expected content"

( cd "$CHECK_SCRATCH" && rm -rf src4 root4 && mkdir -p src4 root4 )
run_answer 'src4' 'root4' 'zero'
expect_exit 0 "empty source still creates snapshot: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
backed-up=zero files=0

UBL_OUT
)" "empty source still creates snapshot: stdout is exactly as specified"
expect_stderr_empty "empty source still creates snapshot: nothing is written to stderr"
expect_file_exists 'root4/zero' "empty source still creates snapshot: root4/zero was created"

( cd "$CHECK_SCRATCH" && rm -rf src5 root5 && mkdir -p src5 root5 )
run_answer 'src5' 'root5' '../escape'
expect_exit 2 "path traversal label rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "path traversal label rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: backup-tree.sh SRC BACKUP_ROOT LABEL' "path traversal label rejected: stderr explains the problem"
expect_file_missing 'root5/escape' "path traversal label rejected: root5/escape is not created"
expect_file_missing 'escape' "path traversal label rejected: escape is not created"

( cd "$CHECK_SCRATCH" && rm -rf src6 root6 && mkdir -p src6 root6 )
run_answer 'src6' 'root6' '-bad'
expect_exit 2 "dash label rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "dash label rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: backup-tree.sh SRC BACKUP_ROOT LABEL' "dash label rejected: stderr explains the problem"

run_answer 'ghost' 'root' 'nightly'
expect_exit 1 "missing source: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing source: stdout is exactly as specified"
expect_stderr_contains 'backup-tree.sh: not a directory: ghost' "missing source: stderr explains the problem"

run_answer 'src' 'root'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: backup-tree.sh SRC BACKUP_ROOT LABEL' "usage: stderr explains the problem"

finish
