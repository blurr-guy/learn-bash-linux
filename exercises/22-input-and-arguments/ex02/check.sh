#!/usr/bin/env bash
# Checker for 22-input-and-arguments/ex02 — Sum scores from a file
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '# lab scores\n\nalice 30\n  bob\t25\ncarol 40\n' > scores.txt )
run_answer 'scores.txt'
expect_exit 0 "scores with comments and blanks: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
name=alice score=30
name=bob score=25
name=carol score=40
count=3 total=95

UBL_OUT
)" "scores with comments and blanks: stdout is exactly as specified"
expect_stderr_empty "scores with comments and blanks: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'zero 0\npad 008\n' > z.txt )
run_answer 'z.txt'
expect_exit 0 "leading zero score and zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
name=zero score=0
name=pad score=008
count=2 total=8

UBL_OUT
)" "leading zero score and zero: stdout is exactly as specified"
expect_stderr_empty "leading zero score and zero: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '  # nothing\n\n' > c.txt )
run_answer 'c.txt'
expect_exit 0 "only comments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0 total=0

UBL_OUT
)" "only comments: stdout is exactly as specified"
expect_stderr_empty "only comments: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '# header\nalice 30\nbad 3x\n' > bad1.txt )
run_answer 'bad1.txt'
expect_exit 1 "non-digit score is bad line: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'
name=alice score=30

UBL_OUT
)" "non-digit score is bad line: stdout is exactly as specified"
expect_stderr_contains 'field-sum.sh: bad line 3: bad 3x' "non-digit score is bad line: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '\n\nalice 30 extra\n' > bad2.txt )
run_answer 'bad2.txt'
expect_exit 1 "extra field is bad line: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "extra field is bad line: stdout is exactly as specified"
expect_stderr_contains 'field-sum.sh: bad line 3: alice 30 extra' "extra field is bad line: stderr explains the problem"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'field-sum.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: field-sum.sh FILE' "usage: stderr explains the problem"

finish
