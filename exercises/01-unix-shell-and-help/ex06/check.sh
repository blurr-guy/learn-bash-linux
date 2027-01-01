#!/usr/bin/env bash
# Checker for 01-unix-shell-and-help/ex06 — Builtin, file, or keyword?
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 6 "output has exactly six lines"
expect_stdout_matches_expected "each name is followed by the correct type word"
finish
