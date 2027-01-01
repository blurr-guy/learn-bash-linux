#!/usr/bin/env bash
# Checker for 31-real-data-csv-logs-json/ex02 — CSV threshold filter
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'id,name,score\n1,Ada,90\n2,Bob,75\n3,Cy,90\n4,Dan,80\n' > s.csv )
run_answer 's.csv' '90'
expect_exit 0 "threshold keeps ties and order: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
id,name,score
1,Ada,90
3,Cy,90

UBL_OUT
)" "threshold keeps ties and order: stdout is exactly as specified"
expect_stderr_empty "threshold keeps ties and order: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'id,name,score\n1,Ada,70\n' > s.csv )
run_answer 's.csv' '80'
expect_exit 0 "no matches prints header only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
id,name,score

UBL_OUT
)" "no matches prints header only: stdout is exactly as specified"
expect_stderr_empty "no matches prints header only: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'id,name,score\r\n1,Ada Lovelace,80\r\n2,Bob,079\r\n' > crlf.csv )
run_answer 'crlf.csv' '080'
expect_exit 0 "CRLF and leading zero threshold: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
id,name,score
1,Ada Lovelace,80

UBL_OUT
)" "CRLF and leading zero threshold: stdout is exactly as specified"
expect_stderr_empty "CRLF and leading zero threshold: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'id,name,score\n1,Zed,0\n2,Ada,5\n' > z.csv )
run_answer 'z.csv' '0'
expect_exit 0 "threshold zero keeps all: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
id,name,score
1,Zed,0
2,Ada,5

UBL_OUT
)" "threshold zero keeps all: stdout is exactly as specified"
expect_stderr_empty "threshold zero keeps all: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'id,name,score\n1,Ada,90\n' > s.csv )
run_answer 's.csv' '101'
expect_exit 2 "out of range threshold: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "out of range threshold: stdout is exactly as specified"
expect_stderr_contains 'usage: csv-filter.sh FILE MIN' "out of range threshold: stderr explains the problem"

run_answer 'ghost.csv' '50'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'csv-filter.sh: cannot read: ghost.csv' "missing file: stderr explains the problem"

run_answer 's.csv'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: csv-filter.sh FILE MIN' "usage: stderr explains the problem"

finish
