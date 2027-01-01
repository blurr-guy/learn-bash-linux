#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then echo "usage: signal-count.sh USR1|USR2 COUNT" >&2; exit 2; fi
name=$1
case "$name" in
  USR1|USR2) ;;
  *) echo "usage: signal-count.sh USR1|USR2 COUNT" >&2; exit 2 ;;
esac
raw=$2
if [[ ! $raw =~ ^0*([0-9]{1,4})$ ]]; then echo "usage: signal-count.sh USR1|USR2 COUNT" >&2; exit 2; fi
count=$((10#${BASH_REMATCH[1]}))
if [ "$count" -lt 1 ] || [ "$count" -gt 1000 ]; then echo "usage: signal-count.sh USR1|USR2 COUNT" >&2; exit 2; fi
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/sigcount.c" <<'EOF'
#define _POSIX_C_SOURCE 200809L
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static volatile sig_atomic_t handled = 0;

static void on_signal(int sig) {
    (void)sig;
    handled++;
}

int main(int argc, char **argv) {
    if (argc != 3) {
        return 2;
    }
    int sig = 0;
    if (strcmp(argv[1], "USR1") == 0) {
        sig = SIGUSR1;
    } else if (strcmp(argv[1], "USR2") == 0) {
        sig = SIGUSR2;
    } else {
        return 2;
    }
    struct sigaction sa;
    memset(&sa, 0, sizeof sa);
    sa.sa_handler = on_signal;
    sigemptyset(&sa.sa_mask);
    sa.sa_flags = SA_RESTART;
    if (sigaction(sig, &sa, NULL) != 0) {
        return 1;
    }
    long n = strtol(argv[2], NULL, 10);
    for (long i = 0; i < n; i++) {
        if (raise(sig) != 0) {
            return 1;
        }
    }
    printf("signal=SIG%s handled=%d\n", argv[1], (int)handled);
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/sigcount.c" -o "$tmp/sigcount"
"$tmp/sigcount" "$name" "$count"
