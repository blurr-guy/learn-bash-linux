#!/usr/bin/env bash
# Checker for 33-security-and-sysadmin-scripts/ex01 — Failed login summary
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && cat > auth.log <<'EOF'
Oct 10 10:00:01 web sshd[100]: Failed password for invalid user admin from 203.0.113.5 port 51234 ssh2
Oct 10 10:00:02 web sshd[101]: Accepted password for ada from 192.0.2.10 port 40000 ssh2
Oct 10 10:00:03 web sshd[102]: Failed password for root from 198.51.100.7 port 41000 ssh2
Oct 10 10:00:04 web sshd[103]: Failed password for root from 203.0.113.5 port 51235 ssh2
EOF
 )
run_answer 'auth.log'
expect_exit 0 "mixed failed and accepted lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total_failed=3
ip=203.0.113.5 count=2
ip=198.51.100.7 count=1

UBL_OUT
)" "mixed failed and accepted lines: stdout is exactly as specified"
expect_stderr_empty "mixed failed and accepted lines: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for a from 203.0.113.9 port 1 ssh2\nOct 10 10:00:02 web sshd[2]: Failed password for b from 198.51.100.2 port 2 ssh2\n' > auth.log )
run_answer 'auth.log'
expect_exit 0 "ties sorted ascending: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total_failed=2
ip=198.51.100.2 count=1
ip=203.0.113.9 count=1

UBL_OUT
)" "ties sorted ascending: stdout is exactly as specified"
expect_stderr_empty "ties sorted ascending: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Oct 10 10:00:01 web sshd[1]: Failed password for a from 192.0.2.5 port 1 ssh2\r\nOct 10 10:00:02 web sshd[2]: Failed password for b without source\r\n' > auth.log )
run_answer 'auth.log'
expect_exit 0 "CRLF and malformed failed line ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total_failed=1
ip=192.0.2.5 count=1

UBL_OUT
)" "CRLF and malformed failed line ignored: stdout is exactly as specified"
expect_stderr_empty "CRLF and malformed failed line ignored: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Oct 10 10:00:01 web sshd[1]: Accepted password for ada from 192.0.2.10 port 1 ssh2\n' > auth.log )
run_answer 'auth.log'
expect_exit 0 "no failed lines: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total_failed=0

UBL_OUT
)" "no failed lines: stdout is exactly as specified"
expect_stderr_empty "no failed lines: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > auth.log )
run_answer 'auth.log'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
total_failed=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"

run_answer 'ghost.log'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'failed-summary.sh: cannot read: ghost.log' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: failed-summary.sh LOG' "usage: stderr explains the problem"

finish
