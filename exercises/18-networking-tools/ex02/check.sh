#!/usr/bin/env bash
# Checker for 18-networking-tools/ex02 — Port to service lookup
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '# services\nssh 22/tcp\ndomain 53/tcp\ndomain 53/udp\nhttp 80/tcp www\nhttps 443/tcp\n' > services )
run_answer 'services' '53'
expect_exit 0 "DNS on both protocols: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
domain 53/tcp
domain 53/udp

UBL_OUT
)" "DNS on both protocols: stdout is exactly as specified"
expect_stderr_empty "DNS on both protocols: nothing is written to stderr"

run_answer 'services' '80'
expect_exit 0 "http aliases ignored: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
http 80/tcp

UBL_OUT
)" "http aliases ignored: stdout is exactly as specified"
expect_stderr_empty "http aliases ignored: nothing is written to stderr"

run_answer 'services' '9999'
expect_exit 1 "unknown port: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "unknown port: stdout is exactly as specified"
expect_stderr_contains 'no service on port 9999' "unknown port: stderr explains the problem"

run_answer 'services'
expect_exit 2 "too few arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "too few arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: port-info.sh FILE PORT' "too few arguments: stderr explains the problem"

finish
