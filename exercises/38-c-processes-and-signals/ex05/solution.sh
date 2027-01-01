#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 0 ]; then echo "usage: graceful-stop.sh" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/stop.c" <<'EOF'
#define _POSIX_C_SOURCE 200809L
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

static volatile sig_atomic_t stop_requested = 0;
static volatile sig_atomic_t handled = 0;

static void on_term(int sig) {
    (void)sig;
    stop_requested = 1;
    handled++;
}

int main(void) {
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
        struct sigaction sa;
        memset(&sa, 0, sizeof sa);
        sa.sa_handler = on_term;
        sigemptyset(&sa.sa_mask);
        sa.sa_flags = SA_RESTART;
        if (sigaction(SIGTERM, &sa, NULL) != 0) {
            _exit(4);
        }
        if (write(fds[1], "R", 1) != 1) {
            _exit(5);
        }
        while (!stop_requested) {
            pause();
        }
        char report[64];
        int len = snprintf(report, sizeof report, "handled=%d\n", (int)handled);
        if (len <= 0 || write(fds[1], report, (size_t)len) != (ssize_t)len) {
            _exit(6);
        }
        close(fds[1]);
        _exit(handled == 1 ? 0 : 3);
    }
    close(fds[1]);
    char ready = 0;
    if (read(fds[0], &ready, 1) != 1 || ready != 'R') {
        close(fds[0]);
        waitpid(pid, NULL, 0);
        return 1;
    }
    printf("ready=1\n");
    if (kill(pid, SIGTERM) != 0) {
        close(fds[0]);
        waitpid(pid, NULL, 0);
        return 1;
    }
    char buf[128];
    ssize_t n;
    while ((n = read(fds[0], buf, sizeof buf)) > 0) {
        if (fwrite(buf, 1, (size_t)n, stdout) != (size_t)n) {
            close(fds[0]);
            waitpid(pid, NULL, 0);
            return 1;
        }
    }
    close(fds[0]);
    if (n < 0) {
        waitpid(pid, NULL, 0);
        return 1;
    }
    int status = 0;
    if (waitpid(pid, &status, 0) < 0) {
        return 1;
    }
    if (!WIFEXITED(status)) {
        return 1;
    }
    printf("child-status=%d\n", WEXITSTATUS(status));
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/stop.c" -o "$tmp/stop"
"$tmp/stop"
