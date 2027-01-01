#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -lt 1 ] || [ -z "$1" ]; then echo "usage: exec-report.sh CMD [ARG...]" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/report.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc < 2) {
        return 2;
    }
    fflush(stdout);
    pid_t pid = fork();
    if (pid < 0) {
        return 1;
    }
    if (pid == 0) {
        execvp(argv[1], &argv[1]);
        fprintf(stderr, "exec-report.sh: cannot run: %s\n", argv[1]);
        _exit(127);
    }
    int status = 0;
    while (waitpid(pid, &status, 0) < 0) {
        return 1;
    }
    if (WIFEXITED(status)) {
        printf("exit=%d\n", WEXITSTATUS(status));
    } else if (WIFSIGNALED(status)) {
        printf("signal=%d\n", WTERMSIG(status));
    } else {
        return 1;
    }
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/report.c" -o "$tmp/report"
"$tmp/report" "$@"
