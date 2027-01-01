#!/usr/bin/env bash
# Checker for 25-arrays/ex05 — Word frequency report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'Bash bash awk\nawk cut\nbash sed\n' > words.txt )
run_answer 'words.txt'
expect_exit 0 "ordering and case folding: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
bash 3
awk 2
cut 1
sed 1
total=4

UBL_OUT
)" "ordering and case folding: stdout is exactly as specified"
expect_stderr_empty "ordering and case folding: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Hi, hi HI.\nend hi,' > p.txt )
run_answer 'p.txt'
expect_exit 0 "punctuation and no trailing newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hi, 2
end 1
hi 1
hi. 1
total=4

UBL_OUT
)" "punctuation and no trailing newline: stdout is exactly as specified"
expect_stderr_empty "punctuation and no trailing newline: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > e.txt )
run_answer 'e.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'word-freq.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: word-freq.sh FILE' "usage: stderr explains the problem"

finish
