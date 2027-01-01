#!/usr/bin/env bash
# Checker for 31-real-data-csv-logs-json/ex06 — Access log report with top paths
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '203.0.113.9 - - [10/Oct/2026:10:00:01 +0000] "GET /alpha HTTP/1.1" 200 100\n192.0.2.5 - - [10/Oct/2026:10:00:02 +0000] "GET /beta HTTP/1.1" 404 -\n192.0.2.7 - - [10/Oct/2026:10:00:03 +0000] "POST /alpha HTTP/1.1" 200 50\n192.0.2.5 - - [10/Oct/2026:10:00:04 +0000] "GET /gamma HTTP/1.1" 500 25\n' > log1.txt )
run_answer 'log1.txt' '2'
expect_exit 0 "top paths and status counts: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=4
bytes=175
path /alpha hits=2 bytes=150
path /beta hits=1 bytes=0
status 200 count=2
status 404 count=1
status 500 count=1

UBL_OUT
)" "top paths and status counts: stdout is exactly as specified"
expect_stderr_empty "top paths and status counts: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '198.51.100.1 - - [10/Oct/2026:10:00:01 +0000] "GET /z HTTP/1.1" 200 5\r\n198.51.100.2 - - [10/Oct/2026:10:00:02 +0000] "GET /a HTTP/1.1" 200 7\r\n\r\n' > crlf.log )
run_answer 'crlf.log' '010'
expect_exit 0 "topn larger than path count prints all and CRLF works: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=2
bytes=12
path /a hits=1 bytes=7
path /z hits=1 bytes=5
status 200 count=2

UBL_OUT
)" "topn larger than path count prints all and CRLF works: stdout is exactly as specified"
expect_stderr_empty "topn larger than path count prints all and CRLF works: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '192.0.2.1 - - [10/Oct/2026:10:00:01 +0000] "GET /b HTTP/1.1" 200 1\n192.0.2.1 - - [10/Oct/2026:10:00:02 +0000] "GET /a HTTP/1.1" 200 1\n192.0.2.1 - - [10/Oct/2026:10:00:03 +0000] "GET /a HTTP/1.1" 200 1\n192.0.2.1 - - [10/Oct/2026:10:00:04 +0000] "GET /c HTTP/1.1" 200 1\n' > tie.log )
run_answer 'tie.log' '3'
expect_exit 0 "tie on hits sorted by path ascending: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=4
bytes=4
path /a hits=2 bytes=2
path /b hits=1 bytes=1
path /c hits=1 bytes=1
status 200 count=4

UBL_OUT
)" "tie on hits sorted by path ascending: stdout is exactly as specified"
expect_stderr_empty "tie on hits sorted by path ascending: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > empty.log )
run_answer 'empty.log' '3'
expect_exit 0 "empty log: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=0
bytes=0

UBL_OUT
)" "empty log: stdout is exactly as specified"
expect_stderr_empty "empty log: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '192.0.2.1 - - [10/Oct/2026:10:00:01 +0000] "GET /a HTTP/1.1" 200 10\n\n192.0.2.1 - - [10/Oct/2026:10:00:02 +0000] "GET /b HTTP/1.1" 200 nope\n' > bad.log )
run_answer 'bad.log' '2'
expect_exit 2 "bad byte field reports physical line: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad byte field reports physical line: stdout is exactly as specified"
expect_stderr_contains 'access-report.sh: bad log line 3' "bad byte field reports physical line: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '192.0.2.1 - - [10/Oct/2026:10:00:01 +0000] "GET relative HTTP/1.1" 200 10\n' > badpath.log )
run_answer 'badpath.log' '2'
expect_exit 2 "bad path rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "bad path rejected: stdout is exactly as specified"
expect_stderr_contains 'access-report.sh: bad log line 1' "bad path rejected: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '192.0.2.1 - - [10/Oct/2026:10:00:01 +0000] "GET /a HTTP/1.1" 200 10\n' > log2.txt )
run_answer 'log2.txt' '11'
expect_exit 2 "invalid topn: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid topn: stdout is exactly as specified"
expect_stderr_contains 'usage: access-report.sh LOG TOPN' "invalid topn: stderr explains the problem"

run_answer 'ghost.log' '2'
expect_exit 1 "missing log: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing log: stdout is exactly as specified"
expect_stderr_contains 'access-report.sh: cannot read: ghost.log' "missing log: stderr explains the problem"

run_answer 'log2.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: access-report.sh LOG TOPN' "usage: stderr explains the problem"

finish
