#!/usr/bin/env bash
# Checker for 30-script-safety-and-style/ex03 — Idempotent line appender
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

run_answer 'new.txt' 'alpha'
expect_exit 0 "creates missing file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
action=added

UBL_OUT
)" "creates missing file: stdout is exactly as specified"
expect_stderr_empty "creates missing file: nothing is written to stderr"
expect_file_eq 'new.txt' "$(cat <<'UBL_FILE'
alpha

UBL_FILE
)" "creates missing file: new.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf 'one\ntwo\n' > conf.txt )
run_answer 'conf.txt' 'two'
expect_exit 0 "existing full line is present: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
action=present

UBL_OUT
)" "existing full line is present: stdout is exactly as specified"
expect_stderr_empty "existing full line is present: nothing is written to stderr"
expect_file_eq 'conf.txt' "$(cat <<'UBL_FILE'
one
two

UBL_FILE
)" "existing full line is present: conf.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf 'foo bar\n' > conf.txt )
run_answer 'conf.txt' 'foo'
expect_exit 0 "substring is not a full-line match: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
action=added

UBL_OUT
)" "substring is not a full-line match: stdout is exactly as specified"
expect_stderr_empty "substring is not a full-line match: nothing is written to stderr"
expect_file_eq 'conf.txt' "$(cat <<'UBL_FILE'
foo bar
foo

UBL_FILE
)" "substring is not a full-line match: conf.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf 'one' > nonl.txt )
run_answer 'nonl.txt' 'two'
expect_exit 0 "file without final newline gets separator: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
action=added

UBL_OUT
)" "file without final newline gets separator: stdout is exactly as specified"
expect_stderr_empty "file without final newline gets separator: nothing is written to stderr"
expect_file_eq 'nonl.txt' "$(cat <<'UBL_FILE'
one
two

UBL_FILE
)" "file without final newline gets separator: nonl.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf 'a.*b\n' > pat.txt )
run_answer 'pat.txt' 'a.*b'
expect_exit 0 "regex and dash line literal: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
action=present

UBL_OUT
)" "regex and dash line literal: stdout is exactly as specified"
expect_stderr_empty "regex and dash line literal: nothing is written to stderr"
expect_file_eq 'pat.txt' "$(cat <<'UBL_FILE'
a.*b

UBL_FILE
)" "regex and dash line literal: pat.txt has the expected content"

( cd "$CHECK_SCRATCH" && printf '' > opts.txt )
run_answer 'opts.txt' '-x'
expect_exit 0 "dash line added to empty file: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
action=added

UBL_OUT
)" "dash line added to empty file: stdout is exactly as specified"
expect_stderr_empty "dash line added to empty file: nothing is written to stderr"
expect_file_eq 'opts.txt' "$(cat <<'UBL_FILE'
-x

UBL_FILE
)" "dash line added to empty file: opts.txt has the expected content"

run_answer 'nodir/out.txt' 'x'
expect_exit 1 "missing parent directory cannot write: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing parent directory cannot write: stdout is exactly as specified"
expect_stderr_contains 'idempotent-line.sh: cannot write: nodir/out.txt' "missing parent directory cannot write: stderr explains the problem"

( cd "$CHECK_SCRATCH" && mkdir -p adir )
run_answer 'adir' 'x'
expect_exit 1 "directory as file cannot write: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "directory as file cannot write: stdout is exactly as specified"
expect_stderr_contains 'idempotent-line.sh: cannot write: adir' "directory as file cannot write: stderr explains the problem"

run_answer 'f.txt' ''
expect_exit 2 "empty line rejected: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "empty line rejected: stdout is exactly as specified"
expect_stderr_contains 'usage: idempotent-line.sh FILE LINE' "empty line rejected: stderr explains the problem"

run_answer 'f.txt'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: idempotent-line.sh FILE LINE' "usage: stderr explains the problem"

finish
