#!/usr/bin/env bash
# Checker for 04-globbing-and-quoting/ex05 — Recursive safe file listing
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && mkdir -p tree/sub && printf x > tree/-leading && printf x > tree/.hidden && printf x > 'tree/[x].txt' && printf x > 'tree/a b.txt' && printf x > 'tree/sub/nested q.txt' && ln -s 'tree/a b.txt' tree/link )
run_answer 'tree'
expect_exit 0 "hostile names sorted: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
tree/-leading
tree/.hidden
tree/[x].txt
tree/a b.txt
tree/sub/nested q.txt

UBL_OUT
)" "hostile names sorted: stdout is exactly as specified"
expect_stderr_empty "hostile names sorted: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && mkdir -p emptytree/inner )
run_answer 'emptytree'
expect_exit 0 "empty tree: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty tree: stdout is exactly as specified"
expect_stderr_empty "empty tree: nothing is written to stderr"

run_answer 'ghost'
expect_exit 1 "missing directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing directory: stdout is exactly as specified"
expect_stderr_contains 'not a directory: ghost' "missing directory: stderr explains the problem"

run_answer "$@"
expect_exit 2 "wrong usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "wrong usage: stdout is exactly as specified"
expect_stderr_contains 'usage: list-files.sh DIR' "wrong usage: stderr explains the problem"

finish
