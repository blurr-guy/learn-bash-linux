#!/usr/bin/env bash
# Checker for 06-streams-and-redirection/ex05 — Literal configuration from a heredoc
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "heredoc stays literal: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
name=lab
literal=$HOME and `date`

UBL_OUT
)" "heredoc stays literal: stdout is exactly as specified"
expect_stderr_empty "heredoc stays literal: nothing is written to stderr"
expect_file_eq 'app.conf' "$(cat <<'UBL_FILE'
name=lab
literal=$HOME and `date`
version=1
UBL_FILE
)" "heredoc stays literal: app.conf has the expected content"

finish
