#!/usr/bin/env bash
# Checker for 30-script-safety-and-style/ex04 — Safe recursive text collector
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf src out && mkdir -p 'src/sub dir' src/dir.txt && printf 'A\n' > src/a.txt && printf 'B\n' > 'src/sub dir/b file.txt' && printf 'C\n' > src/skip.md )
run_answer 'src' 'out'
expect_exit 0 "nested tree with spaces: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
copied a.txt
copied sub dir/b file.txt
count=2

UBL_OUT
)" "nested tree with spaces: stdout is exactly as specified"
expect_stderr_empty "nested tree with spaces: nothing is written to stderr"
expect_file_missing 'out/skip.md' "nested tree with spaces: out/skip.md is not created"
expect_file_eq 'out/a.txt' "$(cat <<'UBL_FILE'
A

UBL_FILE
)" "nested tree with spaces: out/a.txt has the expected content"
expect_file_eq 'out/sub dir/b file.txt' "$(cat <<'UBL_FILE'
B

UBL_FILE
)" "nested tree with spaces: out/sub dir/b file.txt has the expected content"

( cd "$CHECK_SCRATCH" && rm -rf src2 dst2 && mkdir -p src2/a && printf '1\n' > src2/z.txt && printf '2\n' > src2/a/first.txt && printf '3\n' > src2/a/second.txt )
run_answer 'src2' 'dst2'
expect_exit 0 "sorted byte order nested: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
copied a/first.txt
copied a/second.txt
copied z.txt
count=3

UBL_OUT
)" "sorted byte order nested: stdout is exactly as specified"
expect_stderr_empty "sorted byte order nested: nothing is written to stderr"
expect_file_eq 'dst2/a/first.txt' "$(cat <<'UBL_FILE'
2

UBL_FILE
)" "sorted byte order nested: dst2/a/first.txt has the expected content"
expect_file_eq 'dst2/a/second.txt' "$(cat <<'UBL_FILE'
3

UBL_FILE
)" "sorted byte order nested: dst2/a/second.txt has the expected content"
expect_file_eq 'dst2/z.txt' "$(cat <<'UBL_FILE'
1

UBL_FILE
)" "sorted byte order nested: dst2/z.txt has the expected content"

( cd "$CHECK_SCRATCH" && rm -rf src3 dst3 && mkdir -p src3 && printf 'x\n' > 'src3/-dash.txt' )
run_answer 'src3' 'dst3'
expect_exit 0 "leading hyphen filename: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
copied -dash.txt
count=1

UBL_OUT
)" "leading hyphen filename: stdout is exactly as specified"
expect_stderr_empty "leading hyphen filename: nothing is written to stderr"
expect_file_eq 'dst3/-dash.txt' "$(cat <<'UBL_FILE'
x

UBL_FILE
)" "leading hyphen filename: dst3/-dash.txt has the expected content"

( cd "$CHECK_SCRATCH" && rm -rf src4 dst4 && mkdir -p src4 )
run_answer 'src4' 'dst4'
expect_exit 0 "empty source creates destination: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
count=0

UBL_OUT
)" "empty source creates destination: stdout is exactly as specified"
expect_stderr_empty "empty source creates destination: nothing is written to stderr"
expect_file_exists 'dst4' "empty source creates destination: dst4 was created"

run_answer 'ghostsrc' 'dst'
expect_exit 1 "missing source: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing source: stdout is exactly as specified"
expect_stderr_contains 'collect-txt.sh: not a directory: ghostsrc' "missing source: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf src5 && mkdir -p src5 && printf 'x\n' > afile )
run_answer 'src5' 'afile'
expect_exit 1 "destination is a file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "destination is a file: stdout is exactly as specified"
expect_stderr_contains 'collect-txt.sh: not a directory: afile' "destination is a file: stderr explains the problem"

run_answer 'src'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: collect-txt.sh SRC DST' "usage: stderr explains the problem"

finish
