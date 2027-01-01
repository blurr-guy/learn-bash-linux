#!/usr/bin/env bash
# Checker for 18-networking-tools/ex06 — Exposed services report
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'ssh 22/tcp\nhttp 80/tcp www\nhttps 443/tcp\ndomain 53/udp\n' > services )
( cd "$CHECK_SCRATCH" && printf 'Netid State Local Address:Port Peer Address:Port\ntcp LISTEN 0.0.0.0:22 0.0.0.0:*\ntcp LISTEN [::]:443 [::]:*\ntcp LISTEN 0.0.0.0:443 0.0.0.0:*\ntcp LISTEN 127.0.0.1:631 0.0.0.0:*\ntcp ESTAB 192.0.2.10:22 198.51.100.20:5555\nudp UNCONN 0.0.0.0:68 0.0.0.0:*\n' > ss.txt )
run_answer 'ss.txt' 'services'
expect_exit 0 "distinct TCP listeners joined to services: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
22 ssh
443 https
631 unknown
listeners=3 unknown=1

UBL_OUT
)" "distinct TCP listeners joined to services: stdout is exactly as specified"
expect_stderr_empty "distinct TCP listeners joined to services: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'web-alt 8080/tcp\nweb-main 8080/tcp\n' > svc2 )
( cd "$CHECK_SCRATCH" && printf 'Netid State Local Address:Port Peer Address:Port\ntcp LISTEN 0.0.0.0:8080 0.0.0.0:*\ntcp LISTEN 0.0.0.0:9000 0.0.0.0:*\n' > ss2 )
run_answer 'ss2' 'svc2'
expect_exit 0 "no matching service and a second service file wins first: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
8080 web-alt
9000 unknown
listeners=2 unknown=1

UBL_OUT
)" "no matching service and a second service file wins first: stdout is exactly as specified"
expect_stderr_empty "no matching service and a second service file wins first: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf 'Netid State Local Address:Port Peer Address:Port\n' > ss3 )
run_answer 'ss3' 'svc2'
expect_exit 0 "no listeners: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
listeners=0 unknown=0

UBL_OUT
)" "no listeners: stdout is exactly as specified"
expect_stderr_empty "no listeners: nothing is written to stderr"

run_answer 'only'
expect_exit 2 "usage error: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage error: stdout is exactly as specified"
expect_stderr_contains 'usage: exposed-services.sh SSFILE SERVICES' "usage error: stderr explains the problem"

run_answer 'ss3' 'ghost'
expect_exit 1 "missing file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file: stdout is exactly as specified"
expect_stderr_contains 'not a file: ghost' "missing file: stderr explains the problem"

finish
