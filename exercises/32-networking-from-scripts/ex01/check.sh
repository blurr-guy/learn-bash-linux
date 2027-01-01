#!/usr/bin/env bash
# Checker for 32-networking-from-scripts/ex01 — Curl file fetcher
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && printf 'hello\n' > in.txt )
run_answer 'in.txt' 'out.txt'
expect_exit 0 "fetch text: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
fetched=out.txt bytes=6

UBL_OUT
)" "fetch text: stdout is exactly as specified"
expect_stderr_empty "fetch text: nothing is written to stderr"
expect_file_eq 'out.txt' "$(cat <<'UBL_FILE'
hello

UBL_FILE
)" "fetch text: out.txt has the expected content"

( cd "$CHECK_SCRATCH" && mkdir -p sub && printf '{"a":1}\n' > data.json && printf 'old\n' > sub/out.json )
run_answer 'data.json' 'sub/out.json'
expect_exit 0 "fetch JSON to subdirectory overwriting: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
fetched=sub/out.json bytes=8

UBL_OUT
)" "fetch JSON to subdirectory overwriting: stdout is exactly as specified"
expect_stderr_empty "fetch JSON to subdirectory overwriting: nothing is written to stderr"
expect_file_eq 'sub/out.json' "$(cat <<'UBL_FILE'
{"a":1}

UBL_FILE
)" "fetch JSON to subdirectory overwriting: sub/out.json has the expected content"

( cd "$CHECK_SCRATCH" && printf '' > empty.txt )
run_answer 'empty.txt' 'out.txt'
expect_exit 0 "empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
fetched=out.txt bytes=0

UBL_OUT
)" "empty file: stdout is exactly as specified"
expect_stderr_empty "empty file: nothing is written to stderr"
expect_file_eq 'out.txt' "$(cat <<'UBL_FILE'

UBL_FILE
)" "empty file: out.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf 'keep\n' > out.txt )
run_answer 'ghost.txt' 'out.txt'
expect_exit 1 "missing source keeps existing dest: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing source keeps existing dest: stdout is exactly as specified"
expect_stderr_contains 'fetch-source.sh: fetch failed: ghost.txt' "missing source keeps existing dest: stderr explains the problem"
expect_file_eq 'out.txt' "$(cat <<'UBL_FILE'
keep

UBL_FILE
)" "missing source keeps existing dest: out.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf 'data\n' > data.txt )
run_answer 'data.txt' 'nodir/out.txt'
expect_exit 1 "missing destination directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing destination directory: stdout is exactly as specified"
expect_stderr_contains 'fetch-source.sh: cannot write: nodir/out.txt' "missing destination directory: stderr explains the problem"

( cd "$CHECK_SCRATCH" && printf 'data\n' > data.txt && mkdir -p adir )
run_answer 'data.txt' 'adir'
expect_exit 1 "destination is directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "destination is directory: stdout is exactly as specified"
expect_stderr_contains 'fetch-source.sh: cannot write: adir' "destination is directory: stderr explains the problem"

run_answer 'only.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: fetch-source.sh SOURCE DEST' "usage: stderr explains the problem"

finish
