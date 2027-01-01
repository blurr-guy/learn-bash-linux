#!/usr/bin/env bash
# Checker for 09-regular-expressions/ex06 — Unique email-like tokens
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@" <<'UBL_IN'
Mail ops@example.com, or <sales@example.org>.
Again ops@example.com; and bad@host
UBL_IN
expect_exit 0 "deduplicates and strips punctuation: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
ops@example.com
sales@example.org

UBL_OUT
)" "deduplicates and strips punctuation: stdout is exactly as specified"
expect_stderr_empty "deduplicates and strips punctuation: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
a.b+c@sub.example.co.uk is valid
x@y.z
UBL_IN
expect_exit 0 "nested-looking tokens and edge: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
a.b+c@sub.example.co.uk

UBL_OUT
)" "nested-looking tokens and edge: stdout is exactly as specified"
expect_stderr_empty "nested-looking tokens and edge: nothing is written to stderr"

run_answer "$@" <<'UBL_IN'
no emails here
UBL_IN
expect_exit 0 "none: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "none: stdout is exactly as specified"
expect_stderr_empty "none: nothing is written to stderr"

finish
