#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then echo "usage: make-hello.sh DIR NAME" >&2; exit 2; fi
dir=$1
name=$2
if [ -e "$dir" ] && [ ! -d "$dir" ]; then
  printf 'make-hello.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
if ! mkdir -p -- "$dir" 2>/dev/null; then
  printf 'make-hello.sh: cannot create: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/main.c" <<'EOF'
#include <stdio.h>

int main(int argc, char **argv) {
    if (argc > 1) {
        printf("Hello, %s!\n", argv[1]);
    } else {
        puts("Hello, world!");
    }
    return 0;
}
EOF
cat > "$dir/Makefile" <<'EOF'
CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror

greeter: main.c
	$(CC) $(CFLAGS) main.c -o greeter

clean:
	rm -f greeter

.PHONY: clean
EOF
if ! make -s -C "$dir" >/dev/null 2>&1; then
  printf 'make-hello.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
"$dir/greeter" "$name"
