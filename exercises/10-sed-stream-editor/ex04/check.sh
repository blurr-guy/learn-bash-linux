#!/usr/bin/env bash
# Checker for 10-sed-stream-editor/ex04 — Redact IPv4-like addresses in place
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'from 192.0.2.10 to 198.51.100.20\nserver 203.0.113.5\nplain\n' > net.txt )
run_answer 'net.txt'
expect_exit 0 "multiple addresses per line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
redacted net.txt (backup net.txt.bak)

UBL_OUT
)" "multiple addresses per line: stdout is exactly as specified"
expect_stderr_empty "multiple addresses per line: nothing is written to stderr"
expect_file_eq 'net.txt' "$(cat <<'UBL_FILE'
from [redacted] to [redacted]
server [redacted]
plain
UBL_FILE
)" "multiple addresses per line: net.txt has the expected content"
expect_file_eq 'net.txt.bak' "$(cat <<'UBL_FILE'
from 192.0.2.10 to 198.51.100.20
server 203.0.113.5
plain
UBL_FILE
)" "multiple addresses per line: net.txt.bak has the expected content"

( cd "$CHECK_SCRATCH" && printf 'nothing here\n' > plain.txt )
run_answer 'plain.txt'
expect_exit 0 "no addresses still edits and backs up: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
redacted plain.txt (backup plain.txt.bak)

UBL_OUT
)" "no addresses still edits and backs up: stdout is exactly as specified"
expect_stderr_empty "no addresses still edits and backs up: nothing is written to stderr"
expect_file_eq 'plain.txt' "$(cat <<'UBL_FILE'
nothing here
UBL_FILE
)" "no addresses still edits and backs up: plain.txt has the expected content"
expect_file_eq 'plain.txt.bak' "$(cat <<'UBL_FILE'
nothing here
UBL_FILE
)" "no addresses still edits and backs up: plain.txt.bak has the expected content"

run_answer 'ghost.txt'
expect_exit 1 "missing file leaves no backup: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing file leaves no backup: stdout is exactly as specified"
expect_stderr_contains 'cannot read: ghost.txt' "missing file leaves no backup: stderr explains the problem"
expect_file_missing 'ghost.txt.bak' "missing file leaves no backup: ghost.txt.bak is not created"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: redact-ips.sh FILE' "usage: stderr explains the problem"

finish
