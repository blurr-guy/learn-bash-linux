#!/usr/bin/env bash
# Checker for 28-advanced-io/ex02 — Here-document and here-string template
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'Ada Lovelace'
expect_exit 0 "uppercase conversion: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, Ada Lovelace!
literal: $NAME
upper=ADA LOVELACE

UBL_OUT
)" "uppercase conversion: stdout is exactly as specified"
expect_stderr_empty "uppercase conversion: nothing is written to stderr"

run_answer 'bash-123'
expect_exit 0 "nonletters preserved: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
Hello, bash-123!
literal: $NAME
upper=BASH-123

UBL_OUT
)" "nonletters preserved: stdout is exactly as specified"
expect_stderr_empty "nonletters preserved: nothing is written to stderr"

run_answer ''
expect_exit 2 "empty name: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty name: stdout is exactly as specified"
expect_stderr_contains 'usage: greet-card.sh NAME' "empty name: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: greet-card.sh NAME' "usage: stderr explains the problem"

finish
