#!/usr/bin/env bash
# Checker for 08-finding-and-searching/ex01 — Inventory by name and type
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

export LC_ALL=C

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 16 "output has exactly 16 lines (four headings and twelve paths)"
expect_stdout_matches_expected "the inventory matches the expected four sections"
expect_stdout_line 1 "LOGS:" "the first section starts with the LOGS: heading"
expect_stdout_line 13 "READMES:" "the final section starts with the READMES: heading"
finish
