#!/usr/bin/env bash
# Checker for 14-archives-and-transfer/ex03 — Compress the log directory with gzip
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

digest_of_gz() {
  ( cd "$CHECK_SCRATCH" && zcat "$1" | sha256sum | cut -d' ' -f1 )
}

check_digest() {
  local file="$1" want="$2" got
  got="$(digest_of_gz "$file")"
  if [ "$got" = "$want" ]; then
    pass "decompressed $file matches the original content"
  else
    fail "decompressed $file differs from the original content" "compress the original .log files with gzip, do not rewrite them"
  fi
}

run_answer "$@"
expect_exit 0 "script exits with status 0"
expect_stderr_empty "nothing is written to standard error"
expect_stdout_matches_expected "one sorted line per compressed log with its line count"

expect_file_missing "fakefs/logs/app1.log" "app1.log original was replaced by .gz"
expect_file_missing "fakefs/logs/app2.log" "app2.log original was replaced by .gz"
expect_file_missing "fakefs/logs/error.log" "error.log original was replaced by .gz"
expect_file_missing "fakefs/logs/run.log" "run.log original was replaced by .gz"
expect_file_exists "fakefs/logs/app1.log.gz" "app1.log.gz exists"
expect_file_exists "fakefs/logs/app2.log.gz" "app2.log.gz exists"
expect_file_exists "fakefs/logs/error.log.gz" "error.log.gz exists"
expect_file_exists "fakefs/logs/run.log.gz" "run.log.gz exists"

if run_in_scratch gzip -t fakefs/logs/app1.log.gz fakefs/logs/app2.log.gz \
    fakefs/logs/error.log.gz fakefs/logs/run.log.gz >/dev/null 2>&1; then
  pass "all four .log.gz files pass gzip -t"
else
  fail "one or more .log.gz files failed gzip -t" "create them with gzip, in place"
fi

check_digest fakefs/logs/app1.log.gz f7f00bb3ddd6273e9e4a47745fc621ed013987a953b19bfc8f0ce52b6e505d66
check_digest fakefs/logs/app2.log.gz 4887bc8249630a667d387776f675713226df4d0728e5aa6e4a271af581ac93f6
check_digest fakefs/logs/error.log.gz d861b4f2187e7d83d0dabe85b7057ab9e4d9032a313b451f0596be1b09fd7609
check_digest fakefs/logs/run.log.gz bee7adb1a11e2ac8bb4275f75b2a02fe27dff573dbd18e62b6df12b61bd1205e

finish
