#!/usr/bin/env bash
# Checker for 21-parameter-expansion/ex06 — Greedy word wrap
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer '10' 'alpha' 'beta' 'gamma' 'delta'
expect_exit 0 "greedy packing: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
alpha beta
gamma
delta

UBL_OUT
)" "greedy packing: stdout is exactly as specified"
expect_stderr_empty "greedy packing: nothing is written to stderr"

run_answer '5' 'a' 'b' 'c' 'd' 'e' 'f'
expect_exit 0 "exact fit on width five: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
a b c
d e f

UBL_OUT
)" "exact fit on width five: stdout is exactly as specified"
expect_stderr_empty "exact fit on width five: nothing is written to stderr"

run_answer '8' 'tiny' 'supercalifragilistic' 'ok'
expect_exit 0 "long word gets its own line: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
tiny
supercalifragilistic
ok

UBL_OUT
)" "long word gets its own line: stdout is exactly as specified"
expect_stderr_empty "long word gets its own line: nothing is written to stderr"

run_answer '010' '' 'one' '' 'two' 'three'
expect_exit 0 "empty arguments skipped and leading zeros accepted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
one two
three

UBL_OUT
)" "empty arguments skipped and leading zeros accepted: stdout is exactly as specified"
expect_stderr_empty "empty arguments skipped and leading zeros accepted: nothing is written to stderr"

run_answer '4' 'word'
expect_exit 2 "width too small: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "width too small: stdout is exactly as specified"
expect_stderr_contains 'wrap.sh: bad width: 4' "width too small: stderr explains the problem"

run_answer '41' 'word'
expect_exit 2 "width too large: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "width too large: stdout is exactly as specified"
expect_stderr_contains 'wrap.sh: bad width: 41' "width too large: stderr explains the problem"

run_answer 'abc' 'word'
expect_exit 2 "non-numeric width: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "non-numeric width: stdout is exactly as specified"
expect_stderr_contains 'wrap.sh: bad width: abc' "non-numeric width: stderr explains the problem"

run_answer '10' '' ''
expect_exit 2 "only empty words: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "only empty words: stdout is exactly as specified"
expect_stderr_contains 'usage: wrap.sh WIDTH WORD...' "only empty words: stderr explains the problem"

run_answer '10'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: wrap.sh WIDTH WORD...' "usage: stderr explains the problem"

finish
