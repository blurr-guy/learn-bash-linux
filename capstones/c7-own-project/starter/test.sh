#!/usr/bin/env bash
# Capstone 7 starter — test.sh
#
# Replace this with real automated tests for project.sh. Rules:
#   * work in a fresh mktemp -d directory per test case;
#   * assert on real behaviour (stdout, exit status, file existence, file contents);
#   * run offline, with no root and no network;
#   * exit non-zero as soon as an assertion fails.
#
# Small assertion helpers you can keep or adapt:

set -uo pipefail

failures=0
checks=0
case_dir=""

setup() {
  case_dir="$(mktemp -d)"
}

teardown() {
  if [ -n "$case_dir" ] && [ -d "$case_dir" ]; then
    rm -rf "$case_dir"
  fi
}

# assert_eq ACTUAL EXPECTED LABEL
assert_eq() {
  checks=$((checks + 1))
  if [ "$1" = "$2" ]; then
    printf 'ok   %s\n' "$3"
  else
    printf 'FAIL %s (expected [%s], got [%s])\n' "$3" "$2" "$1" >&2
    failures=$((failures + 1))
  fi
}

trap teardown EXIT

# Case 1 smoke example: --help exits 0 and mentions Usage.
setup
out="$(bash ./project.sh --help)"
st=$?
assert_eq "$st" "0" "--help exits 0"
case "$out" in
  *Usage:*) assert_eq "has usage" "has usage" "--help prints Usage" ;;
  *) assert_eq "missing usage" "has usage" "--help prints Usage" ;;
esac

# Add the real cases from PROJECT_SPEC.md section 8 here.

if [ "$checks" -eq 0 ]; then
  echo "no checks ran" >&2
  exit 1
fi
if [ "$failures" -ne 0 ]; then
  printf '%d of %d checks failed\n' "$failures" "$checks" >&2
  exit 1
fi
printf 'all %d checks passed\n' "$checks"
