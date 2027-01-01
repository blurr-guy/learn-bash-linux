#!/usr/bin/env bash
# Checker for 31-real-data-csv-logs-json/ex03 — Access log summary
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '192.0.2.10 - - [10/Oct/2026:10:00:01 +0000] "GET /a HTTP/1.1" 404 10\n203.0.113.7 - - [10/Oct/2026:10:00:02 +0000] "GET /b HTTP/1.1" 200 20\n192.0.2.10 - - [10/Oct/2026:10:00:03 +0000] "GET /c HTTP/1.1" 200 30\n203.0.113.7 - - [10/Oct/2026:10:00:04 +0000] "GET /d HTTP/1.1" 500 5\n' > log1.txt )
run_answer 'log1.txt'
expect_exit 0 "mixed statuses and top client: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=4
status=200 count=2
status=404 count=1
status=500 count=1
top=192.0.2.10 2

UBL_OUT
)" "mixed statuses and top client: stdout is exactly as specified"
expect_stderr_empty "mixed statuses and top client: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '203.0.113.5 - - [10/Oct/2026:10:00:01 +0000] "GET /a HTTP/1.1" 200 1\n203.0.113.10 - - [10/Oct/2026:10:00:02 +0000] "GET /b HTTP/1.1" 200 1\n203.0.113.5 - - [10/Oct/2026:10:00:03 +0000] "GET /c HTTP/1.1" 200 1\n203.0.113.10 - - [10/Oct/2026:10:00:04 +0000] "GET /d HTTP/1.1" 200 1\n198.51.100.1 - - [10/Oct/2026:10:00:05 +0000] "GET /e HTTP/1.1" 200 1\n' > tie.txt )
run_answer 'tie.txt'
expect_exit 0 "tie breaks by smaller IP: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=5
status=200 count=5
top=203.0.113.10 2

UBL_OUT
)" "tie breaks by smaller IP: stdout is exactly as specified"
expect_stderr_empty "tie breaks by smaller IP: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '198.51.100.2 - - [10/Oct/2026:10:00:01 +0000] "GET / HTTP/1.1" 301 0\r\n' > crlf.log )
run_answer 'crlf.log'
expect_exit 0 "CRLF log: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=1
status=301 count=1
top=198.51.100.2 1

UBL_OUT
)" "CRLF log: stdout is exactly as specified"
expect_stderr_empty "CRLF log: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > empty.log )
run_answer 'empty.log'
expect_exit 0 "empty log: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
requests=0

UBL_OUT
)" "empty log: stdout is exactly as specified"
expect_stderr_empty "empty log: nothing is written to stderr"

run_answer 'ghost.log'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'log-summary.sh: cannot read: ghost.log' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: log-summary.sh FILE' "usage: stderr explains the problem"

finish
