#!/usr/bin/env bash
set -euo pipefail
if [ "$#" -ne 1 ] || [ -z "$1" ]; then echo "usage: make-build.sh DIR" >&2; exit 2; fi
dir=$1
if [ ! -d "$dir" ] || [ ! -f "$dir/main.c" ]; then
  printf 'make-build.sh: missing project: %s\n' "$dir" >&2
  exit 1
fi
cat > "$dir/Makefile" <<'EOF'
CC ?= gcc
CFLAGS ?= -std=c11 -Wall -Wextra -Werror

all: app

app: main.o
	$(CC) $(CFLAGS) -o $@ $^

main.o: main.c
	$(CC) $(CFLAGS) -c -o $@ $<

clean:
	rm -f app main.o

.PHONY: all clean
EOF
if ! make -s -C "$dir" >/dev/null 2>&1; then
  printf 'make-build.sh: build failed: %s\n' "$dir" >&2
  exit 1
fi
"$dir/app"
