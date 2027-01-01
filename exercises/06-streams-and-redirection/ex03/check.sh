#!/usr/bin/env bash
# Checker for 06-streams-and-redirection/ex03 — Capture stderr in a log
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "stdout clean, warning captured: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
start
done

UBL_OUT
)" "stdout clean, warning captured: stdout is exactly as specified"
expect_stderr_empty "stdout clean, warning captured: nothing is written to stderr"
expect_file_eq 'errors.log' "$(cat <<'UBL_FILE'
warning: disk low
UBL_FILE
)" "stdout clean, warning captured: errors.log has the expected content"

finish
