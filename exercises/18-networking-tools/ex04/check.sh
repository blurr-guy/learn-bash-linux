#!/usr/bin/env bash
# Checker for 18-networking-tools/ex04 — Resolver simulation with hosts and queries
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '192.0.2.10 web1.example.com web1\n# comment\n198.51.100.20 db1.example.com db1\n192.0.2.99 web1\n' > hosts )
( cd "$CHECK_SCRATCH" && printf 'web1.example.com\napi.example.com\ndb1\n\n# skip me\nweb1\n' > queries )
run_answer 'hosts' 'queries'
expect_exit 0 "files then dns in query order: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
web1.example.com -> 192.0.2.10
api.example.com -> dns
db1 -> 198.51.100.20
web1 -> 192.0.2.10

UBL_OUT
)" "files then dns in query order: stdout is exactly as specified"
expect_stderr_empty "files then dns in query order: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && printf '' > empty-hosts )
( cd "$CHECK_SCRATCH" && printf 'web1\ndb1\n' > q2 )
run_answer 'empty-hosts' 'q2'
expect_exit 0 "empty hosts resolves everything to dns: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
web1 -> dns
db1 -> dns

UBL_OUT
)" "empty hosts resolves everything to dns: stdout is exactly as specified"
expect_stderr_empty "empty hosts resolves everything to dns: nothing is written to stderr"

run_answer 'hosts'
expect_exit 2 "usage error: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage error: stdout is exactly as specified"
expect_stderr_contains 'usage: resolve-queries.sh HOSTS QUERIES' "usage error: stderr explains the problem"

finish
