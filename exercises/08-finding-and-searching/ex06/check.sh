#!/usr/bin/env bash
# Checker for 08-finding-and-searching/ex06 — Recursive search tool
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

export LC_ALL=C

# 1. Search names/ for "report": four matches across paths with spaces.
run_answer report names
expect_exit 0 "search with matches exits with status 0"
expect_stderr_empty "valid search writes nothing to standard error"
expect_stdout_eq $'names/old reports/2025/q1.txt:1:q1 report\nnames/old reports/2025/q2.txt:1:q2 report\nnames/report final v2.txt:1:final report, version 2\nnames/report final.txt:1:final report\nmatches=4' "matches in names/ are sorted and counted, including paths with spaces"
expect_stdout_lines 5 "four matching lines plus the matches= summary line"

# 2. Search fakefs/ for ERROR: only the three error.log lines match; tmp is pruned.
run_answer ERROR fakefs
expect_exit 0 "search under fakefs exits with status 0"
expect_stderr_empty "fakefs search writes nothing to standard error"
expect_stdout_eq $'fakefs/logs/error.log:1:2026-12-19T08:02:00Z [ERROR] disk full\nfakefs/logs/error.log:2:2026-12-19T08:02:04Z [ERROR] write failed\nfakefs/logs/error.log:3:2026-12-19T08:02:10Z [ERROR] giving up\nmatches=3' "fakefs search returns the three ERROR lines and matches=3"

# 3. No match: still prints matches=0, but exits 1.
run_answer zzz-no-such-pattern names
expect_exit 1 "search with no matches exits with status 1"
expect_stderr_empty "a no-match search is not an error and writes nothing to standard error"
expect_stdout_eq 'matches=0' "no-match search prints only matches=0"

# 4. No arguments: usage error with exit 2 and no stdout.
run_answer "$@"
expect_exit 2 "missing pattern exits with status 2"
expect_stdout_eq '' "usage error prints nothing to standard output"
expect_stderr_contains "usage" "usage error explains itself on standard error"

# 5. Non-directory DIR: exit 2 and no stdout.
run_answer report names/README
expect_exit 2 "a DIR that is not a directory exits with status 2"
expect_stdout_eq '' "invalid DIR prints nothing to standard output"

# The task requires a NUL-safe find/xargs pipeline.
grep -v '^[[:space:]]*#' "$CHECK_ANSWER" >"$CHECK_META/code" 2>/dev/null || true
if grep -q -- '-print0' "$CHECK_META/code"; then
  pass "the answer uses find -print0"
else
  fail "the answer uses find -print0" "paths must be emitted NUL-separated"
fi
if grep -Eq -- 'xargs[^|]*[[:space:]]-0([[:space:]]|$)' "$CHECK_META/code"; then
  pass "the answer feeds xargs -0"
else
  fail "the answer feeds xargs -0" "read the NUL-separated paths with xargs -0 -r"
fi
if grep -q -- '-prune' "$CHECK_META/code"; then
  pass "the answer prunes tmp directories"
else
  fail "the answer prunes tmp directories" "use -name tmp -type d -prune before -o"
fi
finish
