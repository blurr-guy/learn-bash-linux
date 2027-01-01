#!/usr/bin/env bash
# Checker for 02-filesystem-and-paths/ex02 — A listing you can trust
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_contains "== top ==" "output has the top-level heading"
expect_stdout_contains "== dirs ==" "output has the directories heading"
expect_stdout_contains "== docs ==" "output has the recursive docs heading"
expect_stdout_matches_expected "the three sections match the expected listing"
finish
