#!/usr/bin/env bash
# Checker for 19-first-script/ex04 — Repeat a message
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '3' 'hi' 'there'
expect_exit 0 "repeat three times: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
hi there
hi there
hi there

UBL_OUT
)" "repeat three times: stdout is exactly as specified"
expect_stderr_empty "repeat three times: nothing is written to stderr"

run_answer '02' 'again'
expect_exit 0 "leading zero allowed: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
again
again

UBL_OUT
)" "leading zero allowed: stdout is exactly as specified"
expect_stderr_empty "leading zero allowed: nothing is written to stderr"

run_answer '1' 'solo'
expect_exit 0 "one copy single word: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
solo

UBL_OUT
)" "one copy single word: stdout is exactly as specified"
expect_stderr_empty "one copy single word: nothing is written to stderr"

run_answer '0' 'x'
expect_exit 2 "count zero rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "count zero rejected: stdout is exactly as specified"
expect_stderr_contains 'repeat.sh: bad count: 0' "count zero rejected: stderr explains the problem"

run_answer '11' 'x'
expect_exit 2 "count eleven rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "count eleven rejected: stdout is exactly as specified"
expect_stderr_contains 'repeat.sh: bad count: 11' "count eleven rejected: stderr explains the problem"

run_answer 'abc' 'x'
expect_exit 2 "non-numeric count rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non-numeric count rejected: stdout is exactly as specified"
expect_stderr_contains 'repeat.sh: bad count: abc' "non-numeric count rejected: stderr explains the problem"

run_answer '3'
expect_exit 2 "count without text is usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "count without text is usage: stdout is exactly as specified"
expect_stderr_contains 'usage: repeat.sh COUNT TEXT...' "count without text is usage: stderr explains the problem"

run_answer "$@"
expect_exit 2 "no args is usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no args is usage: stdout is exactly as specified"
expect_stderr_contains 'usage: repeat.sh COUNT TEXT...' "no args is usage: stderr explains the problem"

finish
