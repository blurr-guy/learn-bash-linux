#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: pipe-stream.sh N" >&2; exit 2; fi
raw=$1
if [[ ! $raw =~ ^0*([0-9]{1,4})$ ]]; then echo "usage: pipe-stream.sh N" >&2; exit 2; fi
n=$((10#${BASH_REMATCH[1]}))
if [ "$n" -lt 1 ] || [ "$n" -gt 1000 ]; then echo "usage: pipe-stream.sh N" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/stream.c" <<'EOF'
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc != 2) {
        return 1;
    }
    long n = strtol(argv[1], NULL, 10);
    int fds[2];
    if (pipe(fds) != 0) {
        return 1;
    }
    pid_t pid = fork();
    if (pid < 0) {
        close(fds[0]);
        close(fds[1]);
        return 1;
    }
    if (pid == 0) {
        close(fds[0]);
        FILE *out = fdopen(fds[1], "w");
        if (!out) {
            _exit(2);
        }
        for (long i = 1; i <= n; i++) {
            if (fprintf(out, "%lld\n", (long long)i * i) < 0) {
                fclose(out);
                _exit(2);
            }
        }
        if (fclose(out) != 0) {
            _exit(2);
        }
        _exit(0);
    }
    close(fds[1]);
    FILE *in = fdopen(fds[0], "r");
    if (!in) {
        waitpid(pid, NULL, 0);
        return 1;
    }
    long long total = 0;
    long long count = 0;
    long long value = 0;
    while (fscanf(in, "%lld", &value) == 1) {
        total += value;
        count++;
    }
    fclose(in);
    int status = 0;
    if (waitpid(pid, &status, 0) < 0) {
        return 1;
    }
    if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        return 1;
    }
    printf("received=%lld sum=%lld\n", count, total);
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/stream.c" -o "$tmp/stream"
"$tmp/stream" "$n"
