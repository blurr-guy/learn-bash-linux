#!/usr/bin/env bash
# Checker for 18-networking-tools/ex03 — Listening sockets from an ss listing
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
Netid State  Local Address:Port  Peer Address:Port Process
tcp   LISTEN 0.0.0.0:22          0.0.0.0:*
tcp   ESTAB  192.0.2.10:22       198.51.100.20:5555
udp   UNCONN 0.0.0.0:68          0.0.0.0:*
tcp   LISTEN 127.0.0.1:631       0.0.0.0:*
tcp   LISTEN [::]:443            [::]:*
UBL_IN
expect_exit 0 "mixed table keeps only LISTEN rows: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
tcp 22 LISTEN
tcp 631 LISTEN
tcp 443 LISTEN

UBL_OUT
)" "mixed table keeps only LISTEN rows: stdout is exactly as specified"
expect_stderr_empty "mixed table keeps only LISTEN rows: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
Netid State Local Address:Port Peer Address:Port
UBL_IN
expect_exit 0 "header only: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "header only: stdout is exactly as specified"
expect_stderr_empty "header only: nothing is written to stderr"

run_answer "$@" < /dev/null
expect_exit 0 "empty input: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty input: stdout is exactly as specified"
expect_stderr_empty "empty input: nothing is written to stderr"

finish
