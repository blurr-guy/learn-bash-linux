#!/usr/bin/env bash
# Checker for 14-archives-and-transfer/ex06 — Safe archive extractor
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

# Build test archives in the checker's private meta directory.
mkdir -p "$CHECK_META/evil-src"
printf 'escaped\n' > "$CHECK_META/evil-src/escape.txt"
tar -czf "$CHECK_META/good.tar.gz" -C "$CHECK_SCRATCH" fakefs 2>/dev/null
tar -czf "$CHECK_META/evil.tar.gz" --transform='s|^|../|' \
  -C "$CHECK_META/evil-src" escape.txt 2>/dev/null
tar -czf "$CHECK_META/nested.tar.gz" --transform='s|^|safe/../../|' \
  -C "$CHECK_META/evil-src" escape.txt 2>/dev/null
tar -czf "$CHECK_META/abs.tar.gz" -P --transform='s|^|/|' \
  -C "$CHECK_META/evil-src" escape.txt 2>/dev/null

# 1. Argument check.
run_answer "$@"
expect_exit_nonzero "no arguments exits with a non-zero status"
expect_stdout_eq "" "no arguments prints nothing to stdout"
expect_stderr_contains "usage: answer.sh ARCHIVE DEST" "no arguments prints the usage line to stderr"

# 2. Safe archive.
run_answer "$CHECK_META/good.tar.gz" "$CHECK_SCRATCH/extracted"
expect_exit 0 "safe archive exits with status 0"
expect_stderr_empty "safe archive writes nothing to stderr"
expect_stdout_eq "EXTRACTED: 23" "safe archive reports EXTRACTED: 23"
expect_file_exists "extracted/fakefs/README.md" "safe archive extracted the fakefs tree into DEST"
if diff -r "$CHECK_SCRATCH/fakefs" "$CHECK_SCRATCH/extracted/fakefs" >/dev/null 2>&1; then
  pass "extracted tree matches the fakefs fixture"
else
  fail "extracted tree differs from the fakefs fixture"
fi

# 3. Parent-directory traversal.
run_answer "$CHECK_META/evil.tar.gz" "$CHECK_SCRATCH/evil-out"
expect_exit_nonzero "traversal archive exits with a non-zero status"
expect_stdout_eq "REFUSED: unsafe member: ../escape.txt" "traversal archive is refused with the member name"
expect_file_missing "evil-out" "DEST was not created for a refused archive"
expect_file_missing "escape.txt" "nothing was extracted outside DEST"

# 4. Nested traversal.
run_answer "$CHECK_META/nested.tar.gz" "$CHECK_SCRATCH/nested-out"
expect_exit_nonzero "nested traversal archive exits with a non-zero status"
expect_stdout_eq "REFUSED: unsafe member: safe/../../escape.txt" "nested '..' component is detected"
expect_file_missing "nested-out" "DEST was not created for a nested traversal archive"

# 5. Absolute member.
run_answer "$CHECK_META/abs.tar.gz" "$CHECK_SCRATCH/abs-out"
expect_exit_nonzero "absolute-path archive exits with a non-zero status"
expect_stdout_eq "REFUSED: unsafe member: /escape.txt" "absolute member is refused"
expect_file_missing "abs-out" "DEST was not created for an absolute-path archive"

# 6. Missing archive.
run_answer "$CHECK_META/does-not-exist.tar.gz" "$CHECK_SCRATCH/missing-out"
expect_exit 3 "missing archive exits with status 3"
expect_stdout_eq "" "missing archive prints nothing to stdout"
expect_stderr_contains "ERROR: cannot list archive" "missing archive prints the error to stderr"
expect_file_missing "missing-out" "DEST was not created for a missing archive"

finish
