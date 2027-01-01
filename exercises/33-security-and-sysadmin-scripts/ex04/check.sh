#!/usr/bin/env bash
# Checker for 33-security-and-sysadmin-scripts/ex04 — Suspicious SSH activity report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for root from 203.0.113.5 port 1 ssh2\nOct 10 10:00:02 web sshd[2]: Failed password for invalid user admin from 203.0.113.5 port 2 ssh2\nOct 10 10:00:03 web sshd[3]: Failed password for root from 203.0.113.5 port 3 ssh2\nOct 10 10:00:04 web sshd[4]: Accepted password for ada from 203.0.113.5 port 4 ssh2\nOct 10 10:00:05 web sshd[5]: Failed password for bob from 198.51.100.7 port 5 ssh2\nOct 10 10:00:06 web sshd[6]: Accepted password for bob from 198.51.100.7 port 6 ssh2\n' > auth.log )
run_answer 'auth.log' '3'
expect_exit 0 "threshold flags only risky clients: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
suspicious 203.0.113.5 failed=3 accepted=1
flagged=1

UBL_OUT
)" "threshold flags only risky clients: stdout is exactly as specified"
expect_stderr_empty "threshold flags only risky clients: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for a from 203.0.113.9 port 1 ssh2\nOct 10 10:00:02 web sshd[2]: Failed password for b from 198.51.100.2 port 2 ssh2\nOct 10 10:00:03 web sshd[3]: Failed password for c from 203.0.113.9 port 3 ssh2\nOct 10 10:00:04 web sshd[4]: Failed password for d from 198.51.100.2 port 4 ssh2\n' > auth.log )
run_answer 'auth.log' '02'
expect_exit 0 "ties sorted ascending and leading zero threshold: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
suspicious 198.51.100.2 failed=2 accepted=0
suspicious 203.0.113.9 failed=2 accepted=0
flagged=2

UBL_OUT
)" "ties sorted ascending and leading zero threshold: stdout is exactly as specified"
expect_stderr_empty "ties sorted ascending and leading zero threshold: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for a from 192.0.2.5 port 1 ssh2\r\nOct 10 10:00:02 web sshd[2]: disconnect from 203.0.113.1 port 2\r\nOct 10 10:00:03 web sshd[3]: Failed password for b from 192.0.2.5 port 3 ssh2\r\n' > auth.log )
run_answer 'auth.log' '2'
expect_exit 0 "CRLF and unrelated lines ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
suspicious 192.0.2.5 failed=2 accepted=0
flagged=1

UBL_OUT
)" "CRLF and unrelated lines ignored: stdout is exactly as specified"
expect_stderr_empty "CRLF and unrelated lines ignored: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for a from 192.0.2.5 port 1 ssh2\n' > auth.log )
run_answer 'auth.log' '5'
expect_exit 0 "none reach threshold: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
flagged=0

UBL_OUT
)" "none reach threshold: stdout is exactly as specified"
expect_stderr_empty "none reach threshold: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > auth.log )
run_answer 'auth.log' '1'
expect_exit 0 "empty log: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
flagged=0

UBL_OUT
)" "empty log: stdout is exactly as specified"
expect_stderr_empty "empty log: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > auth.log )
run_answer 'auth.log' '0'
expect_exit 2 "invalid threshold zero: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid threshold zero: stdout is exactly as specified"
expect_stderr_contains 'usage: auth-alerts.sh LOG THRESHOLD' "invalid threshold zero: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '' > auth.log )
run_answer 'auth.log' '1000'
expect_exit 2 "invalid threshold too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid threshold too large: stdout is exactly as specified"
expect_stderr_contains 'usage: auth-alerts.sh LOG THRESHOLD' "invalid threshold too large: stderr explains the problem"

run_answer 'ghost.log' '2'
expect_exit 1 "missing log: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing log: stdout is exactly as specified"
expect_stderr_contains 'auth-alerts.sh: cannot read: ghost.log' "missing log: stderr explains the problem"

run_answer 'auth.log'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: auth-alerts.sh LOG THRESHOLD' "usage: stderr explains the problem"

finish
