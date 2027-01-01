#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: spawn-workers.sh COUNT" >&2; exit 2; fi
raw=$1
if [[ ! $raw =~ ^0*([0-9]{1,4})$ ]]; then echo "usage: spawn-workers.sh COUNT" >&2; exit 2; fi
count=$((10#${BASH_REMATCH[1]}))
if [ "$count" -lt 1 ] || [ "$count" -gt 50 ]; then echo "usage: spawn-workers.sh COUNT" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/supervise.c" <<'EOF'
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc != 2) {
        return 1;
    }
    int count = atoi(argv[1]);
    if (count < 1 || count > 50) {
        return 1;
    }
    int fds[2];
    if (pipe(fds) != 0) {
        return 1;
    }
    pid_t pids[64];
    for (int i = 0; i < count; i++) {
        pid_t pid = fork();
        if (pid < 0) {
            close(fds[0]);
            close(fds[1]);
            for (int k = 0; k < i; k++) {
                waitpid(pids[k], NULL, 0);
            }
            return 1;
        }
        if (pid == 0) {
            close(fds[0]);
            char line[64];
            int len = snprintf(line, sizeof line, "worker=%d value=%lld\n",
                               i, (long long)i * i);
            if (len <= 0 || write(fds[1], line, (size_t)len) != (ssize_t)len) {
                _exit(2);
            }
            close(fds[1]);
            _exit(i % 4);
        }
        pids[i] = pid;
    }
    close(fds[1]);
    FILE *in = fdopen(fds[0], "r");
    if (!in) {
        for (int i = 0; i < count; i++) {
            waitpid(pids[i], NULL, 0);
        }
        return 1;
    }
    long long values[64];
    int seen[64];
    for (int i = 0; i < 64; i++) {
        values[i] = -1;
        seen[i] = 0;
    }
    char line[128];
    int bad = 0;
    while (fgets(line, sizeof line, in) != NULL) {
        int idx = -1;
        long long val = -1;
        if (sscanf(line, "worker=%d value=%lld", &idx, &val) != 2 ||
            idx < 0 || idx >= count || seen[idx]) {
            bad = 1;
            break;
        }
        seen[idx] = 1;
        values[idx] = val;
    }
    fclose(in);
    for (int i = 0; i < count; i++) {
        int status = 0;
        if (waitpid(pids[i], &status, 0) < 0 || !WIFEXITED(status)) {
            return 1;
        }
        if (bad || !seen[i] || values[i] != (long long)i * i) {
            return 1;
        }
        pids[i] = (pid_t)(WEXITSTATUS(status) + 1);
    }
    if (bad) {
        return 1;
    }
    for (int i = 0; i < count; i++) {
        printf("worker %d value=%lld exit=%d\n", i, values[i], (int)pids[i] - 1);
    }
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/supervise.c" -o "$tmp/supervise"
"$tmp/supervise" "$count"
