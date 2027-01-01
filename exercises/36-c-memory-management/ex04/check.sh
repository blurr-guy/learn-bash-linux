#!/usr/bin/env bash
# Checker for 36-c-memory-management/ex04 — Dynamic vector report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && cat > items.txt <<'EOF'
# inventory
widget 12
Alpha 5

bolt -3
EOF
 )
run_answer 'items.txt'
expect_exit 0 "sorted entries with comments blanks and negative: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
item Alpha value=5
item bolt value=-3
item widget value=12
count=3 total=14

UBL_OUT
)" "sorted entries with comments blanks and negative: stdout is exactly as specified"
expect_stderr_empty "sorted entries with comments blanks and negative: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'z_item 2\r\nA-1 7\r\n' > crlf.txt )
run_answer 'crlf.txt'
expect_exit 0 "CRLF and punctuation names: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
item A-1 value=7
item z_item value=2
count=2 total=9

UBL_OUT
)" "CRLF and punctuation names: stdout is exactly as specified"
expect_stderr_empty "CRLF and punctuation names: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# nothing\n\n' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "empty comments only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0 total=0

UBL_OUT
)" "empty comments only: stdout is exactly as specified"
expect_stderr_empty "empty comments only: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# header\nwidget 12\nbroken\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "bad missing value reports physical line: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad missing value reports physical line: stdout is exactly as specified"
expect_stderr_contains 'vector-report.sh: bad line 3: broken' "bad missing value reports physical line: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'widget 12 extra\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "bad extra field: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad extra field: stdout is exactly as specified"
expect_stderr_contains 'vector-report.sh: bad line 1: widget 12 extra' "bad extra field: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'bad!name 5\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "bad name characters: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad name characters: stdout is exactly as specified"
expect_stderr_contains 'vector-report.sh: bad line 1: bad!name 5' "bad name characters: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'widget nope\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "non numeric value: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non numeric value: stdout is exactly as specified"
expect_stderr_contains 'vector-report.sh: bad line 1: widget nope' "non numeric value: stderr explains the problem"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'vector-report.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

( cd "$CHECK_SCRATCH" && mkdir -p adir )
run_answer 'adir'
expect_exit 1 "directory cannot be read: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory cannot be read: stdout is exactly as specified"
expect_stderr_contains 'vector-report.sh: cannot read: adir' "directory cannot be read: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: vector-report.sh FILE' "usage: stderr explains the problem"

finish
