#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: run-hello.sh NAME" >&2; exit 2; fi
name=$1
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
cat > "$tmp/hello.c" <<'EOF'
#include <stdio.h>

int main(int argc, char **argv) {
    if (argc != 2) {
        return 2;
    }
    printf("Hello, %s!\n", argv[1]);
    return 0;
}
EOF
gcc -std=c11 -Wall -Wextra -Werror "$tmp/hello.c" -o "$tmp/hello"
"$tmp/hello" "$name"
