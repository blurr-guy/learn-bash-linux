#!/usr/bin/env bash
# Checker for 31-real-data-csv-logs-json/ex05 — ISO timestamp range
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '2026-10-10T10:05:30Z\n2026-09-01T08:30:00Z\n2026-10-10T10:00:00Z\n' > times.txt )
run_answer 'times.txt'
expect_exit 0 "unordered timestamps: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
earliest=2026-09-01T08:30:00Z
latest=2026-10-10T10:05:30Z
span=3375330

UBL_OUT
)" "unordered timestamps: stdout is exactly as specified"
expect_stderr_empty "unordered timestamps: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '2026-01-01T00:00:00Z\r\n2026-01-01T01:00:00Z\r\n2026-01-01T00:00:00Z\r\n' > crlf.txt )
run_answer 'crlf.txt'
expect_exit 0 "CRLF and duplicates: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=3
earliest=2026-01-01T00:00:00Z
latest=2026-01-01T01:00:00Z
span=3600

UBL_OUT
)" "CRLF and duplicates: stdout is exactly as specified"
expect_stderr_empty "CRLF and duplicates: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '2026-12-31T23:59:59Z' > one.txt )
run_answer 'one.txt'
expect_exit 0 "single timestamp: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=1
earliest=2026-12-31T23:59:59Z
latest=2026-12-31T23:59:59Z
span=0

UBL_OUT
)" "single timestamp: stdout is exactly as specified"
expect_stderr_empty "single timestamp: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > empty.txt )
run_answer 'empty.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0
earliest=-
latest=-
span=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '2026-10-10T10:00:00Z\n2026-10-10 10:05:00\n' > bad.txt )
run_answer 'bad.txt'
expect_exit 2 "malformed line reports number: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "malformed line reports number: stdout is exactly as specified"
expect_stderr_contains 'iso-range.sh: bad timestamp on line 2: 2026-10-10 10:05:00' "malformed line reports number: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '2026-02-30T00:00:00Z\n' > cal.txt )
run_answer 'cal.txt'
expect_exit 2 "impossible calendar date rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "impossible calendar date rejected: stdout is exactly as specified"
expect_stderr_contains 'iso-range.sh: bad timestamp on line 1: 2026-02-30T00:00:00Z' "impossible calendar date rejected: stderr explains the problem"

run_answer 'ghost.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'iso-range.sh: cannot read: ghost.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: iso-range.sh FILE' "usage: stderr explains the problem"

finish
