#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: child-status.sh N" >&2; exit 2; fi
raw=$1
if [[ ! $raw =~ ^0*([0-9]{1,3})$ ]]; then echo "usage: child-status.sh N" >&2; exit 2; fi
n=$((10#${BASH_REMATCH[1]}))
if [ "$n" -gt 255 ]; then echo "usage: child-status.sh N" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/child.c" <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc != 2) {
        return 2;
    }
    int code = atoi(argv[1]);
    pid_t pid = fork();
    if (pid < 0) {
        return 1;
    }
    if (pid == 0) {
        _exit(code);
    }
    int status = 0;
    while (waitpid(pid, &status, 0) < 0) {
        return 1;
    }
    if (!WIFEXITED(status)) {
        return 1;
    }
    printf("child-exited=%d child-status=%d\n", WIFEXITED(status), WEXITSTATUS(status));
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/child.c" -o "$tmp/child"
"$tmp/child" "$n"
