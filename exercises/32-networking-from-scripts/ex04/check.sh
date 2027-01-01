#!/usr/bin/env bash
# Checker for 32-networking-from-scripts/ex04 — Bounded retry fetcher
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf '{"ok":true}\n' > good.json )
run_answer 'good.json' 'out.json' '3'
expect_exit 0 "valid JSON first attempt: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
attempts=1 bytes=12

UBL_OUT
)" "valid JSON first attempt: stdout is exactly as specified"
expect_stderr_empty "valid JSON first attempt: nothing is written to stderr"
expect_file_eq 'out.json' "$(cat <<'UBL_FILE'
{"ok":true}

UBL_FILE
)" "valid JSON first attempt: out.json has the expected content"

( cd "$CHECK_SCRATCH" && printf '[1,2,3]' > data.json )
run_answer 'data.json' 'out.json' '01'
expect_exit 0 "max with leading zero: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
attempts=1 bytes=7

UBL_OUT
)" "max with leading zero: stdout is exactly as specified"
expect_stderr_empty "max with leading zero: nothing is written to stderr"
expect_file_eq 'out.json' "$(cat <<'UBL_FILE'
[1,2,3]
UBL_FILE
)" "max with leading zero: out.json has the expected content"

( cd "$CHECK_SCRATCH" && printf 'not json\n' > bad.json && printf 'old\n' > out.json )
run_answer 'bad.json' 'out.json' '3'
expect_exit 1 "invalid JSON retries all and keeps old dest: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid JSON retries all and keeps old dest: stdout is exactly as specified"
expect_stderr_contains 'attempt=1 failed' "invalid JSON retries all and keeps old dest: stderr explains the problem"
expect_stderr_contains 'attempt=2 failed' "invalid JSON retries all and keeps old dest: stderr explains the problem"
expect_stderr_contains 'attempt=3 failed' "invalid JSON retries all and keeps old dest: stderr explains the problem"
expect_stderr_contains 'retry-fetch.sh: failed after 3 attempts: bad.json' "invalid JSON retries all and keeps old dest: stderr explains the problem"
expect_file_eq 'out.json' "$(cat <<'UBL_FILE'
old

UBL_FILE
)" "invalid JSON retries all and keeps old dest: out.json has the expected content"

( cd "$CHECK_SCRATCH" && rm -f -- out.json )
run_answer 'ghost.json' 'out.json' '2'
expect_exit 1 "missing source exhausts attempts: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing source exhausts attempts: stdout is exactly as specified"
expect_stderr_contains 'attempt=1 failed' "missing source exhausts attempts: stderr explains the problem"
expect_stderr_contains 'attempt=2 failed' "missing source exhausts attempts: stderr explains the problem"
expect_stderr_contains 'retry-fetch.sh: failed after 2 attempts: ghost.json' "missing source exhausts attempts: stderr explains the problem"
expect_file_missing 'out.json' "missing source exhausts attempts: out.json is not created"

( cd "$CHECK_SCRATCH" && printf '{"new":1}' > good.json && printf 'old\n' > out.json )
run_answer 'good.json' 'out.json' '5'
expect_exit 0 "replaces existing dest on later success: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
attempts=1 bytes=9

UBL_OUT
)" "replaces existing dest on later success: stdout is exactly as specified"
expect_stderr_empty "replaces existing dest on later success: nothing is written to stderr"
expect_file_eq 'out.json' "$(cat <<'UBL_FILE'
{"new":1}
UBL_FILE
)" "replaces existing dest on later success: out.json has the expected content"

( cd "$CHECK_SCRATCH" && printf '{}' > good.json )
run_answer 'good.json' 'nodir/out.json' '2'
expect_exit 1 "missing destination directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing destination directory: stdout is exactly as specified"
expect_stderr_contains 'retry-fetch.sh: cannot write: nodir/out.json' "missing destination directory: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '{}' > good.json && mkdir -p adir )
run_answer 'good.json' 'adir' '2'
expect_exit 1 "destination is directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "destination is directory: stdout is exactly as specified"
expect_stderr_contains 'retry-fetch.sh: cannot write: adir' "destination is directory: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '{}' > good.json )
run_answer 'good.json' 'out.json' '0'
expect_exit 2 "invalid max zero: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid max zero: stdout is exactly as specified"
expect_stderr_contains 'usage: retry-fetch.sh SOURCE DEST MAX' "invalid max zero: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf '{}' > good.json )
run_answer 'good.json' 'out.json' '6'
expect_exit 2 "invalid max too high: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "invalid max too high: stdout is exactly as specified"
expect_stderr_contains 'usage: retry-fetch.sh SOURCE DEST MAX' "invalid max too high: stderr explains the problem"

run_answer 'good.json' 'out.json'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: retry-fetch.sh SOURCE DEST MAX' "usage: stderr explains the problem"

finish
