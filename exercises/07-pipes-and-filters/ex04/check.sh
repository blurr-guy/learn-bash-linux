#!/usr/bin/env bash
# Checker for 07-pipes-and-filters/ex04 — Top N words from a file or stdin
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '3' <<'UBL_IN'
b a c a b a d
UBL_IN
expect_exit 0 "top three from stdin: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1. a 3
2. b 2
3. c 1

UBL_OUT
)" "top three from stdin: stdout is exactly as specified"
expect_stderr_empty "top three from stdin: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'red blue red green blue red\n' > words.txt )
run_answer '2' 'words.txt'
expect_exit 0 "top two from a file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1. red 3
2. blue 2

UBL_OUT
)" "top two from a file: stdout is exactly as specified"
expect_stderr_empty "top two from a file: nothing is written to stderr"

run_answer '10' <<'UBL_IN'
z z a
UBL_IN
expect_exit 0 "N larger than distinct words: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1. z 2
2. a 1

UBL_OUT
)" "N larger than distinct words: stdout is exactly as specified"
expect_stderr_empty "N larger than distinct words: nothing is written to stderr"

run_answer '2' <<'UBL_IN'
b a b a
UBL_IN
expect_exit 0 "tie broken alphabetically: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1. a 2
2. b 2

UBL_OUT
)" "tie broken alphabetically: stdout is exactly as specified"
expect_stderr_empty "tie broken alphabetically: nothing is written to stderr"

run_answer '2' 'nope.txt'
expect_exit 1 "unreadable file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unreadable file: stdout is exactly as specified"
expect_stderr_contains 'cannot read: nope.txt' "unreadable file: stderr explains the problem"

run_answer '0' <<'UBL_IN'
a
UBL_IN
expect_exit 2 "bad N: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad N: stdout is exactly as specified"
expect_stderr_contains 'usage: top-words.sh N [FILE]' "bad N: stderr explains the problem"

run_answer '2' 'a.txt' 'extra'
expect_exit 2 "too many arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too many arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: top-words.sh N [FILE]' "too many arguments: stderr explains the problem"

finish
