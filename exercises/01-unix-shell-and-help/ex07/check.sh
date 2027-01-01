#!/usr/bin/env bash
# Checker for 01-unix-shell-and-help/ex07 — One-line introduction
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

want="$(whoami)@$(hostname) ($(uname -s))"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_lines 1 "output is exactly one line"
expect_stdout_eq "$want" "the line reads <username>@<hostname> (<kernel>) for this machine"

# The challenge asks for command substitution rather than a typed-in answer;
# ignore comment lines so an explanatory comment cannot satisfy the check.
grep -v '^[[:space:]]*#' "$CHECK_ANSWER" >"$CHECK_META/code" 2>/dev/null || true
if grep -Eq '\$\(' "$CHECK_META/code"; then
  pass "the script builds the line with command substitution \$(...)"
else
  fail "the script builds the line with command substitution \$(...)" "wrap the commands in \$(...) inside a single echo"
fi
finish
