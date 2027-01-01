#!/usr/bin/env bash
# Checker for 18-networking-tools/ex01 — Hosts file lookup
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '# lab hosts\n192.0.2.10 web1.example.com web1\n198.51.100.20 db1.example.com db1 # primary\n' > hosts )
run_answer 'hosts' 'web1'
expect_exit 0 "primary name and alias match: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
192.0.2.10 web1

UBL_OUT
)" "primary name and alias match: stdout is exactly as specified"
expect_stderr_empty "primary name and alias match: nothing is written to stderr"

run_answer 'hosts' 'db1'
expect_exit 0 "trailing comment is ignored and alias works: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
198.51.100.20 db1

UBL_OUT
)" "trailing comment is ignored and alias works: stdout is exactly as specified"
expect_stderr_empty "trailing comment is ignored and alias works: nothing is written to stderr"

run_answer 'hosts' 'web'
expect_exit 1 "no substring matches: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no substring matches: stdout is exactly as specified"
expect_stderr_contains 'not found: web' "no substring matches: stderr explains the problem"

run_answer 'hosts'
expect_exit 2 "missing arguments: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing arguments: stdout is exactly as specified"
expect_stderr_contains 'usage: hosts-lookup.sh FILE NAME' "missing arguments: stderr explains the problem"

finish
