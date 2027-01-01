#!/usr/bin/env bash
# shellcheck disable=SC2016  # default descriptions intentionally show literal $1, $2, ...
# checklib.sh — assertion helpers sourced by every exercise checker.
#
# The runner (scripts/lib/run_check.sh) prepares a throw-away directory and exports:
#   CHECK_ID        e.g. 01-unix-shell-and-help/ex01
#   CHECK_MODULE    e.g. 01-unix-shell-and-help
#   CHECK_EX        e.g. ex01
#   CHECK_ANSWER    path of the student's answer.sh inside the scratch directory
#   CHECK_SCRATCH   private working directory the answer runs in (its cwd)
#   CHECK_META      directory for the checker's own capture files (outside the cwd)
#   CHECK_REPO      repository root
#   CHECK_EXPECTED  expected/<module>/<ex>.out (may not exist for every exercise)
#   CHECK_TIMEOUT   seconds before the answer is killed (default 15)
#   CHECK_RESULT_FILE  where finish writes "<passed> <failed>"
#
# A checker looks like:
#   source "$CHECK_REPO/scripts/lib/checklib.sh"
#   run_answer
#   expect_exit 0
#   expect_stdout_file "$CHECK_EXPECTED"
#   finish

CHECK_OUT="$CHECK_META/stdout"
CHECK_ERR="$CHECK_META/stderr"
CHECK_EXIT=0
CHECK_PASSED=0
CHECK_FAILED=0
CHECK_ANSWER_RAN=0

# ---------------------------------------------------------------------------
# Running the student's script
# ---------------------------------------------------------------------------

# run_answer [ARGS...] — run answer.sh in CHECK_SCRATCH. Stdin is inherited,
# so `run_answer <<'EOF' ... EOF` feeds input to the script.
run_answer() {
  local to="${CHECK_TIMEOUT:-15}"
  local status=0
  : >"$CHECK_OUT"
  : >"$CHECK_ERR"
  ( cd "$CHECK_SCRATCH" && exec timeout --kill-after=2 "$to" bash "$CHECK_ANSWER" "$@" ) \
    >"$CHECK_OUT" 2>"$CHECK_ERR" || status=$?
  CHECK_EXIT=$status
  CHECK_ANSWER_RAN=1
  if [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; then
    printf '  [FAIL] script timed out after %ss (infinite loop or waiting for input?)\n' "$to"
    CHECK_FAILED=$((CHECK_FAILED + 1))
  fi
  return 0
}

# run_in_scratch CMD [ARGS...] — run a helper command with cwd = CHECK_SCRATCH.
run_in_scratch() {
  ( cd "$CHECK_SCRATCH" && "$@" )
}

# ---------------------------------------------------------------------------
# Reporting
# ---------------------------------------------------------------------------

pass() {
  CHECK_PASSED=$((CHECK_PASSED + 1))
  printf '  [ok]   %s\n' "$1"
}

fail() {
  CHECK_FAILED=$((CHECK_FAILED + 1))
  printf '  [FAIL] %s\n' "$1"
  if [ -n "${2:-}" ]; then
    printf '         hint: %s\n' "$2"
  fi
}

detail() {
  printf '         %s\n' "$1"
}

# _capture FILE — print FILE with trailing newlines removed.
_capture() {
  local s
  s="$(cat "$1" 2>/dev/null; printf x)"
  s="${s%x}"
  printf '%s' "$s"
}

# _line_of FILE N — print line N (1-based) of FILE, empty if it does not exist.
_line_of() {
  sed -n "${2}p" "$1" 2>/dev/null | tr -d '\r'
}

# _show_diff EXPECTED GOT — print at most 24 lines of a unified diff.
_show_diff() {
  local line n=0
  while IFS= read -r line; do
    if [ "$n" -ge 24 ]; then
      detail "..."
      break
    fi
    detail "$line"
    n=$((n + 1))
  done < <(diff -u <(printf '%s\n' "$1") <(printf '%s\n' "$2") | tail -n +3 || true)
}

# ---------------------------------------------------------------------------
# Assertions on exit status
# ---------------------------------------------------------------------------

# expect_exit [EXPECTED_STATUS=0] [DESCRIPTION]
expect_exit() {
  local want="${1:-0}"
  local desc="${2:-script exits with status $want}"
  if [ "$CHECK_EXIT" -eq "$want" ]; then
    pass "$desc"
  else
    fail "$desc (got status $CHECK_EXIT)"
    if [ -s "$CHECK_ERR" ]; then detail "stderr: $(head -n 3 "$CHECK_ERR" | tr '\n' ' ')"; fi
  fi
}

# expect_exit_nonzero [DESCRIPTION] — script must fail (useful for validation exercises).
expect_exit_nonzero() {
  local desc="${1:-script exits with a non-zero status}"
  if [ "$CHECK_EXIT" -ne 0 ] && [ "$CHECK_EXIT" -ne 124 ] && [ "$CHECK_EXIT" -ne 137 ]; then
    pass "$desc"
  else
    fail "$desc (got status $CHECK_EXIT)"
  fi
}

# ---------------------------------------------------------------------------
# Assertions on standard output
# ---------------------------------------------------------------------------

# expect_stdout_file FILE [DESCRIPTION] — stdout equals the content of FILE.
# Leading and trailing blank lines are ignored; everything else must match exactly.
expect_stdout_file() {
  local file="$1" desc="${2:-output matches expected}"
  if [ ! -f "$file" ]; then
    fail "$desc (expected file is missing: $file)"
    return 0
  fi
  local want got
  want="$(_capture "$file")"
  got="$(_capture "$CHECK_OUT")"
  if [ "$want" = "$got" ]; then
    pass "$desc"
  else
    fail "$desc"
    _show_diff "$want" "$got"
  fi
}

# expect_stdout_matches_expected [DESCRIPTION] — stdout equals $CHECK_EXPECTED.
expect_stdout_matches_expected() {
  expect_stdout_file "$CHECK_EXPECTED" "${1:-output matches expected}"
}

# expect_stdout_eq "TEXT" [DESCRIPTION] — stdout equals TEXT.
expect_stdout_eq() {
  local text="$1" desc="${2:-output matches expected}"
  local want got
  want="$(printf '%s' "$text")"
  got="$(_capture "$CHECK_OUT")"
  if [ "$want" = "$got" ]; then
    pass "$desc"
  else
    fail "$desc"
    _show_diff "$want" "$got"
  fi
}

# expect_stdout_contains "TEXT" [DESCRIPTION] [HINT]
expect_stdout_contains() {
  local text="$1" desc="${2:-output contains '$1'}"
  if grep -Fq -- "$text" "$CHECK_OUT"; then
    pass "$desc"
  else
    fail "$desc" "${3:-}"
  fi
}

# expect_stdout_not_contains "TEXT" [DESCRIPTION] [HINT]
expect_stdout_not_contains() {
  local text="$1" desc="${2:-output does not contain '$1'}"
  if grep -Fq -- "$text" "$CHECK_OUT"; then
    fail "$desc" "${3:-}"
  else
    pass "$desc"
  fi
}

# expect_stdout_regex "ERE" [DESCRIPTION] [HINT]
expect_stdout_regex() {
  local re="$1" desc="${2:-output matches /$1/}"
  if grep -Eq -- "$re" "$CHECK_OUT"; then
    pass "$desc"
  else
    fail "$desc" "${3:-}"
  fi
}

# expect_stdout_lines N [DESCRIPTION]
expect_stdout_lines() {
  local want="$1" desc="${2:-output has exactly $1 line(s)}" got
  got="$(awk 'END { print NR }' "$CHECK_OUT")"
  if [ "$got" -eq "$want" ]; then
    pass "$desc"
  else
    fail "$desc (got $got line(s))"
  fi
}

# expect_stdout_line N "TEXT" [DESCRIPTION] [HINT] — line N equals TEXT exactly.
expect_stdout_line() {
  local n="$1" text="$2" desc="${3:-line $1 is '$2'}" got
  got="$(_line_of "$CHECK_OUT" "$n")"
  if [ "$got" = "$text" ]; then
    pass "$desc"
  else
    fail "$desc (got '$got')" "${4:-}"
  fi
}

# expect_stdout_line_regex N "ERE" [DESCRIPTION] [HINT] — line N matches ERE.
expect_stdout_line_regex() {
  local n="$1" re="$2" desc="${3:-line $1 matches /$2/}" got
  got="$(_line_of "$CHECK_OUT" "$n")"
  if [[ "$got" =~ $re ]]; then
    pass "$desc"
  else
    fail "$desc (got '$got')" "${4:-}"
  fi
}

# expect_stdout_line_contains N "TEXT" [DESCRIPTION] [HINT]
expect_stdout_line_contains() {
  local n="$1" text="$2" desc="${3:-line $1 contains '$2'}" got
  got="$(_line_of "$CHECK_OUT" "$n")"
  if [[ "$got" == *"$text"* ]]; then
    pass "$desc"
  else
    fail "$desc (got '$got')" "${4:-}"
  fi
}

# ---------------------------------------------------------------------------
# Assertions on standard error
# ---------------------------------------------------------------------------

# expect_stderr_contains "TEXT" [DESCRIPTION] [HINT]
expect_stderr_contains() {
  local text="$1" desc="${2:-standard error contains '$1'}"
  if grep -Fq -- "$text" "$CHECK_ERR"; then
    pass "$desc"
  else
    fail "$desc" "${3:-}"
  fi
}

# expect_stderr_regex "ERE" [DESCRIPTION] [HINT]
expect_stderr_regex() {
  local re="$1" desc="${2:-standard error matches /$1/}"
  if grep -Eq -- "$re" "$CHECK_ERR"; then
    pass "$desc"
  else
    fail "$desc" "${3:-}"
  fi
}

# expect_stderr_empty [DESCRIPTION] [HINT]
expect_stderr_empty() {
  local desc="${1:-nothing is written to standard error}"
  if [ -s "$CHECK_ERR" ]; then
    fail "$desc (stderr: $(head -n 2 "$CHECK_ERR" | tr '\n' ' '))" "${2:-}"
  else
    pass "$desc"
  fi
}

# ---------------------------------------------------------------------------
# Assertions on files in the scratch directory
# ---------------------------------------------------------------------------

# expect_file_exists RELPATH [DESCRIPTION]
expect_file_exists() {
  local path="$1" desc="${2:-file '$1' was created}"
  if [ -e "$CHECK_SCRATCH/$path" ]; then
    pass "$desc"
  else
    fail "$desc"
  fi
}

# expect_file_missing RELPATH [DESCRIPTION]
expect_file_missing() {
  local path="$1" desc="${2:-file '$1' is absent}"
  if [ -e "$CHECK_SCRATCH/$path" ]; then
    fail "$desc"
  else
    pass "$desc"
  fi
}

# expect_file_eq RELPATH "TEXT" [DESCRIPTION]
expect_file_eq() {
  local path="$1" text="$2" desc="${3:-file '$1' has the expected content}"
  if [ ! -f "$CHECK_SCRATCH/$path" ]; then
    fail "$desc (file '$path' was not created)"
    return 0
  fi
  local want got
  want="$(printf '%s' "$2")"
  got="$(_capture "$CHECK_SCRATCH/$path")"
  if [ "$want" = "$got" ]; then
    pass "$desc"
  else
    fail "$desc"
    _show_diff "$want" "$got"
  fi
}

# expect_file_contains RELPATH "TEXT" [DESCRIPTION]
expect_file_contains() {
  local path="$1" text="$2" desc="${3:-file '$1' contains '$2'}"
  if [ -f "$CHECK_SCRATCH/$path" ] && grep -Fq -- "$text" "$CHECK_SCRATCH/$path"; then
    pass "$desc"
  else
    fail "$desc"
  fi
}

# ---------------------------------------------------------------------------
# Assertions on the answer's source code
# ---------------------------------------------------------------------------

# expect_answer_regex "ERE" [DESCRIPTION] [HINT] — the source of answer.sh matches ERE.
expect_answer_regex() {
  local re="$1" desc="${2:-answer.sh matches /$1/}"
  if grep -Eq -- "$re" "$CHECK_ANSWER" 2>/dev/null; then
    pass "$desc"
  else
    fail "$desc" "${3:-}"
  fi
}

# ---------------------------------------------------------------------------
# Finishing
# ---------------------------------------------------------------------------

# finish — write counts for the runner and exit 0 (all passed) or 1.
finish() {
  local rc=0
  if [ "$CHECK_ANSWER_RAN" -ne 1 ]; then
    fail "checker never ran the answer (internal check.sh problem)"
  fi
  if [ "$CHECK_FAILED" -gt 0 ] || [ "$CHECK_PASSED" -eq 0 ]; then
    rc=1
  fi
  printf '%s %s\n' "$CHECK_PASSED" "$CHECK_FAILED" >"$CHECK_RESULT_FILE"
  exit "$rc"
}
