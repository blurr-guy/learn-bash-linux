#!/usr/bin/env bash
# Checker for 24-loops/ex04 — Find matching lines
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'alpha beta\n  alpha  \ngamma\nalpha last' > f.txt )
run_answer 'alpha' 'f.txt'
expect_exit 0 "literal pattern with spaces and no final newline: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1:alpha beta
2:  alpha  
4:alpha last

UBL_OUT
)" "literal pattern with spaces and no final newline: stdout is exactly as specified"
expect_stderr_empty "literal pattern with spaces and no final newline: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'a.c\nabc\nx.txt\n.txt\n' > f.txt )
run_answer '.txt' 'f.txt'
expect_exit 0 "regex characters are literal: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
3:x.txt
4:.txt

UBL_OUT
)" "regex characters are literal: stdout is exactly as specified"
expect_stderr_empty "regex characters are literal: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'one\n\ntwo\n' > g.txt )
run_answer '' 'g.txt'
expect_exit 0 "empty pattern matches all: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
1:one
2:
3:two

UBL_OUT
)" "empty pattern matches all: stdout is exactly as specified"
expect_stderr_empty "empty pattern matches all: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'abc\ndef\n' > h.txt )
run_answer 'zzz' 'h.txt'
expect_exit 1 "no match exits 1: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no match exits 1: stdout is exactly as specified"
expect_stderr_empty "no match exits 1: nothing is written to stderr"

run_answer 'x' 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'find-lines.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer 'x'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: find-lines.sh PATTERN FILE' "usage: stderr explains the problem"

finish
