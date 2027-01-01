#!/usr/bin/env bash
# Checker for 35-c-projects-and-make/ex06 — Generic dependency-tracking builder
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf src build && mkdir -p src && cat > src/stats.h <<'EOF'
#ifndef STATS_H
#define STATS_H
int add(int a, int b);
int mul(int a, int b);
#endif
EOF
cat > src/stats.c <<'EOF'
#include "stats.h"
int add(int a, int b) { return a + b; }
int mul(int a, int b) { return a * b; }
EOF
cat > src/main.c <<'EOF'
#include <stdio.h>
#include "stats.h"
int main(void) {
    printf("sum=%d product=%d\n", add(3, 4), mul(3, 4));
    return 0;
}
EOF
 )
run_answer 'src' 'build'
expect_exit 0 "two sources with generated dependencies: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=7 product=12

UBL_OUT
)" "two sources with generated dependencies: stdout is exactly as specified"
expect_stderr_empty "two sources with generated dependencies: nothing is written to stderr"
expect_file_exists 'build/Makefile' "two sources with generated dependencies: build/Makefile was created"
expect_file_contains 'build/Makefile' '-Wall -Wextra -Werror' "two sources with generated dependencies: build/Makefile contains -Wall -Wextra -Werror"
expect_file_contains 'build/Makefile' '-MMD -MP' "two sources with generated dependencies: build/Makefile contains -MMD -MP"
expect_file_contains 'build/Makefile' '-include' "two sources with generated dependencies: build/Makefile contains -include"
expect_file_contains 'build/Makefile' 'clean:' "two sources with generated dependencies: build/Makefile contains clean:"
expect_file_contains 'build/Makefile' '.PHONY: all clean' "two sources with generated dependencies: build/Makefile contains .PHONY: all clean"
expect_file_exists 'build/main.d' "two sources with generated dependencies: build/main.d was created"
expect_file_contains 'build/main.d' 'stats.h' "two sources with generated dependencies: build/main.d contains stats.h"
expect_file_exists 'build/stats.d' "two sources with generated dependencies: build/stats.d was created"
expect_file_contains 'build/stats.d' 'stats.h' "two sources with generated dependencies: build/stats.d contains stats.h"
expect_file_exists 'build/Makefile' "two sources with generated dependencies: build/Makefile was created"
expect_file_exists 'build/app' "two sources with generated dependencies: build/app was created"
expect_file_exists 'build/main.o' "two sources with generated dependencies: build/main.o was created"
expect_file_exists 'build/stats.o' "two sources with generated dependencies: build/stats.o was created"
expect_file_exists 'build/main.d' "two sources with generated dependencies: build/main.d was created"
expect_file_exists 'build/stats.d' "two sources with generated dependencies: build/stats.d was created"
run_in_scratch make -s -C build clean
expect_file_missing build/app 'clean removes app'
expect_file_missing build/main.o 'clean removes main.o'
expect_file_missing build/stats.o 'clean removes stats.o'
expect_file_missing build/main.d 'clean removes main.d'
expect_file_missing build/stats.d 'clean removes stats.d'
expect_file_exists src/main.c 'clean preserves source main.c'
expect_file_exists build/Makefile 'clean preserves Makefile'
run_in_scratch make -s -C build
expect_file_exists build/app 'make rebuilds app after clean'

( cd "$CHECK_SCRATCH" && rm -rf one out && mkdir -p one && cat > one/sole.c <<'EOF'
#include <stdio.h>
int main(void) { puts("solo"); return 0; }
EOF
 )
run_answer 'one' 'out'
expect_exit 0 "single source project: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
solo

UBL_OUT
)" "single source project: stdout is exactly as specified"
expect_stderr_empty "single source project: nothing is written to stderr"
expect_file_exists 'out/sole.o' "single source project: out/sole.o was created"
expect_file_exists 'out/sole.d' "single source project: out/sole.d was created"
expect_file_exists 'out/app' "single source project: out/app was created"

( cd "$CHECK_SCRATCH" && rm -rf empty && mkdir -p empty && printf 'notes\n' > empty/readme.txt )
run_answer 'empty' 'out'
expect_exit 1 "no C sources: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "no C sources: stdout is exactly as specified"
expect_stderr_contains 'build-deps.sh: no C sources: empty' "no C sources: stderr explains the problem"

run_answer 'ghost' 'out'
expect_exit 1 "missing source directory: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing source directory: stdout is exactly as specified"
expect_stderr_contains 'build-deps.sh: no C sources: ghost' "missing source directory: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf src && mkdir -p src && printf 'int main(void) { return 0; }\n' > src/main.c && printf 'blocker\n' > buildfile )
run_answer 'src' 'buildfile'
expect_exit 1 "build path is a plain file: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "build path is a plain file: stdout is exactly as specified"
expect_stderr_contains 'build-deps.sh: not a directory: buildfile' "build path is a plain file: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf bad && mkdir -p bad && cat > bad/main.c <<'EOF'
#include <stdio.h>
int main(void) { int unused = 1; puts("x"); return 0; }
EOF
 )
run_answer 'bad' 'badout'
expect_exit 1 "warning source fails strict build: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "warning source fails strict build: stdout is exactly as specified"
expect_stderr_contains 'build-deps.sh: build failed' "warning source fails strict build: stderr explains the problem"

run_answer 'src'
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: build-deps.sh SRC_DIR BUILD_DIR' "usage: stderr explains the problem"

finish
