#!/usr/bin/env bash
# Checker for 12-perl-for-text/ex06 — Join names and scores
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '1 Asha\n2 Bala\n10 Chan\n' > names.txt )
( cd "$CHECK_SCRATCH" && printf '1 10\n10 7\n1 5\n99 100\n' > scores.txt )
run_answer 'names.txt' 'scores.txt'
expect_exit 0 "join with duplicates and an unknown id: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Asha 15
Bala 0
Chan 7

UBL_OUT
)" "join with duplicates and an unknown id: stdout is exactly as specified"
expect_stderr_empty "join with duplicates and an unknown id: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '3 Chandra\n1 Arjun\n' > n2.txt )
( cd "$CHECK_SCRATCH" && printf '' > s2.txt )
run_answer 'n2.txt' 's2.txt'
expect_exit 0 "empty scores file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Arjun 0
Chandra 0

UBL_OUT
)" "empty scores file: stdout is exactly as specified"
expect_stderr_empty "empty scores file: nothing is written to stderr"

run_answer 'only-one'
expect_exit 2 "usage error: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage error: stdout is exactly as specified"
expect_stderr_contains 'usage: join-scores.sh NAMES SCORES' "usage error: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '1 Asha\n' > n3.txt )
run_answer 'n3.txt' 'nope.txt'
expect_exit 1 "missing scores file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing scores file: stdout is exactly as specified"
expect_stderr_contains 'not a file: nope.txt' "missing scores file: stderr explains the problem"

finish
