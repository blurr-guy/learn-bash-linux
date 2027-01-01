#!/usr/bin/env bash
# Checker for 14-archives-and-transfer/ex05 — Zip vs tar.xz: two archives, one tree
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_matches_expected "ZIP_FILES=23, XZ_FILES=23 and DIFF_LINES=0"

expect_file_exists "fakefs.zip" "fakefs.zip was created"
expect_file_exists "fakefs.tar.xz" "fakefs.tar.xz was created"
expect_file_exists "from-zip/fakefs/README.md" "zip archive was extracted into from-zip"
expect_file_exists "from-xz/fakefs/README.md" "tar.xz archive was extracted into from-xz"

if run_in_scratch unzip -tqq fakefs.zip >/dev/null 2>&1; then
  pass "fakefs.zip passes unzip integrity test"
else
  fail "fakefs.zip is not a valid zip archive" "create it with zip -qr fakefs.zip fakefs"
fi

if run_in_scratch xz -t fakefs.tar.xz >/dev/null 2>&1 &&
   run_in_scratch tar -tJf fakefs.tar.xz >/dev/null 2>&1; then
  pass "fakefs.tar.xz passes xz -t and tar listing"
else
  fail "fakefs.tar.xz is not a valid xz-compressed tar archive" "create it with tar -cJf fakefs.tar.xz fakefs"
fi

zip_members="$( cd "$CHECK_SCRATCH" && unzip -Z1 fakefs.zip | grep -vc '/$' )"
if [ "$zip_members" -eq 23 ]; then
  pass "fakefs.zip lists 23 regular-file members"
else
  fail "fakefs.zip lists $zip_members regular-file members instead of 23" "use zip -r so subdirectories are included"
fi

xz_members="$( cd "$CHECK_SCRATCH" && tar -tJf fakefs.tar.xz | grep -vc '/$' )"
if [ "$xz_members" -eq 23 ]; then
  pass "fakefs.tar.xz lists 23 regular-file members"
else
  fail "fakefs.tar.xz lists $xz_members regular-file members instead of 23"
fi

if diff -r "$CHECK_SCRATCH/fakefs" "$CHECK_SCRATCH/from-zip/fakefs" >/dev/null 2>&1; then
  pass "from-zip/fakefs matches the pristine fakefs fixture"
else
  fail "from-zip/fakefs differs from the fakefs fixture"
fi

if diff -r "$CHECK_SCRATCH/fakefs" "$CHECK_SCRATCH/from-xz/fakefs" >/dev/null 2>&1; then
  pass "from-xz/fakefs matches the pristine fakefs fixture"
else
  fail "from-xz/fakefs differs from the fakefs fixture"
fi

if diff -r "$CHECK_SCRATCH/from-zip/fakefs" "$CHECK_SCRATCH/from-xz/fakefs" >/dev/null 2>&1; then
  pass "the two extracted trees are identical"
else
  fail "the two extracted trees differ"
fi

finish
