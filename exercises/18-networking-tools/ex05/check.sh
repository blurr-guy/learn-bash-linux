#!/usr/bin/env bash
# Checker for 18-networking-tools/ex05 — Unexpected listening ports
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '22\n443\n# lab list\n' > allowed.txt )
( cd "$CHECK_SCRATCH" && printf 'Netid State Local Address:Port Peer Address:Port\ntcp LISTEN 0.0.0.0:22 0.0.0.0:*\ntcp LISTEN 127.0.0.1:631 0.0.0.0:*\ntcp LISTEN [::]:443 [::]:*\nudp UNCONN 0.0.0.0:68 0.0.0.0:*\n' > ss.txt )
run_answer 'ss.txt' 'allowed.txt'
expect_exit 0 "two allowed and one unexpected listener: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
unexpected 631 tcp
listeners=3 unexpected=1

UBL_OUT
)" "two allowed and one unexpected listener: stdout is exactly as specified"
expect_stderr_empty "two allowed and one unexpected listener: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '22\n443\n' > allowed2.txt )
( cd "$CHECK_SCRATCH" && printf 'Netid State Local Address:Port Peer Address:Port\ntcp LISTEN 0.0.0.0:22 0.0.0.0:*\ntcp LISTEN [::]:443 [::]:*\n' > ss2.txt )
run_answer 'ss2.txt' 'allowed2.txt'
expect_exit 0 "all listeners allowed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
listeners=2 unexpected=0

UBL_OUT
)" "all listeners allowed: stdout is exactly as specified"
expect_stderr_empty "all listeners allowed: nothing is written to stderr"

run_answer 'ss.txt' 'nope.txt'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'not a file: nope.txt' "missing file: stderr explains the problem"

run_answer "$@"
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: unexpected-ports.sh SSFILE ALLOWED' "wrong usage: stderr explains the problem"

finish
