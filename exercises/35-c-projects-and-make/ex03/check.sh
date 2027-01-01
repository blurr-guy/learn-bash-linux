#!/usr/bin/env bash
# Checker for 35-c-projects-and-make/ex03 — Multi-file project with pattern rule
set -uo pipefail
# shellcheck source=scripts/lib/checklib.sh
source "$CHECK_REPO/scripts/lib/checklib.sh"

( cd "$CHECK_SCRATCH" && rm -rf proj && mkdir -p proj && cat > proj/util.h <<'EOF'
int add(int a, int b);
EOF
cat > proj/util.c <<'EOF'
#include "util.h"
int add(int a, int b) { return a + b; }
EOF
cat > proj/main.c <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include "util.h"
int main(int argc, char **argv) {
    if (argc != 3) return 2;
    printf("sum=%d\n", add(atoi(argv[1]), atoi(argv[2])));
    return 0;
}
EOF
 )
run_answer 'proj' '4' '5'
expect_exit 0 "two source build passes arguments: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=9

UBL_OUT
)" "two source build passes arguments: stdout is exactly as specified"
expect_stderr_empty "two source build passes arguments: nothing is written to stderr"
expect_file_exists 'proj/Makefile' "two source build passes arguments: proj/Makefile was created"
expect_file_contains 'proj/Makefile' '-Wall -Wextra -Werror' "two source build passes arguments: proj/Makefile contains -Wall -Wextra -Werror"
expect_file_contains 'proj/Makefile' 'util.h' "two source build passes arguments: proj/Makefile contains util.h"
expect_file_contains 'proj/Makefile' '%.o: %.c' "two source build passes arguments: proj/Makefile contains %.o: %.c"
expect_file_contains 'proj/Makefile' 'clean:' "two source build passes arguments: proj/Makefile contains clean:"
expect_file_contains 'proj/Makefile' '.PHONY: all clean' "two source build passes arguments: proj/Makefile contains .PHONY: all clean"
expect_file_exists 'proj/Makefile' "two source build passes arguments: proj/Makefile was created"
expect_file_exists 'proj/main.o' "two source build passes arguments: proj/main.o was created"
expect_file_exists 'proj/util.o' "two source build passes arguments: proj/util.o was created"
expect_file_exists 'proj/calc' "two source build passes arguments: proj/calc was created"
run_in_scratch make -s -C proj clean
expect_file_missing proj/calc 'clean removes calc'
expect_file_missing proj/main.o 'clean removes main.o'
expect_file_missing proj/util.o 'clean removes util.o'
expect_file_exists proj/util.c 'clean preserves sources'

( cd "$CHECK_SCRATCH" && rm -rf proj2 && mkdir -p proj2 && cat > proj2/util.h <<'EOF'
int add(int a, int b);
EOF
cat > proj2/util.c <<'EOF'
#include "util.h"
int add(int a, int b) { return a + b; }
EOF
cat > proj2/main.c <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include "util.h"
int main(int argc, char **argv) {
    if (argc != 3) return 2;
    printf("sum=%d\n", add(atoi(argv[1]), atoi(argv[2])));
    return 0;
}
EOF
 )
run_answer 'proj2' '-3' '10'
expect_exit 0 "negative argument passes through: exits with status 0"
expect_stdout_eq "$(cat <<'UBL_OUT'
sum=7

UBL_OUT
)" "negative argument passes through: stdout is exactly as specified"
expect_stderr_empty "negative argument passes through: nothing is written to stderr"

( cd "$CHECK_SCRATCH" && rm -rf bad && mkdir -p bad && printf 'int add(int a, int b);\n' > bad/util.h && printf '#include "util.h"\nint add(int a, int b) { return a + b; }\n' > bad/util.c && cat > bad/main.c <<'EOF'
#include <stdio.h>
int main(void) { int unused = 1; puts("x"); return 0; }
EOF
 )
run_answer 'bad'
expect_exit 1 "warning build fails: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "warning build fails: stdout is exactly as specified"
expect_stderr_contains 'multi-build.sh: build failed: bad' "warning build fails: stderr explains the problem"

( cd "$CHECK_SCRATCH" && rm -rf partial && mkdir -p partial && printf 'int main(void) { return 0; }\n' > partial/main.c && printf 'int f(void) { return 1; }\n' > partial/util.c )
run_answer 'partial'
expect_exit 1 "missing header: exits with status 1"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "missing header: stdout is exactly as specified"
expect_stderr_contains 'multi-build.sh: missing project: partial' "missing header: stderr explains the problem"

run_answer "$@"
expect_exit 2 "usage: exits with status 2"
expect_stdout_eq "$(cat <<'UBL_OUT'

UBL_OUT
)" "usage: stdout is exactly as specified"
expect_stderr_contains 'usage: multi-build.sh DIR [ARG...]' "usage: stderr explains the problem"

finish
