#!/usr/bin/env bash
# Checker for 08-finding-and-searching/ex04 — Copy awkward names safely
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

export LC_ALL=C

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_eq 'copied=6' "script prints exactly copied=6"

expect_file_exists "found" "directory found/ exists"
expect_file_exists "found/a b  c.txt" "file with two spaces was copied"
expect_file_eq "found/a b  c.txt" 'two spaces between b and c' "file with two spaces kept its content"
expect_file_exists "found/mixed Case.Txt" "file with a space and mixed case was copied"
expect_file_eq "found/mixed Case.Txt" 'mixed case name' "mixed-case file kept its content"
expect_file_exists "found/notes (draft).md" "file with spaces and parentheses was copied"
expect_file_eq "found/notes (draft).md" '# draft notes' "parenthesised file kept its content"
expect_file_exists "found/photo 2026-01-01.jpg" "file with spaces and hyphens was copied"
expect_file_eq "found/photo 2026-01-01.jpg" 'not really a jpeg' "hyphenated file kept its content"
expect_file_exists "found/report final.txt" "file with one space was copied"
expect_file_eq "found/report final.txt" 'final report' "report final.txt kept its content"
expect_file_exists "found/report final v2.txt" "second report file was copied"
expect_file_eq "found/report final v2.txt" 'final report, version 2' "report final v2.txt kept its content"

expect_file_missing "found/file1.txt" "names without a space are not copied"
expect_file_missing "found/UPPER.TXT" "uppercase file without a space is not copied"
expect_file_missing "found/README" "README without a space is not copied"
expect_file_missing "found/.hidden" "hidden dotfile without a space is not copied"
expect_file_missing "found/q1.txt" "q1.txt has no space in its basename and is not copied"
expect_file_missing "found/old reports" "directory with a space is not copied"
expect_file_exists "names/file1.txt" "source tree is left intact"

# The task explicitly asks for a NUL-safe find/xargs pipeline; inspect the
# non-comment lines so a comment cannot satisfy the check.
grep -v '^[[:space:]]*#' "$CHECK_ANSWER" >"$CHECK_META/code" 2>/dev/null || true
if grep -q -- '-print0' "$CHECK_META/code"; then
  pass "the answer uses find -print0"
else
  fail "the answer uses find -print0" "add -print0 to the find command that feeds xargs"
fi
if grep -Eq -- 'xargs[^|]*[[:space:]]-0([[:space:]]|$)' "$CHECK_META/code"; then
  pass "the answer feeds xargs -0"
else
  fail "the answer feeds xargs -0" "use xargs -0 (not plain xargs) to read NUL-separated paths"
fi
finish
